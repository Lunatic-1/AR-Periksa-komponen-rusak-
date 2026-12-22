/// Hasil satu kali klasifikasi foto oleh model.
class DetectionResult {
  /// Label mentah model, misalnya FAN_normal atau GPU_damaged.
  final String label;

  /// Tingkat keyakinan model, 0.0 sampai 1.0.
  final double confidence;

  const DetectionResult({required this.label, required this.confidence});

  /// Nama komponen tanpa status, misalnya FAN, GPU, atau RAM.
  String get component => label.split('_').first;

  bool get isDamaged => label.endsWith('_damaged');
}
