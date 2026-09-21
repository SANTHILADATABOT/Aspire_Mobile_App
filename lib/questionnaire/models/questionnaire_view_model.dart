class QuestionnaireViewModel {
  final int questionnaireId;
  final int userId;
  final List<String> barriers;
  final String motivationCode;
  final String personalGoalText;
  final String stressCode;
  final String toneCode;
  final String routineCode;
  final String supportCode;
  final Map<String, int> personalityAnswers;
  final List<MedicationModel> medications;
  final Map<String, String>? personalityLevel;

  QuestionnaireViewModel({
    required this.questionnaireId,
    required this.userId,
    required this.barriers,
    required this.motivationCode,
    required this.personalGoalText,
    required this.stressCode,
    required this.toneCode,
    required this.routineCode,
    required this.supportCode,
    required this.personalityAnswers,
    required this.medications,
    this.personalityLevel,
  });

  factory QuestionnaireViewModel.fromJson(Map<String, dynamic> json) {
    var rawData = json['data'] ?? {};
    var barriersRaw = rawData['barriers'] as List? ?? [];
    List<String> barriersList = barriersRaw.map((v) => v.toString()).toList();

    var personalityAnswersRaw = rawData['personality_answers'] as Map? ?? {};
    Map<String, int> personalityAnswersMap = {};
    personalityAnswersRaw.forEach((key, value) {
      personalityAnswersMap[key.toString().toLowerCase()] =
          int.tryParse(value.toString()) ?? 0;
    });

    var personalityLevelRaw = rawData['personality_level'] as Map? ?? {};
    Map<String, String> personalityLevelMap = {};
    personalityLevelRaw.forEach((key, value) {
      personalityLevelMap[key.toString().toLowerCase()] = value.toString();
    });

    var medsRaw = rawData['medications'] as List? ?? [];
    List<MedicationModel> medsList =
        medsRaw.map((v) => MedicationModel.fromJson(v)).toList();

    return QuestionnaireViewModel(
      questionnaireId:
          int.tryParse(rawData['questionnaire_id']?.toString() ?? '') ?? 0,
      userId: int.tryParse(rawData['user_id']?.toString() ?? '') ?? 0,
      barriers: barriersList,
      motivationCode: rawData['motivation_code']?.toString() ?? '',
      personalGoalText: rawData['personal_goal_text']?.toString() ?? '',
      stressCode: rawData['stress_code']?.toString() ?? '',
      toneCode: rawData['tone_code']?.toString() ?? '',
      routineCode: rawData['routine_code']?.toString() ?? '',
      supportCode: rawData['support_code']?.toString() ?? '',
      personalityAnswers: personalityAnswersMap,
      medications: medsList,
      personalityLevel: personalityLevelMap,
    );
  }
}

class MedicationModel1 {
  final int? id;
  final String medicineName;
  final String purpose;
  final String dosage;
  final String dosageForm;
  final String frequency;
  final String times;
  final String instructions;
  final String startDate;
  final String prescribingClinician;

  MedicationModel1({
    this.id,
    required this.medicineName,
    required this.purpose,
    required this.dosage,
    required this.dosageForm,
    required this.frequency,
    required this.times,
    required this.instructions,
    required this.startDate,
    required this.prescribingClinician,
  });

  factory MedicationModel1.fromJson(Map<String, dynamic> json) {
    return MedicationModel1(
      id: json['id'] != null ? int.tryParse(json['id'].toString()) : null,
      medicineName: json['medicine_name'] ?? '',
      purpose: json['purpose'] ?? '',
      dosage: json['dosage'] ?? '',
      dosageForm: json['dosage_form'] ?? '',
      frequency: json['frequency'] ?? '',
      times: json['times'] ?? '',
      instructions: json['instructions'] ?? '',
      startDate: json['start_date'] ?? '',
      prescribingClinician: json['prescribing_clinician'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonMap = {
      'medicine_name': medicineName,
      'purpose': purpose,
      'dosage': dosage,
      'dosage_form': dosageForm,
      'frequency': frequency,
      'times': times,
      'instructions': instructions,
      'start_date': startDate,
      'prescribing_clinician': prescribingClinician,
    };
    if (id != null) {
      jsonMap['id'] = id;
    }
    return jsonMap;
  }
}
// class MedicationModel {
//   final int? id;
//   final int? alaramid;
//   final String medicineName;
//   final String purpose;
//   final String dosage;
//   final String dosageForm;
//   final String frequency;
//   final String times;
//
//   // Reminder fields
//   final Set<int> days;
//   final int hour;
//   final int minute;
//   final bool isAm;
//
//   final String instructions;
//   final String startDate;
//   final String prescribingClinician;
//
//   MedicationModel({
//     this.id,
//  this.alaramid,
//     required this.medicineName,
//     required this.purpose,
//     required this.dosage,
//     required this.dosageForm,
//     required this.frequency,
//     required this.times,
//
//     // Reminder
//     this.days = const <int>{},
//     this.hour = 8,
//     this.minute = 0,
//     this.isAm = true,
//
//     required this.instructions,
//     required this.startDate,
//     required this.prescribingClinician,
//   });
//
//   factory MedicationModel.fromJson(
//       Map<String, dynamic> json,
//       ) {
//     return MedicationModel(
//       id: json['id'] != null
//           ? int.tryParse(json['id'].toString())
//           : null,
//       alaramid: json['id'] != null
//           ? int.tryParse(json['alerm_id'].toString())
//           : null,
//       medicineName:
//       json['medicine_name'] ?? '',
//
//       purpose:
//       json['purpose'] ?? '',
//
//       dosage:
//       json['dosage'] ?? '',
//
//       dosageForm:
//       json['dosage_form'] ?? '',
//
//       frequency:
//       json['frequency'] ?? '',
//
//       times:
//       json['times'] ?? '',
//
//       // ---------------------------------------------
//       // DAYS
//       // ---------------------------------------------
//       days: json['days'] != null
//           ? Set<int>.from(
//         (json['days'] as List).map(
//               (e) => int.tryParse(e.toString()) ?? 0,
//         ),
//       )
//           : <int>{},
//
//       // ---------------------------------------------
//       // TIME
//       // ---------------------------------------------
//       hour: json['hour'] != null
//           ? int.tryParse(
//         json['hour'].toString(),
//       ) ??
//           8
//           : 8,
//
//       minute: json['minute'] != null
//           ? int.tryParse(
//         json['minute'].toString(),
//       ) ??
//           0
//           : 0,
//
//       isAm: json['is_am'] == true ||
//           json['is_am'].toString().toLowerCase() ==
//               'true',
//
//       instructions:
//       json['instructions'] ?? '',
//
//       startDate:
//       json['start_date'] ?? '',
//
//       prescribingClinician:
//       json['prescribing_clinician'] ?? '',
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> jsonMap = {
//       'medicine_name': medicineName,
//       'purpose': purpose,
//       'dosage': dosage,
//       'dosage_form': dosageForm,
//       'frequency': frequency,
//       'times': times,
//
//       // ---------------------------------------------
//       // REMINDER
//       // ---------------------------------------------
//       'days': days.toList(),
//       'hour': hour,
//       'minute': minute,
//       'is_am': isAm,
//
//       'instructions': instructions,
//       'start_date': startDate,
//       'prescribing_clinician':
//       prescribingClinician,
//     };
//
//     if (id != null) {
//       jsonMap['id'] = id;
//     }
//
//     return jsonMap;
//   }
// }
class MedicationModel {
  final int? id;
  final int? alerm_id;
  final String medicineName;
  final String purpose;
  final String dosage;
  final String dosageForm;
  final String frequency;
  final String times;

  // Reminder fields
  final Set<int> days;
  final int hour;
  final int minute;
  final bool isAm;

  final String instructions;
  final String startDate;
  final String prescribingClinician;

  MedicationModel({
    this.id,
    this.alerm_id,
    required this.medicineName,
    required this.purpose,
    required this.dosage,
    required this.dosageForm,
    required this.frequency,
    required this.times,

    // Reminder
    this.days = const <int>{},
    this.hour = 8,
    this.minute = 0,
    this.isAm = true,

    required this.instructions,
    required this.startDate,
    required this.prescribingClinician,
  });

  factory MedicationModel.fromJson(Map<String, dynamic> json) {
    return MedicationModel(
      id: json['id'] != null
          ? int.tryParse(json['id'].toString())
          : null,

      // ✅ Alarm ID
      alerm_id: json['alerm_id'] != null
          ? int.tryParse(json['alerm_id'].toString())
          : null,

      medicineName: json['medicine_name'] ?? '',
      purpose: json['purpose'] ?? '',
      dosage: json['dosage'] ?? '',
      dosageForm: json['dosage_form'] ?? '',
      frequency: json['frequency'] ?? '',
      times: json['times'] ?? '',

      // DAYS
      days: json['days'] != null
          ? Set<int>.from(
        (json['days'] as List).map(
              (e) => int.tryParse(e.toString()) ?? 0,
        ),
      )
          : <int>{},

      // TIME
      hour: json['hour'] != null
          ? int.tryParse(json['hour'].toString()) ?? 8
          : 8,

      minute: json['minute'] != null
          ? int.tryParse(json['minute'].toString()) ?? 0
          : 0,

      isAm: json['is_am'] == true ||
          json['is_am'].toString().toLowerCase() == 'true',

      instructions: json['instructions'] ?? '',
      startDate: json['start_date'] ?? '',
      prescribingClinician: json['prescribing_clinician'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonMap = {
      'medicine_name': medicineName,
      'purpose': purpose,
      'dosage': dosage,
      'dosage_form': dosageForm,
      'frequency': frequency,
      'times': times,

      // REMINDER
      'days': days.toList(),
      'hour': hour,
      'minute': minute,
      'is_am': isAm,

      'instructions': instructions,
      'start_date': startDate,
      'prescribing_clinician': prescribingClinician,
    };

    // ID
    if (id != null) {
      jsonMap['id'] = id;
    }

    // ✅ Alarm ID
    if (alerm_id != null) {
      jsonMap['alerm_id'] = alerm_id;
    }

    return jsonMap;
  }
}