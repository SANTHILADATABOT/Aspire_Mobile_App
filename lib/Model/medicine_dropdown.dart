class MedicationDropdownModel {
  final List<PharmacyData> pharmacy;
  final List<DoctorData> doctor;

  MedicationDropdownModel({
    required this.pharmacy,
    required this.doctor,
  });

  factory MedicationDropdownModel.fromJson(Map<String, dynamic> json) {
    return MedicationDropdownModel(
      pharmacy: (json["pharmacy"] as List)
          .map((e) => PharmacyData.fromJson(e))
          .toList(),
      doctor: (json["doctor"] as List)
          .map((e) => DoctorData.fromJson(e))
          .toList(),
    );
  }
}

class PharmacyData {
  final int id;
  final String name;
  final List<PharmacistData> pharmacist;

  PharmacyData({
    required this.id,
    required this.name,
    required this.pharmacist,
  });

  factory PharmacyData.fromJson(Map<String, dynamic> json) {
    return PharmacyData(
      id: json["id"],
      name: json["name"],
      pharmacist: (json["pharmacist"] as List)
          .map((e) => PharmacistData.fromJson(e))
          .toList(),
    );
  }
}

class PharmacistData {
  final int id;
  final String name;

  PharmacistData({
    required this.id,
    required this.name,
  });

  factory PharmacistData.fromJson(Map<String, dynamic> json) {
    return PharmacistData(
      id: json["id"],
      name: json["name"],
    );
  }
}

class DoctorData {
  final int id;
  final String name;

  DoctorData({
    required this.id,
    required this.name,
  });

  factory DoctorData.fromJson(Map<String, dynamic> json) {
    return DoctorData(
      id: json["id"],
      name: json["name"],
    );
  }
}