# AR Periksa Komponen Rusak (`ar_maintenance`)

Aplikasi Flutter untuk pemeriksaan awal kerusakan komponen komputer dari foto. Foto komponen diklasifikasikan di perangkat menggunakan model MobileNetV2 TensorFlow Lite, lalu hasilnya ditampilkan bersama panduan SOP perbaikan.

Komponen yang didukung saat ini adalah FAN, GPU, dan RAM, dengan enam label:

- `FAN_normal` / `FAN_damaged`
- `GPU_normal` / `GPU_damaged`
- `RAM_normal` / `RAM_damaged`

## Fitur yang Sudah Berjalan

- **Beranda** (`lib/screens/home_screen.dart`): menampilkan komponen yang didukung, cara memakai aplikasi, dan riwayat scan terakhir.
- **Pindai AI** (`lib/screens/scanner_screen.dart`, `lib/services/ai_service.dart`): mengambil foto dari kamera, galeri, atau pemilih file, kemudian mengklasifikasikannya ke enam label di atas. Layar ini menampilkan status "Model siap" setelah model berhasil dimuat.
- **Hasil selalu ditampilkan**: foto yang dianalisis tampil di layar hasil beserta status, tingkat keyakinan, dan penjelasan hasil, tanpa gerbang ambang keyakinan.
- **Hasil pemeriksaan** (`lib/screens/result_screen.dart`): menampilkan label, status normal atau rusak, tingkat keyakinan, dan keterangan hasil.
- **Panduan SOP** (`lib/screens/maintenance_screen.dart`, `lib/data/component_guides.dart`): panduan perawatan dan perbaikan FAN, GPU, dan RAM yang dapat dicari.
- **Riwayat scan lokal** (`lib/services/history_service.dart`): hasil pemeriksaan disimpan di perangkat menggunakan `shared_preferences`, maksimal 50 catatan, dan dapat dihapus dari beranda.

## Status Augmented Reality

Visualisasi objek 3D Augmented Reality **belum diaktifkan**. Status ini diatur di `lib/services/ar_service.dart` (`ArService.isAvailable` bernilai `false`) karena model 3D komponen belum dibuat. Layar Mode AR (`lib/screens/ar_scan_screen.dart`) hanya menampilkan keterangan tersebut dan tidak membuka kamera AR.

Aplikasi ini tidak menggunakan Unity, Vuforia, marker, server backend, maupun basis data daring. Klasifikasi foto berjalan sepenuhnya di perangkat pengguna.

## Teknologi yang Digunakan

| Teknologi | Versi/Paket | Fungsi |
| --- | --- | --- |
| Flutter dan Dart | Dart SDK `^3.13.1` | Antarmuka, navigasi, dan logika aplikasi |
| MobileNetV2 | Bobot awal ImageNet | Arsitektur model klasifikasi citra enam label |
| TensorFlow dan Keras (Python) | `training/train_mixed.py` | Pelatihan model dan konversi ke TensorFlow Lite |
| TensorFlow Lite | `tflite_flutter ^0.11.0` | Inferensi model langsung di perangkat |
| Camera | `camera ^0.10.5+9` | Mengambil foto dari kamera |
| Image Picker | `image_picker ^1.1.2` | Memilih foto dari galeri |
| File Selector | `file_selector ^0.9.4` | Memilih berkas foto dari penyimpanan |
| Image | `image ^4.2.0` | Dekode foto, orientasi EXIF, dan resize 224 x 224 piksel |
| Permission Handler | `permission_handler ^13.0.2` | Izin akses kamera |
| Shared Preferences | `shared_preferences ^2.3.2` | Riwayat scan lokal |

## Struktur Proyek

```text
assets/
  labels/labels.txt                  # Enam label model
  models/component_detector.tflite   # Model MobileNetV2 TensorFlow Lite
dataset/                             # Foto komponen untuk pelatihan dan pengujian
lib/
  data/component_guides.dart         # Panduan SOP FAN, GPU, dan RAM
  models/                            # DetectionResult, Component, ScanHistoryEntry
  screens/                           # Beranda, Pindai AI, Hasil, Detail, SOP, Mode AR
  services/                          # AiService, CameraService, HistoryService, ArService
  widgets/                           # Komponen antarmuka
training/train_mixed.py              # Skrip pelatihan ulang model
MODEL.md                             # Riwayat dan hasil uji model
pubspec.yaml
```

Catatan: berkas `training/train.py`, `training/evaluate.py`, `training/convert_tflite.py`, dan `training/requirements.txt` masih kosong. Skrip pelatihan yang berisi adalah `training/train_mixed.py`.

## Cara Menjalankan

Prasyarat:

- Flutter SDK dengan Dart SDK `^3.13.1`
- Untuk Windows: Visual Studio dengan workload *Desktop development with C++*
- Untuk Android: Android SDK dan perangkat atau emulator Android

```powershell
git clone https://github.com/Lunatic-1/AR-Periksa-komponen-rusak-.git
cd AR-Periksa-komponen-rusak-
flutter pub get
flutter run -d windows
```

Untuk Android, hubungkan perangkat atau jalankan emulator, lalu:

```powershell
flutter devices
flutter run
```

Aplikasi tidak dapat dijalankan di Chrome karena `tflite_flutter` menggunakan `dart:ffi`.

## Model AI

Model menggunakan MobileNetV2 dengan bobot awal ImageNet dan kepala klasifikasi enam kelas, dikonversi ke TensorFlow Lite. Masukan model berupa foto 224 x 224 piksel dengan nilai piksel mentah 0-255, karena lapisan `Rescaling(1/255)` sudah berada di dalam model.

Hasil uji model terakhir:

- Foto asli yang disisihkan dari pelatihan: 71/74 benar (95,9%).
- Data uji sintetis: 156/180 benar (86,7%).

Detail riwayat dan keterbatasan model ada di [MODEL.md](MODEL.md).

## Keterbatasan

- Cakupan model baru FAN, GPU, dan RAM. Motherboard, PSU, dan komponen lain belum didukung.
- Kelas rusak sebagian besar masih berasal dari data sintetis karena foto komponen rusak asli yang tersedia sangat sedikit.
- Hasil aplikasi adalah indikasi awal dari foto, bukan vonis kerusakan. Komponen tetap perlu diperiksa secara visual.
- Visualisasi objek 3D AR belum aktif karena model 3D komponen belum dibuat.
