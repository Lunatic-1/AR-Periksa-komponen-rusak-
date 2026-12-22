# Model deteksi komponen

Model: MobileNetV2 (pretrained ImageNet) + head klasifikasi 6 kelas,
dikonversi ke TensorFlow Lite. Input foto 224x224, piksel mentah 0-255
(layer Rescaling 1/255 ada di dalam model, jangan dibagi 255 di aplikasi).

Label: FAN_damaged, FAN_normal, GPU_damaged, GPU_normal,
RAM_damaged, RAM_normal.

## Riwayat model

- Model awal dilatih hanya dari dataset sintetis. Saat diuji 22 Des 2026
  dengan foto asli dari folder dataset/, model awal memprediksi
  RAM_damaged untuk semua foto FAN, GPU, dan RAM normal.
- Model 22 Des 2026 dilatih ulang (training/train_mixed.py) dari
  campuran dataset sintetis 6 kelas dan foto normal asli FAN/GPU/RAM
  dari folder dataset/, dengan sebagian foto asli disisihkan sebagai
  data uji yang tidak dipakai training.

## Hasil uji model 22 Des 2026

- Foto asli yang disisihkan (tidak dipakai training): 71/74 benar (95,9%)
  pada file .tflite final.
- Dataset sintetis test: 156/180 benar (86,7%) pada file .tflite final.

Keterbatasan: kelas rusak sebagian besar masih berasal dari data
sintetis, karena foto komponen rusak asli yang tersedia sangat sedikit.
Hasil aplikasi adalah indikasi awal dari foto, bukan vonis kerusakan;
komponen tetap perlu diperiksa secara visual.
