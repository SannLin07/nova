import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/cosmic_world.dart';
import '../../core/nova_store.dart';
import '../../shared/components.dart';
import '../../shared/motion/motion_tokens.dart';

class UniverseScreen extends StatefulWidget {
  const UniverseScreen({super.key});
  @override
  State<UniverseScreen> createState() => _UniverseScreenState();
}

class _UniverseScreenState extends State<UniverseScreen> {
  String? previewOutfit;
  final _companion = GlobalKey();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<NovaStore>().visitUniverse();
    });
  }

  void _preview(String outfit) {
    setState(() => previewOutfit = outfit);
    context.read<NovaStore>().previewCustomization();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = _companion.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          alignment: .05,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : MotionTokens.transition,
          curve: MotionTokens.curve,
        );
      }
    });
  }

  void _explore(CosmicWorld world, NovaStore s) {
    if (s.level >= world.level) {
      s.updateSettings(newTheme: world.name);
      return;
    }
    s.considerAction();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(world.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Planet(
              size: 120,
              color: Color(world.color),
              surface: world.surface,
              motion: world.motion,
            ),
            const SizedBox(height: 20),
            Text(world.description, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Text(
              'Discover this world at level ${world.level}.',
              style: const TextStyle(color: purple),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Keep exploring'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<NovaStore>();
    final world = CosmicWorld.named(s.theme) ?? CosmicWorld.all.first;
    final accent = Color(world.color);
    final rank = s.level >= 20
        ? 'Universe Guardian'
        : s.level >= 10
        ? 'Cosmic Voyager'
        : s.level >= 5
        ? 'Space Adventurer'
        : 'New Explorer';
    final outfitLevel = previewOutfit == 'Aurora'
        ? 3
        : previewOutfit == 'Stardust'
        ? 5
        : 1;
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'YOUR COSMIC COMPANION',
          style: TextStyle(fontSize: 10, letterSpacing: 2, color: accent),
        ),
        const SizedBox(height: 12),
        const Text(
          'Always in sync\nwith you.',
          style: TextStyle(
            fontSize: 30,
            height: 1.12,
            fontWeight: FontWeight.w600,
            letterSpacing: -.8,
          ),
        ),
        const SizedBox(height: 12),
        _ActionCaption(store: s),
        const SizedBox(height: 18),
        AnimatedSize(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : MotionTokens.transition,
          curve: MotionTokens.curve,
          alignment: Alignment.topLeft,
          child: previewOutfit == null
              ? const SizedBox.shrink()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Previewing $previewOutfit',
                      style: const TextStyle(color: cyan),
                    ),
                    if (s.level < outfitLevel)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'Unlock at level $outfitLevel',
                          style: TextStyle(color: NovaTheme.of(context).muted),
                        ),
                      ),
                    Wrap(
                      spacing: 6,
                      children: [
                        if (s.level >= outfitLevel)
                          FilledButton(
                            onPressed: () {
                              s.updateSettings(newOutfit: previewOutfit!);
                              setState(() => previewOutfit = null);
                            },
                            child: const Text('Equip outfit'),
                          ),
                        TextButton(
                          onPressed: () => setState(() => previewOutfit = null),
                          child: const Text('Back to equipped'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
        ),
        OutlinedButton.icon(
          onPressed: () => s.setResting(!s.resting),
          icon: Icon(
            s.resting ? Icons.wb_sunny_outlined : Icons.bedtime_outlined,
          ),
          label: Text(
            s.resting
                ? 'Wake Nova'
                : s.running
                ? 'Pause focus & rest'
                : 'Rest with Nova',
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'LEVEL ${s.level} · ${rank.toUpperCase()}',
          style: TextStyle(color: accent, fontSize: 10, letterSpacing: 1.5),
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: s.xp % 250 / 250,
          color: accent,
          backgroundColor: NovaTheme.of(context).border,
          minHeight: 5,
          borderRadius: BorderRadius.circular(10),
        ),
        const SizedBox(height: 8),
        Text(
          '${s.xp} total XP · ${250 - s.xp % 250} XP to your next chapter',
          style: TextStyle(color: NovaTheme.of(context).muted, fontSize: 11),
        ),
      ],
    );
    final companion = SizedBox(
      key: _companion,
      width: 285,
      height: 290,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 0,
            top: 24,
            child: Opacity(
              opacity: .5,
              child: Planet(
                size: 40,
                color: accent,
                surface: world.surface,
                motion: world.motion,
              ),
            ),
          ),
          const Positioned(
            right: 2,
            bottom: 30,
            child: Opacity(
              opacity: .4,
              child: Planet(
                size: 27,
                color: Color(0xFFC6D3EB),
                surface: PlanetSurface.cratered,
              ),
            ),
          ),
          NovaCharacter(
            size: 270,
            mood: s.mood,
            expression: s.character.configuration.expression,
            eventId: s.character.configuration.eventId,
            outfit: previewOutfit ?? s.outfit,
            energy: s.companionEnergy,
            animate: s.animations,
            onTap: s.greet,
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PageHeading(
          'A world that grows with you',
          'Your universe',
          'Your journey. Your companion. Your own little infinity.',
        ),
        EnergyCard(
          child: LayoutBuilder(
            builder: (context, bounds) => bounds.maxWidth >= 650
                ? Row(
                    children: [
                      companion,
                      const SizedBox(width: 36),
                      Expanded(child: details),
                    ],
                  )
                : Column(
                    children: [companion, const SizedBox(height: 12), details],
                  ),
          ),
        ),
        const SizedBox(height: 30),
        const SectionHeading('Your cosmic collection'),
        Text(
          '${CosmicWorld.all.where((w) => s.level >= w.level).length} worlds ready to explore · ${CosmicWorld.all.length} worlds to discover',
          style: TextStyle(color: NovaTheme.of(context).muted, fontSize: 12),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, bounds) {
            final columns = bounds.maxWidth >= 900
                ? 4
                : bounds.maxWidth >= 600
                ? 3
                : 2;
            final width = (bounds.maxWidth - (columns - 1) * 12) / columns;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final world in CosmicWorld.all)
                  SizedBox(
                    width: width,
                    child: _WorldCard(
                      world: world,
                      selected: s.theme == world.name,
                      unlocked: s.level >= world.level,
                      progress: s.level >= world.level
                          ? s.xp % 250 / 250
                          : s.xp / ((world.level - 1) * 250),
                      onTap: () => _explore(world, s),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 30),
        const SectionHeading('Dress for the adventure'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final item in [
              ('Original', 1, purple),
              ('Aurora', 3, cyan),
              ('Stardust', 5, AppColors.gold),
            ])
              SizedBox(
                width: 145,
                child: InkWell(
                  key: ValueKey('outfit-preview-${item.$1}'),
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => _preview(item.$1),
                  child: EnergyCard(
                    padding: 16,
                    color: (previewOutfit ?? s.outfit) == item.$1
                        ? NovaTheme.of(context).elevated
                        : NovaTheme.of(context).surface,
                    child: Column(
                      children: [
                        Icon(
                          s.level < item.$2
                              ? Icons.lock_outline_rounded
                              : Icons.checkroom_rounded,
                          color: item.$3,
                          size: 30,
                        ),
                        const SizedBox(height: 16),
                        Text(item.$1),
                        const SizedBox(height: 7),
                        Text(
                          s.level < item.$2
                              ? 'Preview · Level ${item.$2}'
                              : s.outfit == item.$1
                              ? 'Equipped ✓'
                              : 'Tap to preview',
                          style: TextStyle(
                            color: NovaTheme.of(context).muted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 30),
        const SectionHeading('Little wins, forever yours'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final badge in [
              ('First steps', s.xp > 0, Icons.auto_awesome),
              ('In the flow', s.history.isNotEmpty, Icons.headphones),
              ('On a roll', s.streak >= 3, Icons.local_fire_department),
              ('Space adventurer', s.level >= 5, Icons.rocket_launch),
            ])
              Tooltip(
                message: badge.$2
                    ? 'Achievement unlocked'
                    : 'Keep exploring to unlock',
                child: SizedBox(
                  width: 145,
                  child: EnergyCard(
                    padding: 18,
                    child: Column(
                      children: [
                        Icon(
                          badge.$3,
                          size: 32,
                          color: badge.$2
                              ? AppColors.gold
                              : NovaTheme.of(context).muted
                                    .withValues(alpha: .35),
                        ),
                        const SizedBox(height: 14),
                        Text(badge.$1, style: const TextStyle(fontSize: 12)),
                        const SizedBox(height: 8),
                        Text(
                          badge.$2 ? 'Unlocked' : 'Still to discover',
                          style: TextStyle(
                            color: NovaTheme.of(context).muted,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ActionCaption extends StatelessWidget {
  const _ActionCaption({required this.store});
  final NovaStore store;
  @override
  Widget build(BuildContext context) {
    final text = switch (store.mood) {
      NovaMood.working => 'In focus, together.',
      NovaMood.paused => 'A little pause. I’m right here.',
      NovaMood.sleeping || NovaMood.tired => 'Recharging under the stars.',
      NovaMood.thinking => 'Thinking it through…',
      NovaMood.celebrating => 'Look at you grow!',
      NovaMood.happy => 'One small win. A brighter universe.',
      NovaMood.encouraging => 'A little discovery, a little delight.',
      NovaMood.walking => 'Let’s explore your universe.',
      _ => 'Ready for your next small step.',
    };
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : MotionTokens.transition,
      child: Align(
        key: ValueKey(text),
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: TextStyle(color: NovaTheme.of(context).muted, height: 1.5),
        ),
      ),
    );
  }
}

class _WorldCard extends StatelessWidget {
  const _WorldCard({
    required this.world,
    required this.selected,
    required this.unlocked,
    required this.progress,
    required this.onTap,
  });
  final CosmicWorld world;
  final bool selected, unlocked;
  final double progress;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : MotionTokens.transition,
    curve: MotionTokens.curve,
    decoration: BoxDecoration(
      color: selected
          ? Color(world.color).withValues(alpha: .10)
          : NovaTheme.of(context).surface,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(
        color: selected
            ? Color(world.color).withValues(alpha: .6)
            : NovaTheme.of(context).border,
      ),
    ),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        key: ValueKey('world-${world.name}'),
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              SizedBox(
                height: 102,
                child: FittedBox(
                  child: Opacity(
                    opacity: unlocked ? 1 : .45,
                    child: Planet(
                      size: 95,
                      color: Color(world.color),
                      surface: world.surface,
                      motion: world.motion,
                      selected: selected,
                      progress: progress,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                world.name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                !unlocked
                    ? 'Level ${world.level} · Locked'
                    : selected
                    ? 'Your current world ✓'
                    : 'Explore this world',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: selected
                      ? Color(world.color)
                      : NovaTheme.of(context).muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
