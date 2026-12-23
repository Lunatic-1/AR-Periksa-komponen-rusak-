
# AR Periksa Komponen Rusak (`ar_maintenance`)

Aplikasi Flutter (**AR Diagnostic Hub**) untuk membantu pemeriksaan awal kerusakan komponen komputer (PC) menggunakan klasifikasi gambar berbasis TensorFlow Lite (MobileNetV2), panduan SOP perbaikan, serta integrasi tampilan Augmented Reality (AR).


## Fitur Utama

- **Dashboard Monitoring Hardware** (`lib/screens/home_screen.dart`)
  Menampilkan ringkasan status komponen dan akses cepat ke fitur pemindaian AI maupun AR.
- **Pindai AI Komponen** (`lib/screens/scanner_screen.dart`, `lib/services/ai_service.dart`)
  Mengklasifikasikan foto komponen melalui kamera, galeri, atau pemilih file desktop (*file selector*) ke dalam 6 kelas:
  - `FAN_normal` / `FAN_damaged`
  - `GPU_normal` / `GPU_damaged`
  - `RAM_normal` / `RAM_damaged`
- **Hasil Diagnosa & Detail Komponen** (`lib/screens/result_screen.dart`, `lib/screens/component_detail_screen.dart`)
  Menampilkan status kesehatan komponen, persentase keyakinan (*confidence*) model, deskripsi temuan, dan langkah-langkah perbaikan.
- **Panduan & SOP Perbaikan** (`lib/screens/maintenance_screen.dart`)
  Daftar panduan perawatan dan perbaikan komponen lengkap dengan fitur pencarian dan filter status (*Komponen Rusak*, *Perlu Perhatian*, *Kondisi Baik*).
- **Mode AR Scan** (`lib/screens/ar_scan_screen.dart`)
  Antarmuka pemindaian AR menggunakan `ar_flutter_plugin` untuk penempatan objek komponen pada bidang kamera.

## Teknologi & Package Utama

- **Framework:** Flutter (Dart SDK `^3.13.1`)
- **AI / Machine Learning:** `tflite_flutter`, `image`
- **Kamera & Input Gambar:** `camera`, `image_picker`, `file_selector`, `permission_handler`
- **Augmented Reality:** `ar_flutter_plugin`, `vector_math`

## Struktur Proyek

```text
├── assets/
│   ├── labels/labels.txt                 # Daftar label 6 kelas model
│   └── models/component_detector.tflite  # Model TFLite deteksi komponen
├── dataset/                              # Dataset gambar komponen (train/test)
├── lib/
│   ├── data/sample_components.dart       # Data contoh komponen & SOP perbaikan
│   ├── models/component_model.dart       # Model data komponen
│   ├── screens/                          # Halaman UI (Home, Scanner, Result, Detail, SOP, AR)
│   ├── services/                         # AiService, CameraService, ApiService
│   └── widgets/                          # Komponen UI reusable (Card & ScanOverlay)
├── training/
│   └── train_mixed.py                    # Script training ulang model
├── MODEL.md                              # Dokumentasi arsitektur, riwayat, & hasil uji model
└── pubspec.yaml
````


## Prasyarat

- **Flutter SDK** & **Dart SDK** (`^3.13.1`)
- **Untuk Windows (Desktop):** Visual Studio dengan workload _Desktop development with C++_
- **Untuk Android:** Android SDK & perangkat Android fisik (disarankan untuk kamera/AR) dengan _USB Debugging_ aktif, atau Android Emulator

## Cara Menjalankan

1. **Clone repositori dan masuk ke folder proyek:**

   ```powershell
   git clone https://github.com/Lunatic-1/AR-Periksa-komponen-rusak-.git
   cd AR-Periksa-komponen-rusak-
   ```

2. **Unduh dependencies:**

   ```powershell
   flutter pub get
   ```

3. **Jalankan aplikasi:**
   - **Di Windows (Desktop)** — cocok untuk mengetes AI menggunakan fitur pilih file foto:
     ```powershell
     flutter run -d windows
     ```
   - **Di Android** — untuk menggunakan kamera HP & AR:
     ```powershell
     flutter devices
     flutter run
     ```

> **Tips Windows:** Jika muncul error CMake terkait path `cl.exe` setelah update Visual Studio, bersihkan cache build terlebih dahulu:
>
> ```powershell
> flutter clean
> flutter pub get
> flutter run -d windows
> ```

## Informasi Model AI

Model menggunakan **MobileNetV2** (pretrained ImageNet) dengan input ukuran `224x224` piksel RGB mentah `0–255` (normalisasi `Rescaling(1/255)` sudah tertanam di dalam model). Detail lengkap hasil pengujian dan keterbatasan model dapat dilihat di [MODEL.md](MODEL.md).

## Keterbatasan Saat Ini

- **Cakupan AI:** Model saat ini baru mendukung `FAN`, `GPU`, dan `RAM` (6 kelas), dengan data rusak yang sebagian besar masih berasal dari dataset sintetis. Hasil diagnosa merupakan indikasi awal dan tetap perlu pemeriksaan visual.
- **Aset 3D AR:** File model 3D `.gltf` (`ram.gltf`, `gpu.gltf`, `motherboard.gltf`, `fan.gltf`, `psu.gltf`) yang direferensikan di `lib/data/sample_components.dart` belum tersedia di folder `assets/models/`.
- **Penyimpanan Data:** Data komponen dan ringkasan dashboard masih menggunakan data contoh statis dari `lib/data/sample_components.dart` (belum ada penyimpanan riwayat scan persisten atau backend API).
