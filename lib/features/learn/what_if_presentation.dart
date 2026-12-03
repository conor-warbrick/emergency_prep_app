import 'package:flutter/material.dart';

import 'learn_models.dart';

/// Icon shown on a "What If" scenario card, mapped from the article id.
IconData whatIfIcon(String id) {
  switch (id) {
    case 'power_cut':
      return Icons.bolt_outlined;
    case 'flooding':
      return Icons.water_outlined;
    case 'grab_bag':
      return Icons.backpack_outlined;
    case 'priority_services':
      return Icons.accessible_outlined;
    case 'nuclear_radiation':
      return Icons.warning_amber_outlined;
    case 'chemical_release':
      return Icons.science_outlined;
    case 'fire_wildfire':
      return Icons.local_fire_department_outlined;
    case 'storms_severe_weather':
      return Icons.thunderstorm_outlined;
    case 'extreme_heat_cold':
      return Icons.thermostat_outlined;
    case 'infectious_disease':
      return Icons.coronavirus_outlined;
    case 'terrorist_attack':
      return Icons.gpp_maybe_outlined;
    case 'gas_carbon_monoxide':
      return Icons.propane_tank_outlined;
    case 'medical_emergencies':
      return Icons.medical_services_outlined;
    case 'shelter_or_evacuate':
      return Icons.directions_run_outlined;
    case 'emergency_contacts':
      return Icons.contact_phone_outlined;
    default:
      return Icons.help_outline;
  }
}

/// Short, scannable card title, trimmed from the article's full question.
String whatIfTitle(LearnArticle a) {
  var t = a.title;
  for (final prefix in ['What is a ', 'What is an ', 'What is the ', 'What is ']) {
    if (t.startsWith(prefix)) {
      t = t.substring(prefix.length);
      break;
    }
  }
  return t.replaceAll('?', '').trim();
}
