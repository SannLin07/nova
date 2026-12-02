import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/nova_store.dart';
import '../../shared/components.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<NovaStore>();
    final days = List.generate(
      7,
      (i) => s.clock().subtract(Duration(days: 6 - i)),
    );
    final total = days.fold<int>(
      0,
      (v, d) => v + (s.activity[NovaStore.dateKey(d)] ?? 0),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PageHeading(
          'Look how far you’ve come',
          'Your progress',
          'Every bit of effort leaves a little stardust.',
        ),
        EnergyCard(
          child: Row(
            children: [
              NovaCharacter(
                size: 110,
                mood: s.mood,
                eventId: s.character.configuration.eventId,
                expression: s.character.configuration.expression,
                energy: s.companionEnergy,
                animate: s.animations,
                outfit: s.outfit,
                onTap: s.greet,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'A brighter orbit, one step at a time.',
                      style: TextStyle(fontSize: 17),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Level ${s.level} · ${s.xp} total XP',
                      style: TextStyle(color: NovaTheme.of(context).muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, b) => Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final metric in [
                Metric(
                  'Daily XP',
                  '${s.todayXp}',
                  Icons.bolt_rounded,
                  AppColors.gold,
                ),
                Metric(
                  'Weekly focus',
                  '${(total / 60).toStringAsFixed(1)} hr',
                  Icons.timelapse_rounded,
                  cyan,
                ),
                Metric(
                  'Missions today',
                  '${s.completed}',
                  Icons.task_alt_rounded,
                  purple,
                ),
                Metric(
                  'Current level',
                  '${s.level}',
                  Icons.public_rounded,
                  AppColors.pink,
                ),
              ])
                SizedBox(
                  width:
                      (b.maxWidth - (b.maxWidth > 650 ? 36 : 12)) /
                      (b.maxWidth > 650 ? 4 : 2),
                  child: metric,
                ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        const SectionHeading('Your week in orbit'),
        EnergyCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Focus activity',
                      style: TextStyle(fontSize: 17),
                    ),
                  ),
                  Text(
                    '$total minutes',
                    style: const TextStyle(color: cyan, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 180,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final d in days)
                      Expanded(
                        child: _ActivityBar(
                          date: d,
                          minutes: s.activity[NovaStore.dateKey(d)] ?? 0,
                          max: math.max(
                            60,
                            days.fold<int>(
                              0,
                              (a, d) => math.max(
                                a,
                                s.activity[NovaStore.dateKey(d)] ?? 0,
                              ),
                            ),
                          ),
                          today: d == days.last,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        EnergyCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.track_changes, color: cyan),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Daily focus goal · ${s.todayMinutes}/${s.goal} min',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              LinearProgressIndicator(
                value: (s.todayMinutes / s.goal).clamp(0, 1),
                color: cyan,
                backgroundColor: NovaTheme.of(context).border,
                minHeight: 7,
                borderRadius: BorderRadius.circular(10),
              ),
              const SizedBox(height: 12),
              Text(
                '${(s.todayMinutes / s.goal * 100).clamp(0, 100).round()}% of your daily intention',
                style: TextStyle(
                  color: NovaTheme.of(context).muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeading('Recent focus sessions'),
        if (s.history.isEmpty)
          EnergyCard(
            child: Row(
              children: [
                Icon(Icons.hourglass_empty, color: NovaTheme.of(context).muted),
                SizedBox(width: 15),
                Expanded(
                  child: Text(
                    'Your story is just beginning. Finish a focus session to see it here.',
                    style: TextStyle(
                      color: NovaTheme.of(context).muted,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ...s.history
              .take(10)
              .map(
                (h) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: EnergyCard(
                    padding: 18,
                    child: Row(
                      children: [
                        const Icon(Icons.headphones_rounded, color: cyan),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${h['minutes']} minutes of deep focus'),
                              const SizedBox(height: 5),
                              Text(
                                (h['date'] as String)
                                    .substring(0, 16)
                                    .replaceFirst('T', ' · '),
                                style: TextStyle(
                                  color: NovaTheme.of(context).muted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '+${h['xp']} XP',
                          style: const TextStyle(color: AppColors.gold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        const SizedBox(height: 20),
        const SectionHeading('Daily mission rhythm'),
        EnergyCard(
          child: Column(
            children: [
              for (final d in days)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          NovaStore.dateKey(d),
                          style: TextStyle(
                            color: NovaTheme.of(context).muted,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Text(
                        '${s.missionActivity[NovaStore.dateKey(d)] ?? 0} completed',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActivityBar extends StatelessWidget {
  const _ActivityBar({
    required this.date,
    required this.minutes,
    required this.max,
    required this.today,
  });
  final DateTime date;
  final int minutes, max;
  final bool today;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: '${NovaStore.dateKey(date)}: $minutes minutes',
    child: Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '$minutes',
          style: TextStyle(
            color: today ? cyan : NovaTheme.of(context).muted,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 650),
          tween: Tween(begin: 0, end: minutes / max),
          builder: (_, value, _) => Container(
            width: 22,
            height: math.max(4, value * 125),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: today
                    ? [cyan, cyan.withValues(alpha: .3)]
                    : [purple, purple.withValues(alpha: .25)],
              ),
            ),
          ),
        ),
        const SizedBox(height: 15),
        Text(
          ['M', 'T', 'W', 'T', 'F', 'S', 'S'][date.weekday - 1],
          style: TextStyle(color: NovaTheme.of(context).muted, fontSize: 11),
        ),
      ],
    ),
  );
}
