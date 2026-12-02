import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nova/core/cosmic_world.dart';
import 'package:nova/core/nova_store.dart';
import 'package:nova/features/character/domain/nova_motion.dart';
import 'package:nova/features/character/presentation/widgets/nova_character.dart';
import 'package:nova/main.dart';
import 'package:provider/provider.dart';
import 'package:nova/features/universe/universe_screen.dart';

import 'store_test.dart' show MemoryRepository;
import 'widget_test.dart' show settle;

void main() {
  test(
    'eight worlds preserve unlock gates and new selections survive restart',
    () async {
      final repo = MemoryRepository();
      final s = NovaStore(repo);
      await s.load();
      expect(CosmicWorld.all.length, 8);
      expect(CosmicWorld.all.map((w) => w.name).toSet().length, 8);
      expect(CosmicWorld.all.where((w) => w.level == 1).length, 3);
      for (final world in CosmicWorld.all) {
        final before = s.theme;
        s.updateSettings(newTheme: world.name);
        expect(s.theme, world.level == 1 ? world.name : before);
      }
      s.updateSettings(newTheme: 'Ocean');
      await s.exportSnapshot();
      await s.flush();
      expect(s.xp, 0);
      s.dispose();
      final restored = NovaStore(repo);
      await restored.load();
      expect(restored.theme, 'Ocean');
      restored.dispose();
    },
  );

  testWidgets(
    'actions choose expressions and critical focus actions interrupt previews',
    (tester) async {
      final s = NovaStore(MemoryRepository());
      await s.load();
      s.considerAction();
      expect(s.mood, NovaMood.thinking);
      expect(s.character.configuration.expression, NovaExpression.thinking);
      s.previewCustomization();
      expect(s.character.configuration.expression, NovaExpression.surprised);
      s.startFocus();
      expect(s.mood, NovaMood.working);
      expect(s.character.configuration.expression, isNull);
      expect(NovaFacePose.expressionForMood(s.mood), NovaExpression.focused);
      await tester.pump(const Duration(seconds: 2));
      expect(s.mood, NovaMood.working);
      s.pauseFocus();
      expect(s.mood, NovaMood.paused);
      s.setResting(true);
      expect(NovaFacePose.forMood(s.mood, null).openness, 0);
      s.setResting(false);
      s.xp = 500;
      s.updateSettings(newOutfit: 'Aurora');
      expect(s.character.configuration.expression, NovaExpression.excited);
      await tester.pump(const Duration(seconds: 2));
      expect(s.mood, NovaMood.paused);
      expect(s.character.configuration.expression, isNull);
      s.completeMission('learn');
      expect(s.mood, NovaMood.happy);
      expect(s.character.configuration.expression, isNull);
      expect(s.xp, 560);
      await s.flush();
      s.dispose();
    },
  );

  testWidgets(
    'Universe has automatic faces and world selection updates the actual scene',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(NovaApp(repository: MemoryRepository()));
      await settle(tester);
      await tester.tap(find.text('Universe').last);
      await settle(tester);
      expect(find.text('Expressions'), findsNothing);
      expect(find.text('Moves'), findsNothing);
      final s = Provider.of<NovaStore>(
        tester.element(find.byType(UniverseScreen)),
        listen: false,
      );
      final ocean = find.byKey(const ValueKey('world-Ocean'));
      await tester.ensureVisible(ocean);
      await tester.tap(ocean);
      await settle(tester);
      expect(s.theme, 'Ocean');
      expect(s.character.configuration.expression, NovaExpression.surprised);
      expect(
        tester
            .widget<NovaCharacter>(find.byType(NovaCharacter).last)
            .expression,
        NovaExpression.surprised,
      );
      final glacier = find.byKey(const ValueKey('world-Glacier'));
      await tester.ensureVisible(glacier);
      await tester.tap(glacier);
      await settle(tester);
      expect(find.text('Discover this world at level 5.'), findsOneWidget);
      expect(s.theme, 'Ocean');
      expect(s.character.configuration.expression, NovaExpression.thinking);
      await tester.tap(find.text('Keep exploring'));
      await settle(tester);
      expect(s.xp, 0);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );
}
