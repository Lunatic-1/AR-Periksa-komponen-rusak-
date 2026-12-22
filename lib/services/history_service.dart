import 'package:shared_preferences/shared_preferences.dart';

import '../models/scan_history_entry.dart';

/// Penyimpanan riwayat scan di perangkat.
///
/// Riwayat disimpan lokal sebagai JSON, maksimal 50 catatan
/// terakhir. Tidak ada server dan tidak ada data yang dikirim
/// keluar perangkat.
class HistoryService {
  static const _key = 'scan_history_v1';
  static const _maxEntries = 50;

  const HistoryService();

  Future<List<ScanHistoryEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? const <String>[];
    final entries = <ScanHistoryEntry>[];
    for (final item in raw) {
      try {
        entries.add(ScanHistoryEntry.decode(item));
      } catch (_) {
        // Catatan rusak dilewati, riwayat lain tetap ditampilkan.
      }
    }
    entries.sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
    return entries;
  }

  Future<void> add(ScanHistoryEntry entry) async {
    final entries = await load();
    entries.insert(0, entry);
    final trimmed = entries.take(_maxEntries).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, trimmed.map((e) => e.encode()).toList());
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
