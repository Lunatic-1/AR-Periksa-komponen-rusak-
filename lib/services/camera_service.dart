import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

/// Alasan kenapa pengambilan foto tidak menghasilkan gambar.
enum PhotoFailure {
  /// Pengguna menolak izin kamera (masih bisa diminta lagi).
  permissionDenied,

  /// Izin kamera ditolak permanen; pengguna harus buka Pengaturan HP.
  permissionPermanentlyDenied,

  /// Terjadi error tak terduga (kamera tidak ada, dll).
  error,
}

/// Hasil dari ambil foto / pilih galeri.
/// - [file] terisi  -> sukses.
/// - [failure] terisi -> gagal karena alasan tertentu.
/// - dua-duanya null -> pengguna membatalkan (bukan error, jangan tampilkan pesan).
class PhotoResult {
  final File? file;
  final PhotoFailure? failure;

  const PhotoResult._({this.file, this.failure});

  const PhotoResult.success(File file) : this._(file: file);
  const PhotoResult.cancelled() : this._();
  const PhotoResult.failed(PhotoFailure failure) : this._(failure: failure);

  bool get isSuccess => file != null;
  bool get isCancelled => file == null && failure == null;
}

/// Mengurus izin + ambil foto (kamera bawaan HP) + pilih foto (galeri).
/// Tidak pernah melempar exception ke UI: semua dikembalikan lewat [PhotoResult].
class CameraService {
  CameraService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  // Mencegah dobel-klik membuka kamera/galeri dua kali (sumber crash umum).
  bool _busy = false;

  // Foto diperkecil sebelum dikirim ke model supaya hemat memori.
  // Orang 1 bisa menyesuaikan angka ini dengan ukuran input model.
  static const double _maxSide = 1024;
  static const int _quality = 90;

  /// Buka kamera bawaan HP lalu kembalikan fotonya.
  Future<PhotoResult> takePhoto() async {
    if (_busy) return const PhotoResult.cancelled();
    _busy = true;
    try {
      final status = await Permission.camera.request();
      if (status.isPermanentlyDenied) {
        return const PhotoResult.failed(
          PhotoFailure.permissionPermanentlyDenied,
        );
      }
      if (!status.isGranted) {
        return const PhotoResult.failed(PhotoFailure.permissionDenied);
      }
      return await _pick(ImageSource.camera);
    } catch (e) {
      debugPrint('takePhoto error: $e');
      return const PhotoResult.failed(PhotoFailure.error);
    } finally {
      _busy = false;
    }
  }

  /// Buka galeri lalu kembalikan foto yang dipilih.
  /// Android modern memakai Photo Picker sistem, jadi tidak butuh izin khusus.
  Future<PhotoResult> pickFromGallery() async {
    if (_busy) return const PhotoResult.cancelled();
    _busy = true;
    try {
      return await _pick(ImageSource.gallery);
    } catch (e) {
      debugPrint('pickFromGallery error: $e');
      return const PhotoResult.failed(PhotoFailure.error);
    } finally {
      _busy = false;
    }
  }

  Future<PhotoResult> _pick(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: _quality,
    );
    if (picked == null) return const PhotoResult.cancelled();
    return PhotoResult.success(File(picked.path));
  }

  /// Dipanggil UI saat izin ditolak permanen, untuk membuka Pengaturan aplikasi.
  Future<void> openSettings() => openAppSettings();
}
