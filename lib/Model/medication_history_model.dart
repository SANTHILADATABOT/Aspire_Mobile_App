// class MedicationHistoryModel {
//   final int id;
//   final int userId;
//   final String medicineName;
//   final String? rxNumber;
//   final String dosage;
//   final String takenDate;
//   final String takenTime;
//   final String status; // 'taken', 'missed', 'skipped'
//   final int quantity;
//
//   MedicationHistoryModel({
//     required this.id,
//     required this.userId,
//     required this.medicineName,
//     this.rxNumber,
//     required this.dosage,
//     required this.takenDate,
//     required this.takenTime,
//     required this.status,
//     required this.quantity,
//   });
//
//   factory MedicationHistoryModel.fromJson(Map<String, dynamic> json) {
//     final medicine = json["medicine"];
//     return MedicationHistoryModel(
//       id: json['id'] ?? 0,
//       userId: int.tryParse(json['user_id'].toString()) ?? 0,
//       medicineName:  medicine['meds_name'] ?? '',
//       rxNumber: json['rx_number'] ?? json['prescription_no'],
//       dosage: medicine['dosage']?.toString() ?? '',
//       takenDate:
//           json['taken_date'] ?? json['current_date'] ?? json['date'] ?? '',
//       takenTime:
//           json['taken_time'] ?? json['current_time'] ?? json['time'] ?? '',
//       status: json['status']?.toString() ?? 'taken',
//       quantity: int.tryParse(json['quantity'].toString()) ?? 1,
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'user_id': userId,
//       'medicine_name': medicineName,
//       'rx_number': rxNumber,
//       'dosage': dosage,
//       'taken_date': takenDate,
//       'taken_time': takenTime,
//       'status': status,
//       'quantity': quantity,
//     };
//   }
// }
class MedicationHistoryModel {
  final int id;
  final int userId;
  final String medicineName;
  final String? brandName;
  final String? medicineImage;
  final String? rxNumber;
  final String dosage;
  final String takenDate; // "yyyy-MM-dd" from alarm_date
  final String takenTime; // "HH:mm" from alarm_time
  final String status; // 'taken' | 'missed' | 'skipped'
  final int quantity;

  MedicationHistoryModel({
    required this.id,
    required this.userId,
    required this.medicineName,
    this.brandName,
    this.medicineImage,
    this.rxNumber,
    required this.dosage,
    required this.takenDate,
    required this.takenTime,
    required this.status,
    required this.quantity,
  });

  factory MedicationHistoryModel.fromJson(Map<String, dynamic> json) {
    final medicine = json['medicine'] ?? {};
    return MedicationHistoryModel(
      id: json['history_id'] ?? 0,
      userId: int.tryParse(json['user_id'].toString()) ?? 0,
      medicineName: medicine['meds_name'] ?? '',
      brandName: medicine['brand_name'],
      medicineImage: medicine['medicine_image'],
      rxNumber: json['rx_number'] ?? json['prescription_no'],
      dosage: medicine['dosage']?.toString() ?? '',
      takenDate: json['alarm_date'] ?? '',
      takenTime: json['alarm_time'] ?? '',
      status: _mapTakenStatus(json['taken_status']),
      quantity: int.tryParse(json['quantity']?.toString() ?? '') ?? 1,
    );
  }

  // Confirmed mapping: 0 = missed, 1 = taken.
  static String _mapTakenStatus(dynamic value) {
    final v = int.tryParse(value?.toString() ?? '') ?? 0;
    return v == 1 ? 'taken' : 'missed';
  }

  Map<String, dynamic> toJson() {
    return {
      'history_id': id,
      'user_id': userId,
      'medicine_name': medicineName,
      'brand_name': brandName,
      'medicine_image': medicineImage,
      'rx_number': rxNumber,
      'dosage': dosage,
      'alarm_date': takenDate,
      'alarm_time': takenTime,
      'status': status,
      'quantity': quantity,
    };
  }
}
