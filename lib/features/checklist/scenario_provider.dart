import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/enums.dart';

/// The currently selected "what if" scenario (power cut / flooding), used
/// to filter the checklist, alert and plan screens.
final scenarioProvider = StateProvider<Scenario>((ref) => Scenario.powerCut);
