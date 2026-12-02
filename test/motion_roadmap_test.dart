import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nova/core/nova_store.dart';
import 'package:nova/core/reward_event.dart';
import 'package:nova/features/universe/universe_screen.dart';
import 'package:nova/main.dart';
import 'package:nova/shared/cosmic_scene.dart';
import 'package:nova/shared/effects/reward_feedback.dart';
import 'package:nova/shared/motion/motion_loop.dart';

import 'store_test.dart' show MemoryRepository;
import 'widget_test.dart' show settle;

void main() {
  test(
    'committed rewards publish XP and new achievements exactly once',
    () async {
      final s = NovaStore(MemoryRepository());
      await s.load();
      expect(s.latestReward, isNull);
      s.completeMission('learn');
      final first = s.latestReward!;
      expect(first.xp, 60);
      expect(first.achievements, [NovaAchievement.firstSteps]);
      s.visitUniverse();
      expect(s.mood, NovaMood.happy);
      s.completeMission('learn');
      expect(identical(s.latestReward, first), true);
      s.xp = 490;
      s.completeMission('read');
      expect(s.latestReward!.leveledUp, true);
      expect(s.latestReward!.level, 3);
      expect(s.latestReward!.sequence, first.sequence + 1);
      expect(s.latestReward!.achievements, isEmpty);
      await s.flush();
      s.dispose();
    },
  );

  test(
    'immediate pause survives restart and resumes the same session',
    () async {
      final repo = MemoryRepository();
      final s = NovaStore(repo);
      await s.load();
      s.startFocus();
      s.pauseFocus();
      await s.flush();
      s.dispose();
      final restored = NovaStore(repo);
      await restored.load();
      expect(restored.paused, true);
      expect(restored.mood, NovaMood.paused);
      expect(restored.remaining, 1500);
      restored.startFocus();
      expect(restored.mood, NovaMood.working);
      expect(restored.paused, false);
      restored.resetFocus();
      await restored.flush();
      restored.dispose();
    },
  );

  test(
    'rest pauses focus, dims the core and preserves earned progress',
    () async {
      var now = DateTime(2026, 11, 12, 10);
      final s = NovaStore(MemoryRepository(), clock: () => now);
      await s.load();
      s.startFocus();
      final startEnergy = s.companionEnergy;
      now = now.add(const Duration(minutes: 5));
      s.tick();
      expect(s.companionEnergy, greaterThan(startEnergy));
      s.setResting(true);
      expect(s.running, false);
      expect(s.remaining, 1200);
      expect(s.mood, NovaMood.sleeping);
      expect(s.companionEnergy, lessThan(startEnergy));
      s.setResting(false);
      expect(s.mood, NovaMood.paused);
      expect(s.xp, 0);
      expect(s.latestReward, isNull);
      s.startFocus();
      expect(s.resting, false);
      expect(s.mood, NovaMood.working);
      s.resetFocus();
      await s.flush();
      s.dispose();
    },
  );

  testWidgets(
    'Universe arrival restores the latest focus pose without rewards',
    (tester) async {
      final s = NovaStore(MemoryRepository());
      await s.load();
      s.startFocus();
      s.visitUniverse();
      expect(s.mood, NovaMood.walking);
      s.pauseFocus();
      await tester.pump(const Duration(seconds: 2));
      expect(s.mood, NovaMood.paused);
      expect(s.xp, 0);
      expect(s.latestReward, isNull);
      await s.flush();
      s.dispose();
    },
  );

  testWidgets(
    'ambient motion stops for preferences, background and TickerMode',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      Widget host({bool reduced = false, bool ticker = true}) => MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: TickerMode(
            enabled: ticker,
            child: MotionLoop(
              duration: const Duration(seconds: 48),
              builder: (_, value, _) => Text('$value'),
            ),
          ),
        ),
      );
      await tester.pumpWidget(host());
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.binding.hasScheduledFrame, true);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, false);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, true);
      await tester.pumpWidget(host(reduced: true));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.hasScheduledFrame, false);
      await tester.pumpWidget(host(ticker: false));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.hasScheduledFrame, false);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('static reward notices show once and do not restart on rebuild', (
    tester,
  ) async {
    final event = NovaRewardEvent(
      sequence: 1,
      xp: 60,
      level: 2,
      leveledUp: true,
      achievements: [NovaAchievement.firstSteps],
    );
    Widget host(NovaRewardEvent? event) => MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: RewardFeedback(event: event, child: const SizedBox.expand()),
      ),
    );
    await tester.pumpWidget(host(null));
    await tester.pumpWidget(host(event));
    await tester.pump();
    expect(find.text('+60 XP'), findsOneWidget);
    expect(find.text('Welcome to level 2'), findsOneWidget);
    expect(find.text('Unlocked · First steps'), findsOneWidget);
    expect(tester.binding.hasScheduledFrame, false);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('+60 XP'), findsNothing);
    await tester.pumpWidget(host(event));
    expect(find.text('+60 XP'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  test(
    'focus completion reveals a new achievement and level only once',
    () async {
      var now = DateTime(2026, 11, 12, 10);
      final s = NovaStore(MemoryRepository(), clock: () => now);
      await s.load();
      s.xp = 249;
      s.startFocus();
      now = now.add(const Duration(minutes: 1));
      s.tick();
      s.finishFocus();
      final reward = s.latestReward!;
      expect(reward.xp, 2);
      expect(reward.leveledUp, true);
      expect(reward.achievements, [NovaAchievement.inTheFlow]);
      s.finishFocus();
      expect(identical(s.latestReward, reward), true);
      expect(s.xp, 251);
      await s.flush();
      s.dispose();
    },
  );

  testWidgets('unlocked outfit and world selections persist after preview', (
    tester,
  ) async {
    final repo = MemoryRepository();
    final seed = NovaStore(repo);
    await seed.load();
    seed.xp = 500;
    seed.save();
    await seed.flush();
    seed.dispose();
    await tester.pumpWidget(NovaApp(repository: repo));
    await settle(tester);
    await tester.tap(find.text('Universe').last);
    await settle(tester);
    final s = Provider.of<NovaStore>(
      tester.element(find.byType(UniverseScreen)),
      listen: false,
    );
    final target = find.byKey(const ValueKey('outfit-preview-Aurora'));
    await tester.ensureVisible(target);
    await tester.tap(target);
    await settle(tester);
    expect(s.outfit, 'Original');
    await tester.ensureVisible(find.text('Equip outfit'));
    await tester.tap(find.text('Equip outfit'));
    await settle(tester);
    expect(s.outfit, 'Aurora');
    final world = find.byKey(const ValueKey('world-Aurora'));
    await tester.ensureVisible(world);
    await tester.tap(world);
    await settle(tester);
    expect(s.theme, 'Aurora');
    expect(s.xp, 500);
    await s.flush();
    await tester.pumpWidget(const SizedBox());
    final restored = NovaStore(repo);
    await restored.load();
    expect(restored.outfit, 'Aurora');
    expect(restored.theme, 'Aurora');
    restored.dispose();
  });

  testWidgets(
    'reward animation and ambient environment dispose safely in background',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      Widget host(NovaRewardEvent? event) => MaterialApp(
        home: RewardFeedback(
          event: event,
          child: const CosmicBackground(child: SizedBox.expand()),
        ),
      );
      await tester.pumpWidget(host(null));
      await tester.pumpWidget(
        host(
          NovaRewardEvent(
            sequence: 1,
            xp: 40,
            level: 1,
            leveledUp: false,
            achievements: const [],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('+40 XP'), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(find.text('+40 XP'), findsNothing);
      expect(tester.binding.hasScheduledFrame, false);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'locked outfits can be previewed without equipping or granting XP',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(NovaApp(repository: MemoryRepository()));
      await settle(tester);
      await tester.tap(find.text('Universe').last);
      await settle(tester);
      final s = Provider.of<NovaStore>(
        tester.element(find.byType(UniverseScreen)),
        listen: false,
      );
      final target = find.byKey(const ValueKey('outfit-preview-Aurora'));
      await tester.ensureVisible(target);
      await tester.tap(target);
      await settle(tester);
      expect(find.text('Previewing Aurora'), findsOneWidget);
      expect(find.text('Equip outfit'), findsNothing);
      expect(
        tester.widget<NovaCharacter>(find.byType(NovaCharacter).last).outfit,
        'Aurora',
      );
      expect(s.outfit, 'Original');
      expect(s.xp, 0);
      await tester.ensureVisible(find.text('Back to equipped'));
      await tester.tap(find.text('Back to equipped'));
      await settle(tester);
      expect(
        tester.widget<NovaCharacter>(find.byType(NovaCharacter).last).outfit,
        'Original',
      );
      await tester.ensureVisible(find.text('Rest with Nova'));
      await tester.tap(find.text('Rest with Nova'));
      await tester.pump(const Duration(seconds: 2));
      expect(s.mood, NovaMood.sleeping);
      expect(find.text('Wake Nova'), findsOneWidget);
      await tester.tap(find.text('Wake Nova'));
      await settle(tester);
      expect(s.resting, false);
      expect(s.xp, 0);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    },
  );
}
