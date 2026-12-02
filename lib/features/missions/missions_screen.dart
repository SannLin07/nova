import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/nova_store.dart';
import '../../shared/components.dart';

void editMission(BuildContext context, {Mission? mission}) {
  final store = context.read<NovaStore>();
  store.considerAction();
  showDialog<void>(
    context: context,
    builder: (_) => _MissionDialog(store: store, mission: mission),
  );
}

class _MissionDialog extends StatefulWidget {
  const _MissionDialog({required this.store, this.mission});
  final NovaStore store;
  final Mission? mission;
  @override
  State<_MissionDialog> createState() => _MissionDialogState();
}

class _MissionDialogState extends State<_MissionDialog> {
  late final title = TextEditingController(text: widget.mission?.title);
  late final category = TextEditingController(
    text: widget.mission?.category ?? 'Personal',
  );
  final form = GlobalKey<FormState>();
  @override
  void dispose() {
    title.dispose();
    category.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return AlertDialog(
      title: Text(
        widget.mission == null ? 'A new little adventure' : 'Edit your mission',
      ),
      content: SizedBox(
        width: 360,
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: title,
                autofocus: true,
                maxLength: 80,
                decoration: const InputDecoration(labelText: 'Mission title'),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Give your mission a name.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: category,
                maxLength: 50,
                decoration: const InputDecoration(
                  labelText: 'Category or intention',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!form.currentState!.validate()) {
              return;
            }
            store.putMission(
              title.text,
              category.text.trim().isEmpty ? 'Personal' : category.text.trim(),
              id: widget.mission?.id,
            );
            Navigator.pop(context);
          },
          child: const Text('Save mission'),
        ),
      ],
    );
  }
}

class MissionCard extends StatelessWidget {
  const MissionCard(this.mission, {super.key, this.compact = false});
  final Mission mission;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final store = context.read<NovaStore>();
    final color = mission.category.startsWith('Well')
        ? AppColors.pink
        : mission.category.startsWith('Mind')
        ? cyan
        : purple;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: EnergyCard(
        padding: compact ? 15 : 20,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                mission.category.startsWith('Well')
                    ? Icons.self_improvement_rounded
                    : mission.category.startsWith('Mind')
                    ? Icons.auto_stories_rounded
                    : Icons.auto_awesome_outlined,
                color: color,
                size: 21,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mission.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: mission.done
                          ? NovaTheme.of(context).muted
                          : NovaTheme.of(context).text,
                      decoration: mission.done
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    mission.category,
                    style: TextStyle(
                      color: NovaTheme.of(context).muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '+${mission.reward}',
              style: const TextStyle(
                color: AppColors.gold,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Checkbox(
              value: mission.done,
              onChanged: mission.done
                  ? null
                  : (_) {
                      if (store.haptics) {
                        HapticFeedback.lightImpact();
                      }
                      store.completeMission(mission.id);
                      if (store.sound) {
                        SystemSound.play(SystemSoundType.click);
                      }
                    },
              semanticLabel: 'Complete ${mission.title}',
              activeColor: cyan,
              checkColor: panel,
              shape: const CircleBorder(),
            ),
            if (!compact)
              PopupMenuButton<String>(
                tooltip: 'Manage ${mission.title}',
                onSelected: (v) {
                  if (v == 'edit') {
                    editMission(context, mission: mission);
                  } else {
                    store.deleteMission(mission.id);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  const PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class MissionsScreen extends StatelessWidget {
  const MissionsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<NovaStore>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PageHeading(
          'Make today matter',
          'Today’s Missions',
          'Small steps. Infinite possibilities.',
        ),
        EnergyCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${s.completed} of ${s.missions.length} missions complete',
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 14),
                    LinearProgressIndicator(
                      value: s.missions.isEmpty
                          ? 0
                          : s.completed / s.missions.length,
                      color: cyan,
                      backgroundColor: NovaTheme.of(context).border,
                      borderRadius: BorderRadius.circular(8),
                      minHeight: 7,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              NovaCharacter(
                size: 82,
                mood: s.mood,
                eventId: s.character.configuration.eventId,
                expression: s.character.configuration.expression,
                energy: s.companionEnergy,
                animate: s.animations,
                outfit: s.outfit,
                onTap: s.greet,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SectionHeading(
          'Your daily orbit',
          trailing: TextButton.icon(
            onPressed: () => editMission(context),
            icon: const Icon(Icons.add, size: 17),
            label: const Text('New mission'),
          ),
        ),
        if (s.missions.isEmpty)
          EnergyCard(
            child: Column(
              children: [
                const Text('A little space for a new beginning.'),
                const SizedBox(height: 16),
                PrimaryButton(
                  'Create your first mission',
                  onPressed: () => editMission(context),
                ),
              ],
            ),
          )
        else
          ...s.missions.map(MissionCard.new),
        const SizedBox(height: 18),
        Center(
          child: Text(
            s.completed == s.missions.length && s.missions.isNotEmpty
                ? '✦ Your universe is a little brighter today.'
                : 'Progress, at your own pace. Always.',
            style: TextStyle(color: NovaTheme.of(context).muted, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
