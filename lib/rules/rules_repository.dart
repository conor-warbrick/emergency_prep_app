import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'rule.dart';

/// Loads the rule set for a given country code from `assets/rules/<code>.json`,
/// falling back to `gb` so the MVP always has content while supporting
/// future multi-country expansion.
class RulesRepository {
  static Future<List<ChecklistRule>> loadForCountry(String countryCode) async {
    final json = await _loadJson(countryCode) ?? await _loadJson('gb');
    final rules = (json!['rules'] as List)
        .map((e) => ChecklistRule.fromJson(e as Map<String, dynamic>))
        .toList();
    return rules;
  }

  static Future<Map<String, dynamic>?> _loadJson(String countryCode) async {
    try {
      final raw = await rootBundle.loadString('assets/rules/$countryCode.json');
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
