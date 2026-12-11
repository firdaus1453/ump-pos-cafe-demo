import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ump_pos_cafe_demo/main.dart';
import 'package:ump_pos_cafe_demo/providers/pos_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Layar utama POS Cafe menampilkan katalog menu dan tab navigasi', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final provider = PosProvider();
    await provider.initialize(seedDemoIfEmpty: true);

    await tester.pumpWidget(UmpPosCafeApp(posProvider: provider));
    await tester.pumpAndSettle();

    expect(find.text('Kopi Susu Gula Aren'), findsOneWidget);
    expect(find.text('Kasir'), findsOneWidget);
    expect(find.text('Meja'), findsOneWidget);
    expect(find.text('Sinkron'), findsOneWidget);
  });
}
