import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/enums.dart';
import '../../core/models/user_profile.dart';
import '../../core/storage/local_store.dart';

/// Holds in-progress onboarding answers and the current question index.
/// One question per screen, per the PRD's UX principles.
class OnboardingState {
  final int step;
  final UserProfile profile;

  const OnboardingState({this.step = 0, this.profile = const UserProfile()});

  OnboardingState copyWith({int? step, UserProfile? profile}) => OnboardingState(
        step: step ?? this.step,
        profile: profile ?? this.profile,
      );
}

class OnboardingController extends Notifier<OnboardingState> {
  /// 0 household size, 1 children, 2 infants, 3 elderly, 4 medical needs,
  /// 5 pets, 6 property type, 7 vehicle, 8 area, 9 job, 10 transport,
  /// 11 disaster concerns (final, triggers completion).
  static const totalSteps = 12;

  @override
  OnboardingState build() => const OnboardingState();

  void next() {
    if (state.step < totalSteps - 1) {
      state = state.copyWith(step: state.step + 1);
    }
  }

  void back() {
    if (state.step > 0) {
      state = state.copyWith(step: state.step - 1);
    }
  }

  void setHouseholdSize(int size) {
    state = state.copyWith(profile: state.profile.copyWith(householdSize: size));
  }

  void setHasChildren(bool value) {
    state = state.copyWith(
      profile: state.profile.copyWith(
        hasChildren: value,
        hasInfants: value ? state.profile.hasInfants : false,
      ),
    );
  }

  void setHasInfants(bool value) {
    state = state.copyWith(profile: state.profile.copyWith(hasInfants: value));
  }

  void setHasElderly(bool value) {
    state = state.copyWith(profile: state.profile.copyWith(hasElderly: value));
  }

  void toggleMedicalNeed(MedicalNeed need) {
    final current = List<MedicalNeed>.from(state.profile.medicalNeeds);
    current.contains(need) ? current.remove(need) : current.add(need);
    state = state.copyWith(profile: state.profile.copyWith(medicalNeeds: current));
  }

  void togglePet(PetType pet) {
    final current = List<PetType>.from(state.profile.pets);
    current.contains(pet) ? current.remove(pet) : current.add(pet);
    state = state.copyWith(profile: state.profile.copyWith(pets: current));
  }

  void setPropertyType(PropertyType type) {
    state = state.copyWith(profile: state.profile.copyWith(propertyType: type));
  }

  void setHasVehicle(bool value) {
    state = state.copyWith(profile: state.profile.copyWith(hasVehicle: value));
  }

  void setArea(String area) {
    state = state.copyWith(profile: state.profile.copyWith(area: area));
  }

  void setJob(Job job) {
    state = state.copyWith(profile: state.profile.copyWith(job: job));
  }

  void setTransport(Transport transport) {
    state = state.copyWith(profile: state.profile.copyWith(transport: transport));
  }

  void toggleDisasterConcern(DisasterConcern concern) {
    final current = List<DisasterConcern>.from(state.profile.disasterConcerns);
    current.contains(concern) ? current.remove(concern) : current.add(concern);
    state = state.copyWith(profile: state.profile.copyWith(disasterConcerns: current));
  }

  Future<void> complete() async {
    await LocalStore.saveProfile(state.profile);
    await LocalStore.setOnboardingComplete(true);
  }
}

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(OnboardingController.new);
