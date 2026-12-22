import glob, os, random, json
import numpy as np
import tensorflow as tf
random.seed(42); np.random.seed(42); tf.random.set_seed(42)
LABELS=["FAN_damaged","FAN_normal","GPU_damaged","GPU_normal","RAM_damaged","RAM_normal"]
synth=os.path.expanduser("~/workspace/ar_komponen_rusak/dataset")
real=os.path.expanduser("~/workspace/ar_komponen_rusak/repo/dataset/train")
out=os.path.expanduser("~/workspace/ar_selesai_22des/model_mixed"); os.makedirs(out,exist_ok=True)

def files(pattern):
    return sorted([f for f in glob.glob(pattern) if os.path.splitext(f)[1].lower() in (".jpg",".jpeg",".png",".webp",".bmp")])

train=[]; val=[]; test=[]
for i,lab in enumerate(LABELS):
    train += [(f,i) for f in files(f"{synth}/train/{lab}/*")]
    val   += [(f,i) for f in files(f"{synth}/val/{lab}/*")]
    test  += [(f,i) for f in files(f"{synth}/test/{lab}/*")]
# Real normal photos, capped/balanced, deterministic shuffle, holdout for val
real_map={"FAN_normal":f"{real}/FAN/normal/*","GPU_normal":f"{real}/GPU/normal/*","RAM_normal":f"{real}/RAM/normal/*","RAM_damaged":f"{real}/RAM/damaged/*"}
caps={"FAN_normal":(110,24),"GPU_normal":(30,9),"RAM_normal":(110,40),"RAM_damaged":(3,1)}
real_val=[]
for lab,pat in real_map.items():
    fs=files(pat); random.Random(7).shuffle(fs)
    ntr,nva=caps[lab]; i=LABELS.index(lab)
    train += [(f,i) for f in fs[:ntr]]
    v=[(f,i) for f in fs[ntr:ntr+nva]]; val+=v; real_val+=v
random.shuffle(train); random.shuffle(val)
print("train",len(train),"val",len(val),"synth_test",len(test),"real_val",len(real_val),flush=True)
for name,data in [("train",train),("val",val)]:
    print(name,{LABELS[i]:sum(1 for _,y in data if y==i) for i in range(6)},flush=True)
json.dump({"real_val":[f for f,_ in real_val]},open(f"{out}/split.json","w"),indent=1)

def make_ds(data,training=False):
    paths=[f for f,_ in data]; ys=[y for _,y in data]
    ds=tf.data.Dataset.from_tensor_slices((paths,ys))
    if training: ds=ds.shuffle(len(data),seed=42,reshuffle_each_iteration=True)
    def load(p,y):
        img=tf.io.read_file(p)
        img=tf.image.decode_image(img,channels=3,expand_animations=False)
        img=tf.image.resize(img,[224,224])
        img.set_shape([224,224,3])
        return tf.cast(img,tf.float32),y
    ds=ds.map(load,num_parallel_calls=tf.data.AUTOTUNE)
    if training:
        aug=tf.keras.Sequential([
            tf.keras.layers.RandomFlip("horizontal"),
            tf.keras.layers.RandomRotation(0.06),
            tf.keras.layers.RandomZoom(0.12),
            tf.keras.layers.RandomContrast(0.15),
        ])
        ds=ds.map(lambda x,y:(aug(x,training=True),y),num_parallel_calls=tf.data.AUTOTUNE)
    return ds.batch(32).prefetch(tf.data.AUTOTUNE)

train_ds=make_ds(train,True); val_ds=make_ds(val); test_ds=make_ds(test); real_ds=make_ds(real_val)
base=tf.keras.applications.MobileNetV2(input_shape=(224,224,3),include_top=False,weights="imagenet")
base.trainable=False
model=tf.keras.Sequential([
    tf.keras.layers.Rescaling(1.0/255), base,
    tf.keras.layers.GlobalAveragePooling2D(),
    tf.keras.layers.Dropout(0.3),
    tf.keras.layers.Dense(128,activation="relu"),
    tf.keras.layers.Dropout(0.2),
    tf.keras.layers.Dense(6,activation="softmax"),
])
counts=np.bincount([y for _,y in train],minlength=6).astype(float)
cw={i:float(len(train)/(6*counts[i])) for i in range(6)}
print("class_weight",cw,flush=True)
callbacks=[tf.keras.callbacks.EarlyStopping(patience=4,restore_best_weights=True,monitor="val_accuracy"),
           tf.keras.callbacks.ModelCheckpoint(f"{out}/best.keras",save_best_only=True,monitor="val_accuracy")]
model.compile(optimizer=tf.keras.optimizers.Adam(1e-3),loss="sparse_categorical_crossentropy",metrics=["accuracy"])
h1=model.fit(train_ds,validation_data=val_ds,epochs=8,class_weight=cw,callbacks=callbacks)
base.trainable=True
for layer in base.layers[:-30]: layer.trainable=False
model.compile(optimizer=tf.keras.optimizers.Adam(1e-5),loss="sparse_categorical_crossentropy",metrics=["accuracy"])
h2=model.fit(train_ds,validation_data=val_ds,epochs=7,class_weight=cw,callbacks=callbacks)
model.save(f"{out}/component_classifier.keras")
for name,ds in [("val_mixed",val_ds),("synth_test",test_ds),("real_val",real_ds)]:
    loss,acc=model.evaluate(ds,verbose=0); print(f"EVAL {name} acc={acc:.4f} loss={loss:.4f}",flush=True)
    # per-class
    yt=np.concatenate([y.numpy() for _,y in ds]); yp=np.argmax(model.predict(ds,verbose=0),axis=1)
    for i,lab in enumerate(LABELS):
        m=yt==i
        if m.sum(): print(f"  {lab}: {np.mean(yp[m]==i):.3f} ({int((yp[m]==i).sum())}/{int(m.sum())})",flush=True)
converter=tf.lite.TFLiteConverter.from_keras_model(model)
tflite=converter.convert()
open(f"{out}/component_detector.tflite","wb").write(tflite)
open(f"{out}/labels.txt","w").write("\n".join(LABELS)+"\n")
print("tflite bytes",len(tflite),flush=True)
