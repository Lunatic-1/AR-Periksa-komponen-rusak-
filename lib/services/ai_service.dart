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

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class DetectionResult {
  final String label; // contoh: 'GPU_damaged'
  final double confidence; // 0.0 - 1.0
  final bool isDamaged; // true kalau label berakhiran '_damaged'
  final String component; // 'FAN', 'GPU', atau 'RAM'

  const DetectionResult({
    required this.label,
    required this.confidence,
    required this.isDamaged,
    required this.component,
  });
}

class AiService {
  Interpreter? _interpreter;
  List<String> _labels = [];
  bool _isLoaded = false;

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
  DetectionResult classifyBytes(Uint8List bytes) {
    if (!_isLoaded || _interpreter == null) {
      throw StateError('Model belum dimuat. Panggil await loadModel() dulu.');
    }

    // --- LANGKAH A: decode JPG/PNG jadi gambar ---
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw ArgumentError('Gambar tidak bisa dibaca (bukan JPG/PNG?).');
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

    final label = _labels[bestIndex];
    final component = label.split('_').first; // FAN / GPU / RAM
    final isDamaged = label.endsWith('_damaged');

    return DetectionResult(
      label: label,
      confidence: scores[bestIndex],
      isDamaged: isDamaged,
      component: component,
    );
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isLoaded = false;
  }
}
