import '../core/models/checklist_item.dart';
import '../core/models/enums.dart';
import '../core/models/user_profile.dart';
import 'rule.dart';

/// Evaluates a loaded set of [ChecklistRule]s against a [UserProfile] and
/// produces the personalised [ChecklistItem] list. Pure function, no I/O,
/// so it is easy to unit test.
class RulesEngine {
  static List<ChecklistItem> evaluate(UserProfile profile, List<ChecklistRule> ruleset) {
    final items = <ChecklistItem>[];
    for (final rule in ruleset) {
      final included = rule.when == null || rule.when!.matches(profile.field);
      if (!included) continue;
      items.add(ChecklistItem(
        id: rule.id,
        title: rule.title,
        description: _renderTemplate(rule.descriptionTemplate, profile),
        category: ChecklistCategory.values.byName(rule.category),
        source: rule.source,
        perishable: rule.perishable,
        scenarios: rule.scenarios.map((s) => Scenario.values.byName(s)).toList(),
      ));
    }
    return items;
  }

  /// Substitutes `{{field}}` placeholders (and the derived `{{waterLitres}}`)
  /// so quantities scale with household size, e.g. "9 litres of water for 3 days".
  static String _renderTemplate(String template, UserProfile profile) {
    final waterLitres = profile.householdSize * 3 * 3; // 3L/person/day x 3 days
    return template
        .replaceAll('{{householdSize}}', profile.householdSize.toString())
        .replaceAll('{{waterLitres}}', waterLitres.toString());
  }
}
