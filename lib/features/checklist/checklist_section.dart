import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/checklist_item.dart';
import '../../core/models/enums.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import 'checklist_controller.dart';

/// "What's at home?" checklist, grouped by category, with a status pill per
/// row. Shared by the Readiness checker on Home (this was previously its own
/// screen).
class ChecklistSection extends ConsumerWidget {
  const ChecklistSection({super.key, required this.items});

  final List<ChecklistItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final byCategory = <ChecklistCategory, List<ChecklistItem>>{};
    for (final item in items) {
      byCategory.putIfAbsent(item.category, () => []).add(item);
    }

    if (items.isEmpty) {
      return const Text('No checklist items yet.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final category in ChecklistCategory.values)
          if (byCategory.containsKey(category))
            _CategoryGroup(category: category, items: byCategory[category]!),
      ],
    );
  }
}

class _CategoryGroup extends ConsumerWidget {
  const _CategoryGroup({required this.category, required this.items});

  final ChecklistCategory category;
  final List<ChecklistItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(category.label, style: AppTheme.display.copyWith(fontSize: 13)),
          ),
          for (final item in items)
            CheckRow(
              title: item.title,
              subtitle: item.description,
              checked: item.completed,
              onTap: () => ref.read(checklistControllerProvider.notifier).toggleItem(item.id),
              trailing: _statusPill(item),
            ),
        ],
      ),
    );
  }

  Widget _statusPill(ChecklistItem item) {
    if (item.completed) return const StatusPill.ready();
    final urgent = item.category == ChecklistCategory.medical || item.category == ChecklistCategory.disasterSpecific;
    return urgent ? const StatusPill.priority() : const StatusPill.confirm();
  }
}
