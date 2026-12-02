import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nova/main.dart';

import 'store_test.dart' show MemoryRepository;

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

void main() {
  testWidgets('mobile missions, validation, focus and settings are connected', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(NovaApp(repository: MemoryRepository()));
    await settle(tester);
    expect(find.text('Your universe\nstarts here.'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Missions'));
    await settle(tester);
    await tester.tap(find.text('New mission'));
    await settle(tester);
    await tester.tap(find.text('Save mission'));
    await settle(tester);
    expect(find.text('Give your mission a name.'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).first,
      'Build my universe',
    );
    await tester.tap(find.text('Save mission'));
    await settle(tester);
    await tester.tap(find.text('Focus'));
    await settle(tester);
    expect(find.text('25:00'), findsOneWidget);
    await tester.ensureVisible(find.text('Start focus'));
    await tester.tap(find.text('Start focus'));
    await settle(tester);
    expect(find.text('Pause session'), findsOneWidget);
    await tester.tap(find.text('Pause session'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Profile and settings'));
    await settle(tester);
    expect(find.text('Your preferences'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
  testWidgets('appearance control changes the real app and survives restart', (
    tester,
  ) async {
    final repo = MemoryRepository();
    await tester.pumpWidget(NovaApp(repository: repo));
    await settle(tester);
    await tester.tap(find.byTooltip('Profile and settings'));
    await settle(tester);
    await tester.ensureVisible(find.text('Appearance'));
    await tester.pump();
    await tester.tap(find.byType(DropdownButton<String>));
    await settle(tester);
    await tester.tap(find.text('Light').last);
    await settle(tester);
    expect(
      Theme.of(tester.element(find.text('Appearance'))).brightness,
      Brightness.light,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    await tester.pumpWidget(NovaApp(repository: repo));
    await settle(tester);
    expect(
      Theme.of(tester.element(find.text('Your universe\nstarts here.')))
          .brightness,
      Brightness.light,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
  for (final size in [const Size(320, 780), const Size(1440, 1000)]) {
    testWidgets('all destinations fit at ${size.width}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(NovaApp(repository: MemoryRepository()));
      await settle(tester);
      expect(tester.takeException(), isNull);
      for (final label in ['Missions', 'Focus', 'Progress', 'Universe']) {
        await tester.tap(find.text(label).last);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: label);
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });
  }
}
