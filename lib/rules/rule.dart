/// A single condition evaluated against a [UserProfile] field, e.g.
/// {"field": "pets", "op": "notEmpty"} or {"field": "householdSize", "op": "gte", "value": 3}.
class Condition {
  final String field;
  final String op;
  final dynamic value;

  const Condition({required this.field, required this.op, this.value});

  factory Condition.fromJson(Map<String, dynamic> json) => Condition(
        field: json['field'] as String,
        op: json['op'] as String,
        value: json['value'],
      );

  bool evaluate(dynamic fieldValue) {
    switch (op) {
      case 'isTrue':
        return fieldValue == true;
      case 'isFalse':
        return fieldValue == false;
      case 'equals':
        return fieldValue == value;
      case 'notEmpty':
        return fieldValue is List && fieldValue.isNotEmpty;
      case 'empty':
        return fieldValue is List && fieldValue.isEmpty;
      case 'contains':
        return fieldValue is List && fieldValue.contains(value);
      case 'gte':
        return fieldValue is num && fieldValue >= (value as num);
      case 'lte':
        return fieldValue is num && fieldValue <= (value as num);
      default:
        return false;
    }
  }
}

/// A rule combines a set of conditions (ANY-of or ALL-of) that gate whether
/// a checklist item is included.
class RuleWhen {
  final List<Condition> all;
  final List<Condition> any;

  const RuleWhen({this.all = const [], this.any = const []});

  factory RuleWhen.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const RuleWhen();
    return RuleWhen(
      all: ((json['all'] as List?) ?? [])
          .map((e) => Condition.fromJson(e as Map<String, dynamic>))
          .toList(),
      any: ((json['any'] as List?) ?? [])
          .map((e) => Condition.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  bool matches(dynamic Function(String field) fieldLookup) {
    final allPass = all.every((c) => c.evaluate(fieldLookup(c.field)));
    final anyPass = any.isEmpty || any.any((c) => c.evaluate(fieldLookup(c.field)));
    return allPass && anyPass;
  }
}

/// A single configurable checklist rule loaded from JSON.
class ChecklistRule {
  final String id;
  final String title;
  final String descriptionTemplate;
  final String category;
  final String source;
  final RuleWhen? when;

  /// Whether this rule produces a perishable item that should be tracked
  /// for expiry on the Perishables screen.
  final bool perishable;

  /// Scenario tags ("powerCut", "flooding") this item applies to. Empty
  /// means it applies to every scenario.
  final List<String> scenarios;

  const ChecklistRule({
    required this.id,
    required this.title,
    required this.descriptionTemplate,
    required this.category,
    required this.source,
    this.when,
    this.perishable = false,
    this.scenarios = const [],
  });

  factory ChecklistRule.fromJson(Map<String, dynamic> json) => ChecklistRule(
        id: json['id'] as String,
        title: json['title'] as String,
        descriptionTemplate: json['description'] as String? ?? '',
        category: json['category'] as String,
        source: json['source'] as String? ?? '',
        when: json['when'] == null
            ? null
            : RuleWhen.fromJson(json['when'] as Map<String, dynamic>),
        perishable: json['perishable'] as bool? ?? false,
        scenarios: ((json['scenarios'] as List?) ?? []).map((e) => e as String).toList(),
      );
}
