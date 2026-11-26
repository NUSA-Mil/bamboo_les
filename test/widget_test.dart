import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bamboo_forest/main.dart';

void main() {
  testWidgets('BambooForestApp loads menu list smoke test', (
    WidgetTester tester,
  ) async {
    // Задаём десктопный размер окна для корректной отрисовки таблицы
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const BambooForestApp());

    // Ждём завершения имитации сетевой задержки (220 мс) в InMemoryDishRepository
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    expect(find.text('Меню ресторана «Бамбуковый Лес»'), findsOneWidget);
    expect(find.text('Битые огурцы с чесноком и чили'), findsOneWidget);
  });
}