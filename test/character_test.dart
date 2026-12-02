import 'dart:ui' as ui;

import 'package:nova/features/character/data/nova_rig_assets.dart';
import 'package:nova/features/character/domain/nova_motion.dart';
import 'package:nova/features/character/presentation/widgets/nova_rig_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nova/features/character/presentation/character_controller.dart';
import 'package:nova/features/character/presentation/widgets/nova_character.dart';
import 'package:nova/design_system/theme/app_theme.dart';
import 'package:nova/core/nova_store.dart';

import 'store_test.dart' show MemoryRepository;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await NovaRigAssets.load();
  });
  testWidgets(
    'one-shot reactions deduplicate and restore the latest persistent state',
    (tester) async {
      final c = CharacterController();
      c.setWorking();
      c.celebrate('mission:2026-11-11:learn');
      expect(c.configuration.mood, NovaMood.celebrating);
      await tester.pump(const Duration(seconds: 1));
      c.setIdle();
      c.celebrate('mission:2026-11-11:learn');
      await tester.pump(const Duration(seconds: 1));
      expect(c.configuration.mood, NovaMood.idle);
      c.dispose();
    },
  );
  test('energy is bounded and reduced-motion preference is explicit', () {
    final c = CharacterController();
    c.updateEnergy(2);
    expect(c.configuration.energy, 1);
    c.updateEnergy(-1);
    expect(c.configuration.energy, 0);
    c.setReducedMotion(true);
    expect(c.configuration.reducedMotion, true);
    c.dispose();
  });
  testWidgets(
    'all semantic poses render with one consistent model and configurable bounds',
    (tester) async {
      for (final mood in NovaMood.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: NovaCharacter(
                mood: mood,
                width: 180,
                height: 220,
                fit: BoxFit.contain,
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.takeException(), isNull, reason: mood.name);
        expect(
          tester.getSize(find.byType(NovaCharacter)),
          const Size(180, 220),
        );
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'system reduced motion, app switch, background and TickerMode stop loops',
    (tester) async {
      Widget host({
        bool disable = false,
        bool animate = true,
        bool ticker = true,
      }) => MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: disable),
          child: TickerMode(
            enabled: ticker,
            child: NovaCharacter(animate: animate),
          ),
        ),
      );
      for (final widget in [
        host(disable: true),
        host(animate: false),
        host(ticker: false),
      ]) {
        await tester.pumpWidget(widget);
        await tester.pump();
        expect(tester.binding.hasScheduledFrame, false);
      }
      await tester.pumpWidget(host());
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, true);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, false);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, true);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('character reactions follow real mission and focus events', (
    tester,
  ) async {
    final s = NovaStore(MemoryRepository());
    await s.load();
    s.completeMission('learn');
    expect(s.mood, NovaMood.happy);
    s.startFocus();
    await tester.pump(const Duration(seconds: 2));
    expect(s.mood, NovaMood.working);
    s.pauseFocus();
    expect(s.mood, NovaMood.paused);
    await s.flush();
    s.dispose();
  });
  test(
    'v1 snapshots keep progress and persist the new optional theme preference',
    () async {
      final repo = MemoryRepository();
      final s = NovaStore(repo);
      await s.load();
      s.completeMission('read');
      s.updateSettings(newDisplayTheme: 'light');
      await s.flush();
      final restored = NovaStore(repo);
      await restored.load();
      expect(restored.displayTheme, 'light');
      expect(restored.xp, 40);
      expect(restored.completed, 1);
      await restored.flush();
      restored.dispose();
      s.dispose();
    },
  );
  testWidgets('completed focus celebrates once and returns to idle', (
    tester,
  ) async {
    var now = DateTime(2026, 11, 11, 10);
    final s = NovaStore(MemoryRepository(), clock: () => now);
    await s.load();
    s.startFocus();
    now = now.add(const Duration(minutes: 2));
    s.tick();
    s.finishFocus();
    expect(s.mood, NovaMood.celebrating);
    await tester.pump(const Duration(seconds: 2));
    expect(s.mood, NovaMood.idle);
    expect(s.history.length, 1);
    await s.flush();
    s.dispose();
  });
  test('a legacy save without displayTheme remains readable', () async {
    final repo = MemoryRepository();
    final s = NovaStore(repo);
    await s.load();
    s.completeMission('read');
    await s.flush();
    repo.value = repo.value!.replaceAll('"displayTheme":"dark",', '');
    final restored = NovaStore(repo);
    await restored.load();
    expect(restored.displayTheme, 'dark');
    expect(restored.xp, 40);
    await restored.flush();
    restored.dispose();
    s.dispose();
  });
  test('light/dark themes expose readable semantic roles and interpolate', () {
    expect(
      AppTheme.build(Brightness.dark).extension<NovaTheme>()!.background,
      AppColors.background,
    );
    expect(
      NovaTheme.light.text.computeLuminance(),
      lessThan(NovaTheme.light.surface.computeLuminance()),
    );
    expect(
      NovaTheme.dark.text.computeLuminance(),
      greaterThan(NovaTheme.dark.surface.computeLuminance()),
    );
    expect(
      NovaTheme.dark.lerp(NovaTheme.light, 1).surface,
      NovaTheme.light.surface,
    );
  });
  test(
    'the approved rig loads real transparent assets and complete bone regions',
    () async {
      final assets = await NovaRigAssets.load();
      expect(assets.parts.length, 17);
      expect(assets.helmet.width, greaterThan(1000));
      for (final entry in assets.parts.entries) {
        final image = entry.key == 'helmet' ? assets.helmet : assets.atlas;
        expect(entry.value.width, greaterThan(0));
        expect(entry.value.right, lessThanOrEqualTo(image.width));
        expect(entry.value.bottom, lessThanOrEqualTo(image.height));
      }
    },
  );
  test(
    'poses articulate independent joints and all six faces are distinct',
    () {
      final idle = NovaRigPose.forMood(NovaMood.idle, 0),
          wave = NovaRigPose.forMood(NovaMood.happy, 0),
          work = NovaRigPose.forMood(NovaMood.working, 0);
      expect(wave.rightArm, lessThan(-2));
      expect(work.desk, 1);
      expect(work.leftElbow, lessThan(-1));
      expect(idle.lerp(wave, 0).rightArm, idle.rightArm);
      expect(
        NovaFacePose.forExpression(NovaExpression.sleepy).openness,
        lessThan(.5),
      );
      expect(
        NovaFacePose.forExpression(NovaExpression.surprised).roundMouth,
        1,
      );
      expect(NovaFacePose.forExpression(NovaExpression.excited).mouthOpen, 1);
    },
  );
  test('suit previews preserve transparent atlas edges', () async {
    final assets = await NovaRigAssets.load();
    Future<List<int>> alpha(Color color, double tint) async {
      final painter = NovaRigPainter(
        assets: assets,
        pose: NovaRigPose.forMood(NovaMood.idle, 0),
        face: const NovaFacePose(),
        cycle: 0,
        burst: 1,
        energy: 1,
        motion: false,
        floating: false,
        amplitude: 0,
        outfit: 'Aurora',
        gaze: Offset.zero,
        suitColor: color,
        suitTint: tint,
      );
      final recorder = ui.PictureRecorder();
      painter.sprite(
        ui.Canvas(recorder),
        'bootLeft',
        const Rect.fromLTWH(0, 0, 64, 64),
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(64, 64);
      final bytes = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!.buffer.asUint8List();
      final result = [for (var i = 3; i < bytes.length; i += 4) bytes[i]];
      image.dispose();
      picture.dispose();
      return result;
    }

    final original = await alpha(Colors.purple, 0);
    expect(original.first, lessThan(16));
    expect(await alpha(const Color(0xFF48D7E8), 1), original);
    expect(await alpha(const Color(0xFFF8CB79), 1), original);
  });
  testWidgets(
    'live expression changes and rapid pose transitions remain finite',
    (tester) async {
      Widget host(NovaMood mood, NovaExpression expression) => MaterialApp(
        home: NovaCharacter(mood: mood, expression: expression),
      );
      await tester.pumpWidget(host(NovaMood.idle, NovaExpression.happy));
      await tester.pump();
      for (final mood in NovaMood.values) {
        await tester.pumpWidget(host(mood, NovaExpression.focused));
        await tester.pump(const Duration(milliseconds: 140));
        final paint =
            tester
                    .widget<CustomPaint>(
                      find.byWidgetPredicate(
                        (w) => w is CustomPaint && w.painter is NovaRigPainter,
                      ),
                    )
                    .painter!
                as NovaRigPainter;
        expect(paint.pose.leftArm.isFinite, true);
        expect(paint.pose.rightElbow.isFinite, true);
        expect(tester.takeException(), isNull);
      }
      await tester.pump(const Duration(seconds: 2));
      final paint =
          tester
                  .widget<CustomPaint>(
                    find.byWidgetPredicate(
                      (w) => w is CustomPaint && w.painter is NovaRigPainter,
                    ),
                  )
                  .painter!
              as NovaRigPainter;
      expect(paint.face.openness, closeTo(.73, .01));
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'distinct reward event IDs retrigger particles without rebuild repeats',
    (tester) async {
      Widget host(String id) => MaterialApp(
        home: NovaCharacter(mood: NovaMood.celebrating, eventId: id),
      );
      double burst() =>
          (tester
                      .widget<CustomPaint>(
                        find.byWidgetPredicate(
                          (w) =>
                              w is CustomPaint && w.painter is NovaRigPainter,
                        ),
                      )
                      .painter!
                  as NovaRigPainter)
              .burst;
      await tester.pumpWidget(host('first'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      final first = burst();
      await tester.pumpWidget(host('first'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(burst(), greaterThan(first));
      await tester.pumpWidget(host('second'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(burst(), lessThan(first));
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('greeting changes expression without changing XP or progress', (
    tester,
  ) async {
    final s = NovaStore(MemoryRepository());
    await s.load();
    final xp = s.xp;
    s.greet();
    expect(s.mood, NovaMood.happy);
    expect(s.xp, xp);
    expect(s.completed, 0);
    await tester.pump(const Duration(seconds: 2));
    expect(s.mood, NovaMood.idle);
    await s.flush();
    s.dispose();
  });
}
