import '../../core/models/checklist_item.dart';
import '../../core/models/enums.dart';
import '../../core/models/user_profile.dart';

/// A single numbered action on the "What Now" response plan.
class PlanStep {
  final String id;
  final String title;
  final String detail;
  final String reason;

  const PlanStep({required this.id, required this.title, required this.detail, required this.reason});
}

/// Builds the tailored response plan, ported from `readytogether/src/demo.ts`
/// `makePlan`, extended with job/transport and perishables per the MVP spec.
class PlanBuilder {
  static List<PlanStep> build({
    required UserProfile profile,
    required List<ChecklistItem> checklist,
    required Scenario scenario,
  }) {
    final confirmedIds = checklist.where((i) => i.completed).map((i) => i.id).toSet();
    final steps = <PlanStep>[];

    // 1. Household / medical need step, mirroring demo.ts's "firstNeed".
    final medicalItem = checklist.firstWhere(
      (i) => i.category == ChecklistCategory.medical,
      orElse: () => const ChecklistItem(
        id: '',
        title: '',
        description: '',
        category: ChecklistCategory.medical,
        source: '',
      ),
    );
    if (medicalItem.id.isNotEmpty) {
      steps.add(PlanStep(
        id: 'step_medical',
        title: confirmedIds.contains(medicalItem.id)
            ? 'Use your confirmed medical plan'
            : 'Check your medical supplies',
        detail: confirmedIds.contains(medicalItem.id)
            ? medicalItem.description
            : 'Confirm you have: ${medicalItem.description}',
        reason: 'Household need · Medical',
      ));
    } else {
      final household = profile.hasChildren
          ? 'Check in with family or carers'
          : 'Check in with someone you trust';
      steps.add(PlanStep(
        id: 'step_contacts',
        title: household,
        detail: 'Agree how you\'ll stay in touch if the ${scenario.label.toLowerCase()} continues.',
        reason: 'Household · ${profile.householdSize} ${profile.householdSize == 1 ? "person" : "people"}',
      ));
    }

    // 2. Light & phone step.
    final hasTorch = confirmedIds.contains('ess_torch');
    final hasPowerBank = confirmedIds.contains('ess_power_bank');
    steps.add(PlanStep(
      id: 'step_light_phone',
      title: 'Keep a light and phone handy',
      detail:
          '${hasTorch ? "Keep your torch handy." : "Check whether you have a working torch."} '
          '${hasPowerBank ? "Keep your charged power bank nearby." : "Conserve your phone battery."}',
      reason: (hasTorch || hasPowerBank)
          ? 'Supplies · from your checklist'
          : 'Supplies · not yet confirmed',
    ));

    // 3. Local updates, tailored to area.
    final area = profile.area.trim().isEmpty ? 'your area' : profile.area.trim();
    steps.add(PlanStep(
      id: 'step_local_updates',
      title: 'Check local updates',
      detail: 'Check your network operator\'s updates for $area while you have signal.',
      reason: 'Area · $area',
    ));

    // 4. Job/lifestyle tailored step (MVP addition).
    if (profile.job != null) {
      steps.add(_jobStep(profile.job!, scenario));
    }

    // 5. Transport tailored step (MVP addition).
    if (profile.transport != null) {
      steps.add(_transportStep(profile.transport!, scenario));
    }

    // 6. Perishables step, if anything is perishable and relevant to scenario.
    final perishables = checklist.where((i) => i.perishable &&
        (i.scenarios.isEmpty || i.scenarios.contains(scenario))).toList();
    if (perishables.isNotEmpty) {
      final expired = perishables.where((i) => i.isExpired).toList();
      final expiring = perishables.where((i) => !i.isExpired && i.expiresWithin(30)).toList();
      steps.add(PlanStep(
        id: 'step_perishables',
        title: 'Check your perishable supplies',
        detail: expired.isNotEmpty
            ? '${expired.length} item(s) have expired and need replacing.'
            : expiring.isNotEmpty
                ? '${expiring.length} item(s) expire within 30 days.'
                : 'Your perishable supplies are up to date.',
        reason: 'Perishables · ${perishables.length} tracked',
      ));
    }

    return steps;
  }

  static PlanStep _jobStep(Job job, Scenario scenario) {
    switch (job) {
      case Job.office:
        return const PlanStep(
          id: 'step_job',
          title: 'Let your employer know',
          detail: 'If you work remotely or in an office, flag the disruption so expectations are managed.',
          reason: 'Work · Office / remote',
        );
      case Job.shiftWork:
        return const PlanStep(
          id: 'step_job',
          title: 'Check your shift start time',
          detail: 'Confirm whether your workplace is affected before you travel for your next shift.',
          reason: 'Work · Shift work',
        );
      case Job.keyWorker:
        return const PlanStep(
          id: 'step_job',
          title: 'Prepare to be called in',
          detail: 'As a key worker you may be needed regardless - keep your kit and ID ready to go.',
          reason: 'Work · Key worker',
        );
      case Job.outdoorTravel:
        return PlanStep(
          id: 'step_job',
          title: 'Check conditions before you travel',
          detail: 'Outdoor or travel-heavy work means checking road and weather conditions for the ${scenario.label.toLowerCase()}.',
          reason: 'Work · Outdoor / travel',
        );
    }
  }

  static PlanStep _transportStep(Transport transport, Scenario scenario) {
    switch (transport) {
      case Transport.car:
        return const PlanStep(
          id: 'step_transport',
          title: 'Keep your vehicle ready',
          detail: 'Fuel stations may be affected - keep at least half a tank and avoid flooded routes.',
          reason: 'Getting around · Car',
        );
      case Transport.publicTransport:
        return const PlanStep(
          id: 'step_transport',
          title: 'Check service updates',
          detail: 'Power cuts and flooding can disrupt public transport - check live service status before you travel.',
          reason: 'Getting around · Public transport',
        );
      case Transport.bikeOrWalk:
        return const PlanStep(
          id: 'step_transport',
          title: 'Plan a safe route',
          detail: 'Avoid unlit or flooded paths on foot or by bike, and tell someone your route.',
          reason: 'Getting around · Bike or walking',
        );
    }
  }
}
