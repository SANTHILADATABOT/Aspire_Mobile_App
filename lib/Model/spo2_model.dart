import 'package:intl/intl.dart';

class BloodOxygenData {
  final double spo2;
  final String day;
  final String months;
  final String Year;
  final DateTime date;

  BloodOxygenData({
    required this.spo2,
    required this.day,
    required this.date,
    required this.months,
    required this.Year,
  });

  factory BloodOxygenData.fromJson(
      Map<String, dynamic> json,
      String dateString,
      ) {
    final DateTime dateTime =
    DateFormat("yyyy-MM-dd hh:mm a").parse(
      json['datetime'].toString(),
    );

    final String timeString =
    DateFormat('HH:mm').format(dateTime);

    final dynamic rawSpo2 = json['spo2'];

    double parsedSpo2;

    if (rawSpo2 is num) {
      parsedSpo2 = rawSpo2.toDouble();
    } else if (rawSpo2 is String) {
      parsedSpo2 = double.tryParse(rawSpo2) ?? 0.0;
    } else {
      parsedSpo2 = 0.0;
    }

    // 975 -> 97.5
    // 100 -> 100
    final double normalizedSpo2 =
    parsedSpo2 > 100 ? parsedSpo2 / 10 : parsedSpo2;

    return BloodOxygenData(
      spo2: normalizedSpo2,
      date: dateTime,
      months: '',
      day: timeString,
      Year: '',
    );
  }
}

// class BloodOxygenData {
//   final int spo2; // ✅ changed to double
//   final String day;
//   final String months;
//   final String Year;
//   final DateTime date;
//
//   BloodOxygenData({
//     required this.spo2,
//     required this.day,
//     required this.date,
//     required this.months,
//     required this.Year,
//   });
//
//   factory BloodOxygenData.fromJson(
//       Map<String, dynamic> json,
//       String dateString,
//       ) {
//
//     final DateTime dateTime =
//     DateFormat("yyyy-MM-dd hh:mm a").parse(json['datetime']);
//
//     final String timeString =
//     DateFormat('HH:mm').format(dateTime);
//
//     // double parseSpo2(dynamic value, {double defaultValue = 0.0}) {
//     //
//     //   if (value == null) return defaultValue;
//     //
//     //   if (value is num) {
//     //     return value / 10;
//     //   }
//     //
//     //   if (value is String) {
//     //     return (double.tryParse(value) ?? defaultValue) / 10;
//     //   }
//     //
//     //   return defaultValue;
//     // }
//
//     // double parseSpo2(dynamic value, {double defaultValue = 0.0}) {
//     //   if (value == null) return defaultValue;
//     //
//     //   double spo2;
//     //
//     //   if (value is num) {
//     //     spo2 = value.toDouble();
//     //   } else if (value is String) {
//     //     spo2 = double.tryParse(value) ?? defaultValue;
//     //   } else {
//     //     return defaultValue;
//     //   }
//     //
//     //   // Only divide if the API returns values like 950, 975, etc.
//     //   return spo2 > 100 ? spo2 / 10 : spo2;
//     // }
//
//     return BloodOxygenData(
//       spo2: (json['spo2']), // ✅ 975 -> 97.5
//       date: dateTime,
//       months: '',
//       day: timeString,
//       Year: '',
//     );
//   }
// }




