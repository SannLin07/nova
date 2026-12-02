import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/nova_store.dart';
import '../../shared/components.dart';
import '../missions/missions_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<NovaStore>();
    final wide = MediaQuery.sizeOf(context).width > 1050;
    final hero = _Hero(store: s);
    final missions = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          'A little progress, every day.',
          trailing: TextButton(
            onPressed: () => context.go('/missions'),
            child: const Text('View all ↗', style: TextStyle(fontSize: 12)),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(bottom: 20),
          child: Text(
            'YOUR NEXT MISSIONS',
            style: TextStyle(
              color: NovaTheme.of(context).muted,
              fontSize: 10,
              letterSpacing: 2,
            ),
          ),
        ),
        if (s.missions.isEmpty)
          const EnergyCard(child: Text('Create your first mission to begin.'))
        else
          ...s.missions.take(3).map((m) => MissionCard(m, compact: true)),
        const SizedBox(height: 18),
        _FocusInvite(store: s),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'YOUR DAILY DOSE OF POSSIBILITY',
                    style: TextStyle(
                      color: purple.withValues(alpha: .9),
                      fontSize: 10,
                      letterSpacing: 2.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Good ${DateTime.now().hour < 12
                        ? 'morning'
                        : DateTime.now().hour < 17
                        ? 'afternoon'
                        : 'evening'}, ${s.name}.',
                    style: const TextStyle(
                      fontSize: 24,
                      letterSpacing: -.6,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
              decoration: BoxDecoration(
                border: Border.all(color: NovaTheme.of(context).border),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.local_fire_department_outlined,
                    color: AppColors.gold,
                    size: 16,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${s.streak} day streak',
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 30),
        hero,
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, box) {
            final stats = [
              Metric(
                'Today’s focus',
                '${s.todayMinutes} min',
                Icons.timelapse_rounded,
                cyan,
              ),
              Metric(
                'Missions complete',
                '${s.completed}/${s.missions.length}',
                Icons.task_alt_rounded,
                purple,
              ),
              Metric(
                'Experience earned',
                '${s.xp} XP',
                Icons.auto_awesome_rounded,
                AppColors.gold,
              ),
            ];
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < stats.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(child: stats[i]),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 32),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 7, child: missions),
              const SizedBox(width: 28),
              Expanded(flex: 4, child: _Journey(store: s)),
            ],
          )
        else ...[
          missions,
          const SizedBox(height: 24),
          _Journey(store: s),
        ],
        const SizedBox(height: 30),
        Center(
          child: Text(
            'A small step for you. A giant leap for your universe.',
            style: TextStyle(color: NovaTheme.of(context).muted, fontSize: 11),
          ),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.store});
  final NovaStore store;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, b) {
      final narrow = b.maxWidth < 650;
      final copy = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (!narrow)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: purple.withValues(alpha: .11),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: purple.withValues(alpha: .18)),
              ),
              child: Text(
                '✦  A UNIVERSE OF YOU',
                style: TextStyle(
                  fontSize: 9,
                  letterSpacing: 1.8,
                  color: NovaTheme.of(context).text,
                ),
              ),
            ),
          if (!narrow) const SizedBox(height: 23),
          Text(
            'Your universe\nstarts here.',
            style: TextStyle(
              fontSize: narrow ? 36 : 52,
              height: 1.08,
              fontWeight: FontWeight.w600,
              letterSpacing: -2,
            ),
          ),
          const SizedBox(height: 17),
          Text(
            'Every small step creates\na brighter future.',
            style: TextStyle(
              color: NovaTheme.of(context).muted,
              fontSize: 14,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 27),
          PrimaryButton(
            'Explore today',
            onPressed: () => context.go('/missions'),
          ),
        ],
      );
      final art = SizedBox(
        width: double.infinity,
        height: narrow ? 300 : 400,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              bottom: -35,
              child: Opacity(
                opacity: .5,
                child: Planet(
                  size: narrow ? 190 : 250,
                  color: AppColors.lavenderPlanet,
                ),
              ),
            ),
            const Positioned(
              right: 12,
              top: 22,
              child: Planet(size: 45, color: AppColors.peachPlanet),
            ),
            const Positioned(
              left: 10,
              top: 70,
              child: Icon(Icons.add, color: cyan, size: 17),
            ),
            const Positioned(
              right: 50,
              bottom: 50,
              child: Icon(Icons.auto_awesome, color: AppColors.gold, size: 20),
            ),
            Positioned(
              top: narrow ? -10 : 6,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: NovaTheme.of(context).elevated,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: NovaTheme.of(context).border),
                ),
                child: Text(
                  store.mood == NovaMood.celebrating
                      ? 'You’re doing amazing! ✦'
                      : store.mood == NovaMood.happy
                      ? store.message
                      : 'Hey, ${store.name}. Let’s grow! ✦',
                  style: TextStyle(
                    fontSize: 11,
                    color: NovaTheme.of(context).text,
                  ),
                ),
              ),
            ),
            NovaCharacter(
              size: narrow ? 245 : 320,
              mood: store.mood,
              eventId: store.character.configuration.eventId,
              expression: store.character.configuration.expression,
              energy: store.companionEnergy,
              onTap: store.greet,
              animate: store.animations,
              outfit: store.outfit,
            ),
            Positioned(
              bottom: 0,
              left: 5,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: NovaTheme.of(context).elevated,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: NovaTheme.of(context).border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.circle, size: 6, color: cyan),
                    const SizedBox(width: 7),
                    Text(
                      'NOVA · ${store.mood == NovaMood.working ? 'In the flow' : 'Your cosmic companion'}',
                      style: TextStyle(
                        color: NovaTheme.of(context).text,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
      return Container(
        width: double.infinity,
        clipBehavior: Clip.hardEdge,
        padding: EdgeInsets.all(narrow ? 22 : 38),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: purple.withValues(alpha: .2)),
          gradient: NovaTheme.of(context).hero,
        ),
        child: narrow
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [copy, const SizedBox(height: 25), art],
              )
            : Row(
                children: [
                  Expanded(child: copy),
                  Expanded(child: art),
                ],
              ),
      );
    },
  );
}

class _FocusInvite extends StatelessWidget {
  const _FocusInvite({required this.store});
  final NovaStore store;
  @override
  Widget build(BuildContext context) => EnergyCard(
    color: NovaTheme.of(context).elevated,
    padding: 20,
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: cyan.withValues(alpha: .08),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.headphones_rounded, color: cyan),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Find your flow.',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 6),
              Text(
                'A little quiet. A lot of possibility.',
                style: TextStyle(
                  color: NovaTheme.of(context).muted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Enter focus mode',
          onPressed: () => context.go('/focus'),
          icon: const Icon(Icons.arrow_forward_rounded, color: cyan),
        ),
      ],
    ),
  );
}

class _Journey extends StatelessWidget {
  const _Journey({required this.store});
  final NovaStore store;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionHeading('Your next chapter'),
      EnergyCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: Planet(size: 115)),
            const SizedBox(height: 15),
            Text(
              'LEVEL ${store.level} · NEW EXPLORER',
              style: const TextStyle(
                color: purple,
                fontSize: 10,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Little steps.\nLimitless horizons.',
              style: TextStyle(fontSize: 24, height: 1.2, letterSpacing: -.7),
            ),
            const SizedBox(height: 20),
            LinearProgressIndicator(
              value: (store.xp % 250) / 250,
              borderRadius: BorderRadius.circular(5),
              color: purple,
              backgroundColor: NovaTheme.of(context).border,
              minHeight: 5,
            ),
            const SizedBox(height: 10),
            Text(
              '${store.xp % 250} / 250 XP to level ${store.level + 1}',
              style: TextStyle(
                color: NovaTheme.of(context).muted,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 15),
            TextButton(
              onPressed: () => context.go('/universe'),
              child: const Text(
                'Visit your universe ↗',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
