import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/checklist_item.dart';
import '../../core/models/enums.dart';
import '../settings/settings_screen.dart';
import 'checklist_controller.dart';

class ChecklistScreen extends ConsumerWidget {
  const ChecklistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(checklistControllerProvider);
    final progress = ref.watch(checklistProgressProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your checklist'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Could not load checklist: $e')),
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('No checklist items yet.'));
          }
          final byCategory = <ChecklistCategory, List<ChecklistItem>>{};
          for (final item in items) {
            byCategory.putIfAbsent(item.category, () => []).add(item);
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  children: [
                    LinearProgressIndicator(value: progress, minHeight: 10),
                    const SizedBox(height: 8),
                    Text('${(progress * 100).round()}% ready'),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  children: ChecklistCategory.values
                      .where((c) => byCategory.containsKey(c))
                      .map((category) => _CategorySection(
                            category: category,
                            items: byCategory[category]!,
                          ))
                      .toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CategorySection extends ConsumerWidget {
  const _CategorySection({required this.category, required this.items});

  final ChecklistCategory category;
  final List<ChecklistItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completed = items.where((i) => i.completed).length;
    return ExpansionTile(
      title: Text(category.label),
      subtitle: Text('$completed / ${items.length} complete'),
      initiallyExpanded: true,
      children: items
          .map((item) => CheckboxListTile(
                value: item.completed,
                onChanged: (_) =>
                    ref.read(checklistControllerProvider.notifier).toggleItem(item.id),
                title: Text(item.title),
                subtitle: Text('${item.description}\nSource: ${item.source}'),
                isThreeLine: true,
                controlAffinity: ListTileControlAffinity.leading,
              ))
          .toList(),
    );
  }
}
