import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:nova/core/cosmic_world.dart';
import 'package:nova/core/nova_store.dart';
import 'package:nova/features/focus/focus_screen.dart';
import 'package:nova/main.dart';
import 'package:nova/shared/cosmic_scene.dart';

import 'store_test.dart' show MemoryRepository;
import 'widget_test.dart' show settle;

void main() {
  for (final width in [320.0, 390.0]) {
    testWidgets('Focus geometry stays fixed through a session at $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var now = DateTime(2026, 11, 12, 12);
      final s = NovaStore(MemoryRepository(), clock: () => now);
      await s.load();
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: s,
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: const FocusScreen(),
                ),
              ),
            ),
          ),
        ),
      );
      await settle(tester);
      final avatar = find.byKey(const ValueKey('focus-companion'));
      final caption = find.byKey(const ValueKey('focus-caption-slot'));
      final finish = find.byKey(const ValueKey('focus-finish-slot'));
      final avatarRect = tester.getRect(avatar),
          captionRect = tester.getRect(caption),
          finishRect = tester.getRect(finish);
      Future<void> stable() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.getRect(avatar), avatarRect);
        expect(tester.getRect(caption), captionRect);
        expect(tester.getRect(finish), finishRect);
        expect(tester.takeException(), isNull);
      }

      s.startFocus();
      now = now.add(const Duration(seconds: 1));
      s.tick();
      await stable();
      final button = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Finish & save session'),
      );
      expect(button.onPressed, isNull);
      s.pauseFocus();
      await stable();
      s.startFocus();
      now = now.add(const Duration(minutes: 2));
      s.tick();
      await stable();
      expect(
        tester
            .widget<TextButton>(
              find.widgetWithText(TextButton, 'Finish & save session'),
            )
            .onPressed,
        isNotNull,
      );
      s.finishFocus();
      await stable();
      s.greet();
      await stable();
      s.resetFocus();
      await stable();
      await s.flush();
      await tester.pumpWidget(const SizedBox());
      s.dispose();
    });
  }

  testWidgets('avatar taps never insert a Scaffold banner or shift Home', (
    tester,
  ) async {
    await tester.pumpWidget(NovaApp(repository: MemoryRepository()));
    await settle(tester);
    final avatar = find.byType(NovaCharacter);
    final before = tester.getRect(avatar);
    await tester.ensureVisible(avatar);
    final visibleBefore = tester.getRect(avatar);
    await tester.tap(avatar);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(MaterialBanner), findsNothing);
    expect(find.text('✦  Hey, Explorer! You’ve got this.'), findsNothing);
    expect(tester.getRect(avatar), visibleBefore);
    expect(before.size, visibleBefore.size);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets(
    'all planet profiles keep bounds and stop for reduced motion and background',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      Widget host({bool reduced = false}) => MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Center(
            child: Wrap(
              children: [
                for (final world in CosmicWorld.all)
                  Planet(
                    key: ValueKey(world.name),
                    size: 70,
                    color: Color(world.color),
                    surface: world.surface,
                    motion: world.motion,
                  ),
              ],
            ),
          ),
        ),
      );
      expect(CosmicWorld.all.map((w) => w.motion).toSet().length, 8);
      await tester.pumpWidget(host());
      final boxes = [
        for (final world in CosmicWorld.all)
          tester.getRect(find.byKey(ValueKey(world.name))),
      ];
      await tester.pump(const Duration(seconds: 2));
      expect(tester.binding.hasScheduledFrame, true);
      for (var i = 0; i < CosmicWorld.all.length; i++) {
        expect(
          tester.getRect(find.byKey(ValueKey(CosmicWorld.all[i].name))),
          boxes[i],
        );
      }
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, false);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpWidget(host(reduced: true));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.hasScheduledFrame, false);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  test(
    'world palettes change controls and surfaces with readable primary buttons',
    () {
      for (final brightness in Brightness.values) {
        final themes = [
          for (final name in ['Nebula', 'Ocean', 'Ember', 'Rose'])
            AppTheme.build(
              brightness,
              accent: Color(CosmicWorld.named(name)!.color),
              sky: Color(CosmicWorld.named(name)!.sky),
            ),
        ];
        expect(themes.map((t) => t.colorScheme.primary).toSet().length, 4);
        expect(
          themes.map((t) => t.extension<NovaTheme>()!.surface).toSet().length,
          4,
        );
        for (final theme in themes) {
          final a = theme.colorScheme.primary.computeLuminance(),
              b = theme.colorScheme.onPrimary.computeLuminance();
          expect(
            ((a > b ? a : b) + .05) / ((a < b ? a : b) + .05),
            greaterThanOrEqualTo(4.5),
          );
        }
      }
    },
  );
}
