# Panduan Setup AR Periksa Komponen Rusak

Panduan ini untuk menjalankan aplikasi `ar_maintenance` dari repositori ini. Target utama aplikasi adalah Windows dan Android.

## 1. Prasyarat

- Flutter SDK dengan Dart SDK `^3.13.1`
- Git
- Untuk Windows: Visual Studio dengan workload *Desktop development with C++*
- Untuk Android: Android SDK dari Android Studio, serta perangkat Android atau emulator

Periksa instalasi Flutter dengan:

```powershell
flutter doctor
```

## 2. Clone Repositori

```powershell
git clone https://github.com/Lunatic-1/AR-Periksa-komponen-rusak-.git
cd AR-Periksa-komponen-rusak-
```

## 3. Unduh Paket

```powershell
flutter pub get
```

Perintah ini mengunduh paket yang tercantum di `pubspec.yaml`, antara lain `tflite_flutter`, `camera`, `image_picker`, `file_selector`, `image`, `permission_handler`, dan `shared_preferences`.

## 4. Jalankan Aplikasi

### Windows

```powershell
flutter run -d windows
```

Di Windows, foto komponen dapat dipilih melalui tombol Pilih Foto. Kamera juga dapat dipakai apabila kamera perangkat terdeteksi.

### Android

Hubungkan perangkat Android dengan USB debugging aktif, atau jalankan emulator, lalu:

```powershell
flutter devices
flutter run
```

### Chrome Tidak Didukung

Aplikasi tidak dapat dijalankan di Chrome karena `tflite_flutter` menggunakan `dart:ffi`. Gunakan target Windows atau Android.

## 5. Memeriksa Model

Setelah aplikasi terbuka:

1. Buka menu Pindai AI.
2. Tunggu sampai status berubah menjadi "Model siap".
3. Ambil foto komponen atau pilih foto dari galeri/file.
4. Baca label, status normal atau rusak, dan tingkat keyakinan yang ditampilkan.

Model yang dipakai adalah `assets/models/component_detector.tflite` dengan label di `assets/labels/labels.txt`. Kedua berkas tersebut sudah ada di repositori dan terdaftar sebagai aset di `pubspec.yaml`, jadi tidak perlu disalin manual.

Hasil dengan tingkat keyakinan di bawah 60% tidak disimpan dan aplikasi akan meminta foto ulang. Hasil minimal 60% tersimpan di riwayat scan lokal pada perangkat.

## 6. Masalah Umum

- **Model gagal dimuat**: pastikan berkas `assets/models/component_detector.tflite` dan `assets/labels/labels.txt` ada, lalu jalankan ulang `flutter pub get`.
- **Error build Windows setelah update Visual Studio**: bersihkan cache build, lalu jalankan lagi.

  ```powershell
  flutter clean
  flutter pub get
  flutter run -d windows
  ```

- **Kamera tidak terdeteksi**: gunakan tombol Pilih Foto atau Galeri untuk memilih foto komponen dari penyimpanan.
- **Izin kamera ditolak**: izinkan akses kamera dari pengaturan perangkat, atau gunakan foto dari galeri/file.
- **Hasil selalu diminta foto ulang**: tingkat keyakinan model di bawah 60%. Ambil foto lebih dekat, terang, dan fokus pada satu komponen FAN, GPU, atau RAM.

## 7. Catatan

- Visualisasi objek 3D Augmented Reality belum diaktifkan karena model 3D komponen belum dibuat. Fungsi yang berjalan adalah pemeriksaan komponen dari foto, panduan SOP, dan riwayat scan lokal.
- Komponen yang didukung model saat ini hanya FAN, GPU, dan RAM.
- Detail model dan hasil pengujiannya ada di [MODEL.md](MODEL.md), dan ringkasan proyek ada di [README.md](README.md).
