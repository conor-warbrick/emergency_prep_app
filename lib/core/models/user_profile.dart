import 'enums.dart';

/// Answers captured during onboarding. Drives the rules engine.
class UserProfile {
  final int householdSize;
  final bool hasChildren;
  final bool hasInfants;
  final bool hasElderly;
  final List<MedicalNeed> medicalNeeds;
  final List<PetType> pets;
  final PropertyType propertyType;
  final bool hasVehicle;
  final List<DisasterConcern> disasterConcerns;
  final String countryCode;

  /// Free-text town / postcode area, shown back to the user throughout the
  /// "What Now" flow (e.g. "Power cut · {area}").
  final String area;

  /// MVP job/lifestyle question, used to tailor the response plan.
  final Job? job;

  /// MVP "how do you get around" question, used to tailor the response plan.
  final Transport? transport;

  const UserProfile({
    this.householdSize = 1,
    this.hasChildren = false,
    this.hasInfants = false,
    this.hasElderly = false,
    this.medicalNeeds = const [],
    this.pets = const [],
    this.propertyType = PropertyType.house,
    this.hasVehicle = true,
    this.disasterConcerns = const [],
    this.countryCode = 'gb',
    this.area = '',
    this.job,
    this.transport,
  });

  UserProfile copyWith({
    int? householdSize,
    bool? hasChildren,
    bool? hasInfants,
    bool? hasElderly,
    List<MedicalNeed>? medicalNeeds,
    List<PetType>? pets,
    PropertyType? propertyType,
    bool? hasVehicle,
    List<DisasterConcern>? disasterConcerns,
    String? countryCode,
    String? area,
    Job? job,
    Transport? transport,
  }) {
    return UserProfile(
      householdSize: householdSize ?? this.householdSize,
      hasChildren: hasChildren ?? this.hasChildren,
      hasInfants: hasInfants ?? this.hasInfants,
      hasElderly: hasElderly ?? this.hasElderly,
      medicalNeeds: medicalNeeds ?? this.medicalNeeds,
      pets: pets ?? this.pets,
      propertyType: propertyType ?? this.propertyType,
      hasVehicle: hasVehicle ?? this.hasVehicle,
      disasterConcerns: disasterConcerns ?? this.disasterConcerns,
      countryCode: countryCode ?? this.countryCode,
      area: area ?? this.area,
      job: job ?? this.job,
      transport: transport ?? this.transport,
    );
  }

  Map<String, dynamic> toJson() => {
        'householdSize': householdSize,
        'hasChildren': hasChildren,
        'hasInfants': hasInfants,
        'hasElderly': hasElderly,
        'medicalNeeds': medicalNeeds.map((e) => e.name).toList(),
        'pets': pets.map((e) => e.name).toList(),
        'propertyType': propertyType.name,
        'hasVehicle': hasVehicle,
        'disasterConcerns': disasterConcerns.map((e) => e.name).toList(),
        'countryCode': countryCode,
        'area': area,
        'job': job?.name,
        'transport': transport?.name,
      };

  factory UserProfile.fromJson(Map<dynamic, dynamic> json) {
    return UserProfile(
      householdSize: json['householdSize'] as int? ?? 1,
      hasChildren: json['hasChildren'] as bool? ?? false,
      hasInfants: json['hasInfants'] as bool? ?? false,
      hasElderly: json['hasElderly'] as bool? ?? false,
      medicalNeeds: ((json['medicalNeeds'] as List?) ?? [])
          .map((e) => MedicalNeed.values.byName(e as String))
          .toList(),
      pets: ((json['pets'] as List?) ?? [])
          .map((e) => PetType.values.byName(e as String))
          .toList(),
      propertyType: PropertyType.values
          .byName(json['propertyType'] as String? ?? PropertyType.house.name),
      hasVehicle: json['hasVehicle'] as bool? ?? true,
      disasterConcerns: ((json['disasterConcerns'] as List?) ?? [])
          .map((e) => DisasterConcern.values.byName(e as String))
          .toList(),
      countryCode: json['countryCode'] as String? ?? 'gb',
      area: json['area'] as String? ?? '',
      job: json['job'] == null ? null : Job.values.byName(json['job'] as String),
      transport: json['transport'] == null
          ? null
          : Transport.values.byName(json['transport'] as String),
    );
  }

  /// Field lookup used by the rules engine so conditions can reference
  /// profile fields by name without a large switch statement.
  dynamic field(String name) {
    switch (name) {
      case 'householdSize':
        return householdSize;
      case 'hasChildren':
        return hasChildren;
      case 'hasInfants':
        return hasInfants;
      case 'hasElderly':
        return hasElderly;
      case 'medicalNeeds':
        return medicalNeeds.map((e) => e.name).toList();
      case 'pets':
        return pets.map((e) => e.name).toList();
      case 'propertyType':
        return propertyType.name;
      case 'hasVehicle':
        return hasVehicle;
      case 'disasterConcerns':
        return disasterConcerns.map((e) => e.name).toList();
      case 'job':
        return job?.name;
      case 'transport':
        return transport?.name;
      default:
        return null;
    }
  }
}
