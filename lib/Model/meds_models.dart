class GuardianModel {
  String name;
  String phone;
  bool refillAlert;
  String alertEmail;
  bool noncomplianceAlert;
  String email;
  String country;
  String state;
  String city;
  String address;
  String postcode;
  String? guardianImage;
  int ?guardian_id;
  GuardianModel({
    required this.name,
    required this.phone,
    required this.refillAlert,
    required this.alertEmail,
    required this.noncomplianceAlert,
    required this.email,
    required this.country,
    required this.state,
    required this.city,
    required this.address,
    required this.postcode,
    this.guardianImage, this .guardian_id,
  });

  factory GuardianModel.fromJson(Map<String, dynamic> json) {
    return GuardianModel(
      name: json['name']?.toString() ?? '',
      phone: (json['phone_number'] ?? json['phone'])?.toString() ?? '',
      refillAlert: json['medication_refill_alert'] == 1 ||
          json['medication_refill_alert'] == '1' ||
          json['medication_refill_alert'] == true,
      alertEmail: json['alert_email']?.toString() ?? '',
      noncomplianceAlert: json['medication_noncompliance_alert'] == 1 ||
          json['medication_noncompliance_alert'] == '1' ||
          json['medication_noncompliance_alert'] == true,
      email: json['email']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      postcode: json['postcode']?.toString() ?? '',
      guardianImage: json['guardian_image']?.toString() ?? '', guardian_id: json['guardian_id'],
    );
  }
  Map<String, dynamic> toJson(
      String userId, {
        required bool isUpdate ,
      }) {
    final data = <String, dynamic>{
      "user_id": userId,
      "name": name,
      "phone_number": phone,
      "medication_refill_alert": refillAlert ? 1 : 0,
      "alert_email": alertEmail,
      "medication_noncompliance_alert": noncomplianceAlert ? 1 : 0,
      "email": email,
      "country": country,
      "state": state,
      "city": city,
      "address": address,
      "postcode": postcode,

    };

    if (isUpdate && guardian_id != null) {
      data["guardian_id"] = guardian_id;
      data["guardian_image"]=guardianImage;
    }

    return data;
  }
// Map<String, dynamic> toJson(String userId,) {
//   return {
//     "user_id": userId,
//     "name": name,
//     "phone_number": phone,
//     "medication_refill_alert": refillAlert ? 1 : 0,
//     "alert_email": alertEmail,
//     "medication_noncompliance_alert": noncomplianceAlert ? 1 : 0,
//     "email": email,
//     "country": country,
//     "state": state,
//     "city": city,
//     "address": address,
//     "postcode": postcode,
//     "guardian_image": guardianImage,
//     "guardian_id":guardian_id,
//   };
// }
}
class DoctorModel {
  String name;
  String phone;
  String fax;
  String email;
  String country;
  String state;
  String city;
  String address;
  String postcode;
  int? doctor_id;
  String? doctorImage;
  DoctorModel({
    required this.name,
    required this.phone,
    required this.fax,
    required this.email,
    required this.country,
    required this.state,
    required this.city,
    required this.address,
    required this.postcode,
    this.doctor_id,
    this.doctorImage,
  });

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    return DoctorModel(
        name: json['doctor_name']?.toString() ?? '',
        phone: json['phone_number']?.toString() ?? '',
        fax: json['fax']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        country: json['country']?.toString() ?? '',
        state: json['state']?.toString() ?? '',
        city: json['city']?.toString() ?? '',
        address: json['address']?.toString() ?? '',
        postcode: json['postcode']?.toString() ?? '',
        doctor_id: json['doctor_id'],
        doctorImage:  json['doctor_image']?.toString() ?? ''
    );
  }

  Map<String, dynamic> toJson(
      String userId, {
        required bool isUpdate ,
      }) {
    final data = <String, dynamic>{
      "user_id": userId,
      "doctor_name": name,
      "phone_number": phone,
      "fax": fax,
      "email": email,
      "country": country,
      "state": state,
      "city": city,
      "address": address,
      "postcode": postcode,
    };

    if (isUpdate && doctor_id != null) {
      data["doctor_id"] = doctor_id;
      data["doctor_image"]=doctorImage;
    }

    return data;
  }
}

class PharmacyModel {
  String pharmacyName;
  String phone;
  String fax;
  bool refillAlert;
  String alertEmail;
  bool noncomplianceAlert;
  String email;
  String country;
  String state;
  String city;
  String address;
  String postcode;
  String pharmacy_image;
  String pharmacy_id;

  PharmacyModel({
    required this.pharmacyName,
    required this.phone,
    required this.fax,
    required this.refillAlert,
    required this.alertEmail,
    required this.noncomplianceAlert,
    required this.email,
    required this.country,
    required this.state,
    required this.city,
    required this.address,
    required this.postcode,
    required this.pharmacy_image,
    required this.pharmacy_id,
  });

  factory PharmacyModel.fromJson(Map<String, dynamic> json) {
    return PharmacyModel(
      //userId: json['user_id']?.toString() ?? '',
      pharmacyName: json['pharmacy_name']?.toString() ?? '',
      phone: json['phone_number']?.toString() ?? '',
      fax: json['fax']?.toString() ?? '',
      refillAlert: json['medication_refill_alert'] == 1 ||
          json['medication_refill_alert'] == '1' ||
          json['medication_refill_alert'] == true,
      alertEmail: json['alert_email']?.toString() ?? '',
      noncomplianceAlert: json['medication_noncompliance_alert'] == 1 ||
          json['medication_noncompliance_alert'] == '1' ||
          json['medication_noncompliance_alert'] == true,
      email: json['email']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      postcode: json['postcode']?.toString() ?? '',
      pharmacy_image: json['pharmacy_image']?.toString() ?? '',
      pharmacy_id: json['pharmacy_id'].toString(),
    );
  }

  Map<String, dynamic> toJson(String userId ) {
    return {
      "user_id": userId,
      "pharmacy_name": pharmacyName,
      "phone_number": phone,
      "fax": fax,
      "email": email,
      "medication_refill_alert": refillAlert ? 1 : 0,
      "alert_email": alertEmail,
      "medication_noncompliance_alert": noncomplianceAlert ? 1 : 0,
      "country": country,
      "state": state,
      "city": city,
      "address": address,
      "postcode": postcode,
      "pharmacy_image": pharmacy_image,
      "pharmacy_id": pharmacy_id,
    };
  }
}
class PharmacistModel {
  final String pharmacistId;
  final String pharmacyId;
  final String pharmacistName;
  final String pharmacistIdNo;

  PharmacistModel({
    required this.pharmacistId,
    required this.pharmacyId,
    required this.pharmacistName,
    required this.pharmacistIdNo,
  });

  factory PharmacistModel.fromJson(Map<String, dynamic> json) {
    return PharmacistModel(
      pharmacistId: json["pharmacist_id"].toString(),
      pharmacyId: json["pharmacy_id"].toString(),
      pharmacistName: json["pharmacist_name"] ?? "",
      pharmacistIdNo: json["pharmacist_id_no"] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "pharmacy_id": pharmacyId,
      "pharmacist_name": pharmacistName,
      "pharmacist_id_no": pharmacistIdNo,
    };
  }
}