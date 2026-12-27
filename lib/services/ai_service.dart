// lib/services/ai_service.dart
// GANTI file kosong di repo AR-Periksa-komponen-rusak- dengan file ini.
//
// Tugas file ini cuma 3 langkah:
//   1. loadModel()  -> muat component_detector.tflite + labels.txt dari assets
//   2. classify()   -> ubah foto jadi angka 224x224x3, jalankan model
//   3. kembalikan label + confidence tertinggi
//
// PERINGATAN PALING PENTING:
//   Input model ini harus piksel MENTAH 0-255 (float), JANGAN dibagi 255.
//   Model sudah punya layer Rescaling(1/255) di dalamnya. Kalau kamu
//   bagi 255 dulu di sini, model akan prediksi RAM_damaged untuk semua
//   foto. Itu sudah terbukti waktu pengujian 11 Nov 2026.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../models/detection_result.dart';

export '../models/detection_result.dart';

class AiService {
  // Model dimuat sekali dan dipakai bersama. Menutup interpreter
  // lalu memuat ulang berulang kali bisa menutup aplikasi karena
  // crash native, jadi dispose tidak menutup model.
  static Interpreter? _interpreter;
  static List<String> _labels = [];
  static bool _isLoaded = false;

  bool get isLoaded => _isLoaded;

  /// Panggil SEKALI saat app start, sebelum scan pertama.
  /// Contoh pemakaian: await aiService.loadModel();
  Future<void> loadModel() async {
    if (_isLoaded) return;

    // 1. Baca labels.txt dari assets
    final labelsData = await rootBundle.loadString('assets/labels/labels.txt');
    _labels = labelsData
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    // Isi yang benar (urutan alfabetis, sama seperti saat training):
    // FAN_damaged, FAN_normal, GPU_damaged, GPU_normal,
    // RAM_damaged, RAM_normal

    if (_labels.length != 6) {
      throw StateError(
        'labels.txt harus berisi 6 label, ditemukan ${_labels.length}.',
      );
    }

    // 2. Muat model .tflite dari assets
    _interpreter = await Interpreter.fromAsset(
      'assets/models/component_detector.tflite',
    );

    _isLoaded = true;
  }

  /// Terima foto (File dari kamera / galeri), kembalikan prediksi.
  Future<DetectionResult> classify(File imageFile) async {
    if (!_isLoaded || _interpreter == null) {
      throw StateError('Model belum dimuat. Panggil await loadModel() dulu.');
    }

    final bytes = await imageFile.readAsBytes();
    return classifyBytes(bytes);
  }

  /// Versi yang sama, tapi inputnya bytes (berguna kalau fotonya
  /// sudah di-memory, bukan dari File).
  Future<DetectionResult> classifyBytes(Uint8List bytes) async {
    if (!_isLoaded || _interpreter == null) {
      throw StateError('Model belum dimuat. Panggil await loadModel() dulu.');
    }

    // --- LANGKAH A: decode gambar ---
    // Gambar unduhan dari Chrome sering berformat WebP/AVIF atau
    // JPEG progresif yang gagal dibaca decoder biasa, jadi ada
    // jalur cadangan memakai codec gambar bawaan Flutter.
    var decoded = img.decodeImage(bytes);
    decoded ??= await _decodeWithFlutterCodec(bytes);
    if (decoded == null) {
      throw ArgumentError('Gambar tidak bisa dibaca.');
    }
    // Gambar transparan diratakan ke latar putih agar piksel
    // transparan tidak terbaca hitam oleh model.
    if (decoded.numChannels == 4) {
      final flat = img.Image(
        width: decoded.width,
        height: decoded.height,
        numChannels: 3,
      );
      img.fill(flat, color: img.ColorRgb8(255, 255, 255));
      decoded = img.compositeImage(flat, decoded);
    }

    // Foto kamera HP sering menyimpan orientasi di EXIF. Terapkan
    // orientasinya dulu agar komponen tidak terbalik saat dianalisis.
    final oriented = img.bakeOrientation(decoded);

    // --- LANGKAH B: resize ke 224x224 (ukuran saat training) ---
    final resized = img.copyResize(oriented, width: 224, height: 224);

    // --- LANGKAH C: susun input [1][224][224][3] ---
    // Urutan loop: y (baris) -> x (kolom) -> channel RGB.
    // Nilai piksel dibiarkan 0-255, TIDAK dibagi 255. Lihat peringatan
    // di atas file.
    final input = List.generate(
      1,
      (_) => List.generate(
        224,
        (y) => List.generate(224, (x) {
          final pixel = resized.getPixel(x, y);
          return <double>[
            pixel.r.toDouble(),
            pixel.g.toDouble(),
            pixel.b.toDouble(),
          ];
        }),
      ),
    );

    // --- LANGKAH D: jalankan model ---
    // Output: [1][6], satu skor per label.
    final output = List.generate(1, (_) => List.filled(6, 0.0));
    _interpreter!.run(input, output);

    // --- LANGKAH E: ambil skor tertinggi ---
    final scores = output[0];
    var bestIndex = 0;
    for (var i = 1; i < scores.length; i++) {
      if (scores[i] > scores[bestIndex]) bestIndex = i;
    }

    return DetectionResult(
      label: _labels[bestIndex],
      confidence: scores[bestIndex],
    );
  }

  /// Cadangan decode memakai codec bawaan Flutter (mendukung
  /// WebP dan format unduhan browser lain yang tidak terbaca
  /// package image).
  Future<img.Image?> _decodeWithFlutterCodec(Uint8List bytes) async {
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final data = await frame.image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (data == null) return null;
      return img.Image.fromBytes(
        width: frame.image.width,
        height: frame.image.height,
        bytes: data.buffer,
        numChannels: 4,
      );
    } catch (_) {
      return null;
    }
  }

  void dispose() {
    // Sengaja kosong: model tetap hidup selama aplikasi berjalan.
  }
}
