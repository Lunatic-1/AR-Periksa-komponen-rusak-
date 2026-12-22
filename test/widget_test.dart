import 'package:flutter_test/flutter_test.dart';

import 'package:ar_maintenance/main.dart';

void main() {
  testWidgets('Beranda menampilkan fungsi pemeriksaan komponen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ARMaintenanceApp());
    await tester.pump();

    expect(find.text('AR Periksa Komponen Rusak'), findsOneWidget);
    expect(find.text('Mulai Periksa Komponen'), findsOneWidget);
    expect(find.text('Komponen yang didukung'), findsOneWidget);
    expect(find.text('FAN'), findsOneWidget);
    expect(find.text('GPU'), findsOneWidget);
    expect(find.text('RAM'), findsOneWidget);
  });
}
