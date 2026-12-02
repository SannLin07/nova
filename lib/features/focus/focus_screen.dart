import '../../core/nova_store.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/components.dart';

class FocusScreen extends StatelessWidget {
  const FocusScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<NovaStore>();
    final minutes = (s.remaining ~/ 60).toString().padLeft(2, '0');
    final elapsed = s.duration * 60 - s.remaining;
    final colors = Theme.of(context).colorScheme;
    final seconds = (s.remaining % 60).toString().padLeft(2, '0');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PageHeading(
          'Less noise. More you.',
          'Enter your flow.',
          'A little space to do something meaningful.',
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 550),
            child: EnergyCard(
              padding: 26,
              child: Column(
                children: [
                  Text(
                    'YOUR PERSONAL FOCUS ORBIT',
                    style: TextStyle(
                      color: NovaTheme.of(context).muted,
                      fontSize: 10,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: 270,
                    height: 270,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 260,
                          height: 260,
                          child: CircularProgressIndicator(
                            value: s.remaining / (s.duration * 60),
                            strokeWidth: 5,
                            color: s.running ? colors.tertiary : colors.primary,
                            backgroundColor: NovaTheme.of(context).border,
                            strokeCap: StrokeCap.round,
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$minutes:$seconds',
                              style: const TextStyle(
                                fontSize: 55,
                                fontWeight: FontWeight.w300,
                                letterSpacing: -2,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              s.running
                                  ? 'IN YOUR ELEMENT'
                                  : s.paused || s.remaining < s.duration * 60
                                  ? 'TAKE A BREATH'
                                  : 'READY WHEN YOU ARE',
                              style: TextStyle(
                                color: NovaTheme.of(context).muted,
                                fontSize: 10,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final d in [15, 25, 45, 60])
                        ChoiceChip(
                          label: Text('$d min'),
                          selected: s.duration == d,
                          onSelected: s.running
                              ? null
                              : (_) => s.selectDuration(d),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: 340,
                    height: 52,
                    child: Row(
                      children: [
                        Expanded(
                          child: PrimaryButton(
                            s.running
                                ? 'Pause session'
                                : s.paused || elapsed > 0
                                ? 'Resume focus'
                                : 'Start focus',
                            icon: s.running
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            onPressed: s.running ? s.pauseFocus : s.startFocus,
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 48,
                          child: IconButton.filledTonal(
                            tooltip: 'Reset focus timer',
                            onPressed: s.resetFocus,
                            icon: const Icon(Icons.restart_alt_rounded),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    key: const ValueKey('focus-finish-slot'),
                    height: 48,
                    child: Visibility(
                      visible: s.paused || elapsed > 0,
                      maintainSize: true,
                      maintainState: true,
                      maintainAnimation: true,
                      child: Tooltip(
                        message: elapsed < 60
                            ? 'Available after one focused minute.'
                            : 'Save your focused minutes.',
                        child: TextButton(
                          onPressed: elapsed < 60
                              ? null
                              : () {
                                  s.tick();
                                  if (s.duration * 60 - s.remaining >= 60) {
                                    s.finishFocus();
                                  }
                                },
                          child: const Text('Finish & save session'),
                        ),
                      ),
                    ),
                  ),
                  NovaCharacter(
                    key: const ValueKey('focus-companion'),
                    size: 180,
                    mood: s.mood,
                    eventId: s.character.configuration.eventId,
                    expression: s.character.configuration.expression,
                    energy: s.companionEnergy,
                    animate: s.animations,
                    outfit: s.outfit,
                    onTap: s.greet,
                  ),
                  SizedBox(
                    key: const ValueKey('focus-caption-slot'),
                    height:
                        MediaQuery.textScalerOf(context).scale(12) * 1.5 * 3,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Text(
                        s.running
                            ? 'Nova is working alongside you.'
                            : s.paused
                            ? 'Take a breath. Nova is here when you’re ready.'
                            : 'Your focus has a friend.',
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: NovaTheme.of(context).muted,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        Center(
          child: Text(
            'Every focused minute earns 2 XP. You’ve got this.',
            style: TextStyle(color: NovaTheme.of(context).muted, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
