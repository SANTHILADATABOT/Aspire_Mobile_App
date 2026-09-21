// class MedicineModel {
//   int? medsId;
//   int? userId;
//   String? prescriptionNo;
//   String? medsName;
//   String? brandName;
//   int? dosage;
//   int? daysTaken;
//   int? currentInventory;
//   int? refillRepeats;
//   String? lastFill;
//   int? approvedQty;
//   String? instruction;
//   String? pharmacy;
//   String? pharmacist;
//   String? doctor;
//   int? alertBefore;
//   String?pharmacy_id;
//   String?pharmacist_id;
//   String? doctor_id;
//   MedicineModel({
//     this.medsId,
//     this.userId,
//     this.prescriptionNo,
//     this.medsName,
//     this.brandName,
//     this.dosage,
//     this.daysTaken,
//     this.currentInventory,
//     this.refillRepeats,
//     this.lastFill,
//     this.approvedQty,
//     this.instruction,
//     this.pharmacy,
//     this.pharmacist,
//     this.doctor,
//     this.alertBefore,
//     this.pharmacy_id,
//     this.pharmacist_id,
//    this.doctor_id
//   });
//
//   Map<String, dynamic> toJson() {
//     return {
//       "meds_id": medsId,
//       "user_id": userId,
//       "prescription_no": prescriptionNo,
//       "meds_name": medsName,
//       "brand_name": brandName,
//       "dosage": dosage,
//       "days_taken": daysTaken,
//       "current_inventory": currentInventory,
//       "refill_repeats": refillRepeats,
//       "last_fill": lastFill,
//       "approved_qty": approvedQty,
//       "instruction": instruction,
//       "pharmacy": pharmacy,
//       "pharmacist": pharmacist,
//       "doctor": doctor,
//       "alert_before": alertBefore,
//       "pharmacy_id":pharmacy_id,
//       "pharmacist_id":pharmacist_id,
//       "doctor_id":doctor_id
//     };
//   }
//
//   factory MedicineModel.fromJson(Map<String, dynamic> json) {
//     return MedicineModel(
//       medsId: json["meds_id"],
//       userId: json["user_id"],
//       prescriptionNo: json["prescription_no"],
//       medsName: json["meds_name"],
//       brandName: json["brand_name"],
//       dosage: json["dosage"],
//       daysTaken: json["days_taken"],
//       currentInventory: json["current_inventory"],
//       refillRepeats: json["refill_repeats"],
//       lastFill: json["last_fill"],
//       approvedQty: json["approved_qty"],
//       instruction: json["instruction"],
//       pharmacy: json["pharmacy"],
//       pharmacist: json["pharmacist"],
//       doctor: json["doctor"],
//       alertBefore: json["alert_before"],
//
//       pharmacist_id:json["pharmacist_id"],
//
//     );
//   }
// }
class MedicineModel {
  int?id;
  int? medsId;
  int? userId;
  String? prescriptionNo;
  String? medsName;
  String? brandName;
  // int? dosage;
  int? daysTaken;
  //int? currentInventory;
  int? refillRepeats;
  String? lastFill;
  // int? approvedQty;
  String? instruction;
  String? pharmacy;
  String? pharmacist;
  String? doctor;
  int? alertBefore;

  int? pharmacyId;
  int? pharmacistId;
  int? doctorId;
  double? dosage;
  double? currentInventory;
  double? approvedQty;
  String?medicineimage;
  MedicineModel({
    this.id,
    this.medsId,
    this.userId,
    this.prescriptionNo,
    this.medsName,
    this.brandName,
    this.dosage,
    this.daysTaken,
    this.currentInventory,
    this.refillRepeats,
    this.lastFill,
    this.approvedQty,
    this.instruction,
    this.pharmacy,
    this.pharmacist,
    this.doctor,
    this.alertBefore,
    this.pharmacyId,
    this.pharmacistId,
    this.doctorId,
    this.medicineimage
  });

  // Map<String, dynamic> toJson() {
  //   return {
  //     "id":id,
  //     "meds_id": medsId,
  //     "user_id": userId,
  //     "prescription_no": prescriptionNo,
  //     "meds_name": medsName,
  //     "brand_name": brandName,
  //     "dosage": dosage,
  //     "days_taken": daysTaken,
  //     "current_inventory": currentInventory,
  //     "refill_repeats": refillRepeats,
  //     "last_fill": lastFill,
  //     "approved_qty": approvedQty,
  //     "instruction": instruction,
  //     "pharmacy": pharmacy,
  //     "pharmacist": pharmacist,
  //     "doctor": doctor,
  //     "alert_before": alertBefore,
  //     "pharmacy_id": pharmacyId,
  //     "pharmacist_id": pharmacistId,
  //     "doctor_id": doctorId,
  //     "medicine_image":medicineimage,
  //   };
  // }
  Map<String, dynamic> toJson() {
    return {
      "id":id,
      "meds_id": medsId?.toString() ?? "",
      "user_id": userId.toString(),

      "prescription_no": prescriptionNo ?? "",
      "meds_name": medsName ?? "",
      "brand_name": brandName ?? "",

      "dosage": dosage?.toString() ?? "",
      "current_inventory": currentInventory?.toString() ?? "",
      "approved_qty": approvedQty?.toString() ?? "",

      "days_taken": daysTaken?.toString() ?? "",
      "refill_repeats": refillRepeats?.toString() ?? "",

      "last_fill": lastFill ?? "",

      "instruction": instruction ?? "",

      "pharmacy": pharmacy ?? "",
      "pharmacist": pharmacist ?? "",
      "doctor": doctor ?? "",

      "alert_before": alertBefore?.toString() ?? "",

      "pharmacist_id": pharmacistId?.toString() ?? "",
      "pharmacy_id": pharmacyId?.toString() ?? "",
      "doctor_id": doctorId?.toString() ?? "",
    };
  }
  factory MedicineModel.fromJson(Map<String, dynamic> json) {
    return MedicineModel(
      id: json["id"] ?? 0,
      medsId: int.tryParse(json["meds_id"].toString()),
      userId: int.tryParse(json["user_id"].toString()),
      prescriptionNo: json["prescription_no"]?.toString(),
      medsName: json["meds_name"]?.toString(),
      brandName: json["brand_name"]?.toString(),
      // dosage: int.tryParse(json["dosage"].toString()),
      daysTaken: int.tryParse(json["days_taken"].toString()),
      dosage: double.tryParse(json["dosage"].toString()),
      currentInventory:
      double.tryParse(json["current_inventory"].toString()),
      approvedQty:
      double.tryParse(json["approved_qty"].toString()),
      // currentInventory:
      // int.tryParse(json["current_inventory"].toString()),
      refillRepeats:
      int.tryParse(json["refill_repeats"].toString()),
      lastFill: json["last_fill"]?.toString(),
      //approvedQty:
      // int.tryParse(json["approved_qty"].toString()),
      instruction: json["instruction"]?.toString(),
      pharmacy: json["pharmacy"]?.toString(),
      pharmacist: json["pharmacist"]?.toString(),
      doctor: json["doctor"]?.toString(),
      alertBefore:
      int.tryParse(json["alert_before"].toString()),
      pharmacyId:  int.tryParse(json["pharmacy_id"].toString()),
      pharmacistId:  int.tryParse(json["pharmacist_id"].toString()),
      doctorId: int.tryParse(json["doctor_id"].toString()),
      medicineimage: json["medicine_image"]?.toString(),
    );
  }
}
class MedicinelistModel {
  final int id;
  final String medsName;
  final String dosage;
  final String currentInventory;
  final String? medicineImage;

  MedicinelistModel({
    required this.id,
    required this.medsName,
    required this.dosage,
    required this.currentInventory,
    this.medicineImage,
  });

  factory MedicinelistModel.fromJson(Map<String, dynamic> json) {
    return MedicinelistModel(
      id: json["id"] ?? 0,
      medsName: json["meds_name"] ?? "",
      dosage: json["dosage"] ?? "",
      currentInventory: json["current_inventory"] ?? "0",
      medicineImage: json["medicine_image"]??"",
    );
  }
}
class localMedicinelistModel {
  final int id;
  final String medsName;
  final String dosage;
  final String currentInventory;
  final String? medicineImage;

  localMedicinelistModel({
    required this.id,
    required this.medsName,
    required this.dosage,
    required this.currentInventory,
    this.medicineImage,
  });

  factory localMedicinelistModel.fromJson(Map<String, dynamic> json) {
    return localMedicinelistModel(
      id: json["meds_id"] ?? 0,
      medsName: json["meds_name"] ?? "",
      dosage: json["dosage"] ?? "",
      currentInventory: json["current_inventory"] ?? "0",
      medicineImage: json["medicine_image"]??"",
    );
  }
}

/// A single medicine entry inside an alarm group.
/// Maps to one item in the flattened `data` lists returned by
/// `/alerm_list`, e.g.:
/// {"alarm_id":58,"medicine_id":100,"medicine_name":"Dolo dolo 5g",
///  "pharmacy_name":"ragavi","dosage":"1.00","current_inventory":"2.00",
///  "approved_qty":"2.00", ...}
class AlarmMedicineItem {
  final int alarmId;
  final int medicineId;
  final String medicineName;
  final String pharmacyName;
  final String startDate;

  // Values shown on the medicine row (all sent as strings by the API).
  final String dosage;
  final String currentInventory;
  final String approvedQty;
final String medicineimage;
  final String alarmgroupid;
  final String doctorname;
  final String prescriptionno;
  AlarmMedicineItem({
    required this.alarmId,
    required this.medicineId,
    required this.medicineName,
    required this.pharmacyName,
    required this.startDate,
    required this.dosage,
    required this.currentInventory,
    required this.approvedQty,
    required this.medicineimage,
    required this.alarmgroupid,
    required this.doctorname,
    required this.prescriptionno,
  });

  factory AlarmMedicineItem.fromJson(Map<String, dynamic> json) {
    return AlarmMedicineItem(
      alarmId: int.tryParse(json["alarm_id"].toString()) ?? 0,
      medicineId: int.tryParse(json["medicine_id"].toString()) ?? 0,
      medicineName: json["medicine_name"]?.toString() ?? "",
      pharmacyName: json["pharmacy_name"]?.toString() ?? "",
      startDate: json["start_date"]?.toString() ?? "",
      dosage: json["dosage"]?.toString() ?? "",
      currentInventory: json["current_inventory"]?.toString() ?? "",
      approvedQty: json["approved_qty"]?.toString() ?? "",
      medicineimage: json["medicine_image"]?.toString() ?? "",
      alarmgroupid: json["alarm_group_id"]?.toString() ?? "",
      doctorname: json["doctor"]?.toString() ?? "",
      prescriptionno: json["prescription_no"]?.toString() ?? "",
    );
  }
}

/// One card on the Nudges screen: a single time + weekdays header,
/// plus every medicine that shares that exact (time, weekdays) pair —
/// regardless of which top-level device/group key the API put them under.
class AlarmGroup {
  final String time;
  final List<int> weekdays;
  final List<AlarmMedicineItem> medicines;

  AlarmGroup({
    required this.time,
    required this.weekdays,
    required this.medicines,
  });
}

class MedicationReminder {
  final int id;
  final String time;
  final String medicineName;
  final String dosage;
  final String inventory;
  final String pharmacy;
  final String doctor;
  final List<int> weekdays;
  final String quantity;
  MedicationReminder({
    required this.id,
    required this.time,
    required this.medicineName,
    required this.dosage,
    required this.inventory,
    required this.pharmacy,
    required this.doctor,
    required this.weekdays,
    required this.quantity,
  });

  factory MedicationReminder.fromJson(Map<String, dynamic> json) {
    final medicine = json["medicine"];

    return MedicationReminder(
      id: json["id"],
      time: json["alerm_time"] ?? "",
      medicineName: medicine["meds_name"] ?? "",
      dosage: medicine["dosage"].toString(),
      inventory: medicine["current_inventory"].toString(),
      pharmacy: medicine["pharmacy"] ?? "",
      doctor: medicine["doctor"] ?? "",
      weekdays: List<int>.from(json["weekdays"] ?? []),
      quantity:  medicine["approved_qty"] ?? "",
    );
  }
}