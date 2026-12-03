enum ChecklistCategory {
  essentials,
  documents,
  medical,
  children,
  pets,
  transport,
  disasterSpecific,
}

extension ChecklistCategoryLabel on ChecklistCategory {
  String get label {
    switch (this) {
      case ChecklistCategory.essentials:
        return 'Essentials';
      case ChecklistCategory.documents:
        return 'Documents';
      case ChecklistCategory.medical:
        return 'Medical';
      case ChecklistCategory.children:
        return 'Children';
      case ChecklistCategory.pets:
        return 'Pets';
      case ChecklistCategory.transport:
        return 'Transport';
      case ChecklistCategory.disasterSpecific:
        return 'Disaster Specific';
    }
  }
}

enum PropertyType { apartment, house, rural, mobile }

extension PropertyTypeLabel on PropertyType {
  String get label {
    switch (this) {
      case PropertyType.apartment:
        return 'Apartment / Flat';
      case PropertyType.house:
        return 'House';
      case PropertyType.rural:
        return 'Rural property';
      case PropertyType.mobile:
        return 'Mobile home';
    }
  }
}

enum PetType { dog, cat, smallAnimal, bird, other }

extension PetTypeLabel on PetType {
  String get label {
    switch (this) {
      case PetType.dog:
        return 'Dog';
      case PetType.cat:
        return 'Cat';
      case PetType.smallAnimal:
        return 'Small animal (rabbit, hamster, etc.)';
      case PetType.bird:
        return 'Bird';
      case PetType.other:
        return 'Other pet';
    }
  }
}

enum MedicalNeed { prescriptionMeds, mobilityAid, oxygenOrVentilator, allergies, other }

extension MedicalNeedLabel on MedicalNeed {
  String get label {
    switch (this) {
      case MedicalNeed.prescriptionMeds:
        return 'Regular prescription medication';
      case MedicalNeed.mobilityAid:
        return 'Mobility aid or wheelchair';
      case MedicalNeed.oxygenOrVentilator:
        return 'Oxygen or ventilator equipment';
      case MedicalNeed.allergies:
        return 'Serious allergies';
      case MedicalNeed.other:
        return 'Other ongoing medical need';
    }
  }
}

enum Job { office, shiftWork, keyWorker, outdoorTravel }

extension JobLabel on Job {
  String get label {
    switch (this) {
      case Job.office:
        return 'Office / remote worker';
      case Job.shiftWork:
        return 'Shift work';
      case Job.keyWorker:
        return 'Key worker';
      case Job.outdoorTravel:
        return 'Outdoor or travel-heavy job';
    }
  }
}

enum Transport { car, publicTransport, bikeOrWalk }

extension TransportLabel on Transport {
  String get label {
    switch (this) {
      case Transport.car:
        return 'Car';
      case Transport.publicTransport:
        return 'Public transport';
      case Transport.bikeOrWalk:
        return 'Bike or walking';
    }
  }
}

/// Scenario that a checklist item or plan step applies to (matches
/// `assets/rules/*.json` `scenarios` and the "What if" switcher).
enum Scenario { powerCut, flooding }

extension ScenarioLabel on Scenario {
  String get label {
    switch (this) {
      case Scenario.powerCut:
        return 'Power cut';
      case Scenario.flooding:
        return 'Flooding';
    }
  }
}

enum DisasterConcern { flood, storm, wildfire, powerOutage, extremeHeat, extremeCold, earthquake }

extension DisasterConcernLabel on DisasterConcern {
  String get label {
    switch (this) {
      case DisasterConcern.flood:
        return 'Flooding';
      case DisasterConcern.storm:
        return 'Storms / high winds';
      case DisasterConcern.wildfire:
        return 'Wildfire';
      case DisasterConcern.powerOutage:
        return 'Power outages';
      case DisasterConcern.extremeHeat:
        return 'Extreme heat';
      case DisasterConcern.extremeCold:
        return 'Extreme cold / snow';
      case DisasterConcern.earthquake:
        return 'Earthquake';
    }
  }
}
