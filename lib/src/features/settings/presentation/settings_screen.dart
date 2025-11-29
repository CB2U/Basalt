import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../settings/data/settings_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsServiceProvider);
    final interval = settings['autoSaveInterval'] as int? ?? 30;
    final tabSize = settings['tabSize'] as int? ?? 2;
    final maxTabs = settings['maxTabs'] as int? ?? 10;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Auto-save Interval'),
            subtitle: Text('$interval seconds'),
          ),
          Slider(
            value: interval.toDouble(),
            min: 5,
            max: 300,
            divisions: 59,
            label: '$interval seconds',
            onChanged: (value) {
              ref.read(settingsServiceProvider.notifier).updateAutoSaveInterval(value.round());
            },
          ),
          const Divider(),
          ListTile(
            title: const Text('Tab Size'),
            subtitle: Text('$tabSize spaces'),
          ),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 2, label: Text('2 Spaces')),
              ButtonSegment(value: 4, label: Text('4 Spaces')),
            ],
            selected: {tabSize},
            onSelectionChanged: (Set<int> newSelection) {
              ref.read(settingsServiceProvider.notifier).updateTabSize(newSelection.first);
            },
          ),
          const Divider(),
          ListTile(
            title: const Text('Max Tabs'),
            subtitle: Text('$maxTabs open at once'),
          ),
          Slider(
            value: maxTabs.toDouble(),
            min: 3,
            max: 20,
            divisions: 17,
            label: '$maxTabs',
            onChanged: (value) {
              ref.read(settingsServiceProvider.notifier).updateMaxTabs(value.round());
            },
          ),
        ],
      ),
    );
  }
}
