import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/checklist_item.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import '../checklist/checklist_controller.dart';

/// Perishable tracking: shows every perishable checklist item with an
/// expiry-date picker, flags items within 30 days or past expiry, and offers
/// an "Add to calendar" action for expiry dates and 6-monthly kit checks.
class PerishablesScreen extends ConsumerWidget {
  const PerishablesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = (ref.watch(checklistControllerProvider).valueOrNull ?? [])
        .where((i) => i.perishable)
        .toList();

    return Scaffold(
      appBar: PhoneHeader(onBack: () => Navigator.of(context).pop(), showHome: true),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const MonoLabel('Perishables'),
            const SizedBox(height: 4),
            Text('Keep expiry dates up to date so your checklist stays accurate.',
                style: AppTheme.body.copyWith(fontSize: 13, color: AppColors.muted)),
            const SizedBox(height: 16),
            if (items.isEmpty) const Text('No perishable items on your checklist yet.'),
            for (final item in items) _PerishableRow(item: item),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _addKitCheckToCalendar(context),
              icon: const Icon(Icons.event_repeat),
              label: const Text('Add 6-monthly kit check to calendar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addKitCheckToCalendar(BuildContext context) async {
    final date = DateTime.now().add(const Duration(days: 182));
    await _addToCalendar(
      context,
      title: 'Check your emergency kit',
      description: 'Review your ReadyTogether checklist and replace anything that has expired.',
      date: date,
    );
  }
}

class _PerishableRow extends ConsumerWidget {
  const _PerishableRow({required this.item});

  final ChecklistItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expiring = item.expiresWithin(30) && !item.isExpired;
    final expired = item.isExpired;
    final color = expired ? AppColors.alertInk : (expiring ? AppColors.accentDark : AppColors.ink);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: expired ? AppColors.alertWarm : AppColors.panel,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.title, style: AppTheme.body.copyWith(fontWeight: FontWeight.w600, color: color)),
          const SizedBox(height: 4),
          Text(
            item.expiryDate == null
                ? 'No expiry date set'
                : expired
                    ? 'Expired on ${_formatDate(item.expiryDate!)}'
                    : expiring
                        ? 'Expires soon · ${_formatDate(item.expiryDate!)}'
                        : 'Expires ${_formatDate(item.expiryDate!)}',
            style: AppTheme.body.copyWith(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              TextButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: item.expiryDate ?? DateTime.now().add(const Duration(days: 90)),
                    firstDate: DateTime.now().subtract(const Duration(days: 365)),
                    lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
                  );
                  if (picked != null) {
                    await ref.read(checklistControllerProvider.notifier).setExpiryDate(item.id, picked);
                  }
                },
                icon: const Icon(Icons.calendar_today_outlined, size: 16),
                label: Text(item.expiryDate == null ? 'Set expiry' : 'Change'),
              ),
              if (item.expiryDate != null)
                TextButton.icon(
                  onPressed: () => _addToCalendar(
                    context,
                    title: 'Replace: ${item.title}',
                    description: 'ReadyTogether reminder: this item expires today.',
                    date: item.expiryDate!,
                  ),
                  icon: const Icon(Icons.event_available_outlined, size: 16),
                  label: const Text('Add to calendar'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

Future<void> _addToCalendar(
  BuildContext context, {
  required String title,
  required String description,
  required DateTime date,
}) async {
  await NotificationService.scheduleOneOff(
    id: title.hashCode & 0x7fffffff,
    title: title,
    body: description,
    date: date,
  );
  if (kIsWeb) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Calendar export is not available on web for "$title".')),
      );
    }
    return;
  }
  final event = Event(
    title: title,
    description: description,
    startDate: date,
    endDate: date.add(const Duration(hours: 1)),
    allDay: false,
  );
  Add2Calendar.addEvent2Cal(event);
}
