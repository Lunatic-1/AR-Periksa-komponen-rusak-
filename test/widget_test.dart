import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ar_maintenance/main.dart';
import 'package:ar_maintenance/models/scan_history_entry.dart';

void main() {
  testWidgets('Beranda menampilkan fungsi pemeriksaan komponen', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ARMaintenanceApp());
    await tester.pump();

    expect(find.text('AR Periksa Komponen Rusak'), findsOneWidget);
    expect(find.text('Mulai Periksa Komponen'), findsOneWidget);
    expect(find.text('Komponen yang didukung'), findsOneWidget);
    expect(find.text('FAN'), findsOneWidget);
    expect(find.text('GPU'), findsOneWidget);
    expect(find.text('RAM'), findsOneWidget);
  });

  test('Riwayat scan bisa disimpan dan dibaca kembali', () {
    final entry = ScanHistoryEntry(
      label: 'GPU_damaged',
      confidence: 0.91,
      scannedAt: DateTime(2026, 12, 22, 22, 5),
    );
    final restored = ScanHistoryEntry.decode(entry.encode());
    expect(restored.label, 'GPU_damaged');
    expect(restored.component, 'GPU');
    expect(restored.isDamaged, isTrue);
    expect(restored.confidence, 0.91);
    expect(restored.scannedAt, entry.scannedAt);
  });
}
