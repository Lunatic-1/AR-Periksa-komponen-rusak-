import 'dart:convert';

/// Satu catatan riwayat pemeriksaan yang tersimpan di perangkat.
class ScanHistoryEntry {
  final String label;
  final double confidence;
  final DateTime scannedAt;

  const ScanHistoryEntry({
    required this.label,
    required this.confidence,
    required this.scannedAt,
  });

  String get component => label.split('_').first;
  bool get isDamaged => label.endsWith('_damaged');

  Map<String, Object> toJson() => {
    'label': label,
    'confidence': confidence,
    'scannedAt': scannedAt.toIso8601String(),
  };

  factory ScanHistoryEntry.fromJson(Map<String, dynamic> json) {
    return ScanHistoryEntry(
      label: json['label'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      scannedAt: DateTime.parse(json['scannedAt'] as String),
    );
  }

  String encode() => jsonEncode(toJson());

  factory ScanHistoryEntry.decode(String source) {
    return ScanHistoryEntry.fromJson(
      jsonDecode(source) as Map<String, dynamic>,
    );
  }
}
