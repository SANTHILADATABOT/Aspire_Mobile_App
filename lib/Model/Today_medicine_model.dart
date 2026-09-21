class TodayMedicine {
  final int medicineId;
  final String medicineName;
  final String dosage;

  final int daysTaken;
  final List<String> times;

  TodayMedicine({
    required this.medicineId,
    required this.medicineName,
    required this.dosage,

    required this.daysTaken,
    required this.times,
  });

  factory TodayMedicine.fromJson(Map<String, dynamic> json) {
    return TodayMedicine(
      medicineId: json['medicine_id'] ?? 0,
      medicineName: json['medicine_name'] ?? '',
      daysTaken: json['days_taken'] ?? 0,
      dosage:json['dosage'] ?? '',
      times: List<String>.from(json['times'] ?? []),
    );
  }
}