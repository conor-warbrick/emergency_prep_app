import 'enums.dart';

class ChecklistItem {
  final String id;
  final String title;
  final String description;
  final ChecklistCategory category;
  final String source;
  final bool completed;

  /// Whether this item represents a perishable supply (e.g. bottled water,
  /// medication) that should be tracked for expiry.
  final bool perishable;

  /// Expiry date for a perishable item, set by the user on the Perishables
  /// screen. Null if not tracked or not yet set.
  final DateTime? expiryDate;

  /// Which "what if" scenarios this item applies to (power cut, flooding...).
  /// Empty means "applies to all scenarios".
  final List<Scenario> scenarios;

  const ChecklistItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.source,
    this.completed = false,
    this.perishable = false,
    this.expiryDate,
    this.scenarios = const [],
  });

  /// True if this item is perishable and its expiry date has passed.
  bool get isExpired =>
      perishable && expiryDate != null && expiryDate!.isBefore(DateTime.now());

  /// True if this item is perishable and expires within [days] days.
  bool expiresWithin(int days) {
    if (!perishable || expiryDate == null) return false;
    final threshold = DateTime.now().add(Duration(days: days));
    return expiryDate!.isBefore(threshold);
  }

  ChecklistItem copyWith({
    bool? completed,
    DateTime? expiryDate,
    bool clearExpiryDate = false,
  }) =>
      ChecklistItem(
        id: id,
        title: title,
        description: description,
        category: category,
        source: source,
        completed: completed ?? this.completed,
        perishable: perishable,
        expiryDate: clearExpiryDate ? null : (expiryDate ?? this.expiryDate),
        scenarios: scenarios,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category.name,
        'source': source,
        'completed': completed,
        'perishable': perishable,
        'expiryDate': expiryDate?.toIso8601String(),
        'scenarios': scenarios.map((e) => e.name).toList(),
      };

  factory ChecklistItem.fromJson(Map<dynamic, dynamic> json) => ChecklistItem(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        category: ChecklistCategory.values.byName(json['category'] as String),
        source: json['source'] as String,
        completed: json['completed'] as bool? ?? false,
        perishable: json['perishable'] as bool? ?? false,
        expiryDate: json['expiryDate'] == null
            ? null
            : DateTime.tryParse(json['expiryDate'] as String),
        scenarios: ((json['scenarios'] as List?) ?? [])
            .map((e) => Scenario.values.byName(e as String))
            .toList(),
      );
}
