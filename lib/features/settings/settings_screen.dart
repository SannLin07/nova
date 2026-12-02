import '../../core/nova_store.dart';

import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/components.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<NovaStore>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PageHeading(
          'Make yourself at home',
          'Your preferences',
          'A universe that feels a little more like you.',
        ),
        EnergyCard(
          child: Row(
            children: [
              const Icon(Icons.cloud_outlined, color: cyan),
              const SizedBox(width: 16),
              const Expanded(child: Text('Your Nova cloud account')),
              TextButton(
                onPressed: () => context.go('/account'),
                child: const Text('Manage account'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeading('Explorer profile'),
        EnergyCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                initialValue: s.name,
                maxLength: 30,
                decoration: const InputDecoration(
                  labelText: 'Explorer name',
                  helperText: 'Saved when you finish editing',
                ),
                onFieldSubmitted: (v) => s.updateSettings(newName: v),
                onChanged: (v) => s.updateSettings(newName: v),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Expanded(child: Text('Daily focus goal')),
                  DropdownButton<int>(
                    value: s.goal,
                    items: [15, 25, 45, 60, 90, 120]
                        .map(
                          (v) =>
                              DropdownMenuItem(value: v, child: Text('$v min')),
                        )
                        .toList(),
                    onChanged: (v) => s.updateSettings(newGoal: v),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        EnergyCard(
          child: Row(
            children: [
              Expanded(child: Text('Appearance')),
              DropdownButton<String>(
                value: s.displayTheme,
                items: ['dark', 'light', 'system']
                    .map(
                      (mode) => DropdownMenuItem(
                        value: mode,
                        child: Text(
                          mode == 'dark'
                              ? 'Dark'
                              : mode == 'light'
                              ? 'Light'
                              : 'System',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (mode) => s.updateSettings(newDisplayTheme: mode),
              ),
            ],
          ),
        ),
        SizedBox(height: 24),
        const SectionHeading('Your atmosphere'),
        EnergyCard(
          padding: 10,
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Character animations'),
                subtitle: const Text('Gentle floating and celebratory moments'),
                value: s.animations,
                onChanged: (v) => s.updateSettings(motion: v),
              ),
              SwitchListTile(
                title: const Text('Interaction sounds'),
                subtitle: const Text(
                  'A soft system click on mission completion',
                ),
                value: s.sound,
                onChanged: (v) => s.updateSettings(newSound: v),
              ),
              SwitchListTile(
                title: const Text('Haptic feedback'),
                subtitle: const Text('A little encouragement you can feel'),
                value: s.haptics,
                onChanged: (v) => s.updateSettings(newHaptics: v),
              ),
              SwitchListTile(
                title: const Text('In-app encouragement'),
                subtitle: const Text(
                  'Show Nova’s gentle reminders while you explore',
                ),
                value: s.reminders,
                onChanged: (v) => s.updateSettings(newReminders: v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeading('Your space, your data'),
        EnergyCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.phonelink_lock_rounded, color: cyan),
                  SizedBox(width: 12),
                  Expanded(child: Text('A personal, local universe')),
                ],
              ),
              SizedBox(height: 14),
              Text(
                'Your progress is saved on this device. Use your Nova cloud account to create or restore a private backup. Clearing app or browser data removes local progress.',
                style: TextStyle(
                  color: NovaTheme.of(context).muted,
                  height: 1.7,
                ),
              ),
              SizedBox(height: 16),
              Text(
                'NOVA 1.0 · Made for your next small step.',
                style: TextStyle(color: purple, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
