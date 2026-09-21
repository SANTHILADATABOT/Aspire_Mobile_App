
import 'dart:convert';
import 'package:azpire_new/Model/spo2_model.dart';
import 'package:azpire_new/root/root.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';


class spo2Controller extends GetxController {



  // Future<Map<String, dynamic>> fetchDayChart({
  //   required String userId,
  //   required String date,
  //   required String type,
  // }) async {
  //   final url = Uri.parse('$root/daily_spo2_data');
  //   final payload = {
  //     "user_id": userId,
  //     "date": date,
  //     "type": type,
  //   };
  //
  //   // Safe number parser
  //   int parseToInt(dynamic value, {int defaultValue = 0}) {
  //     if (value == null) return defaultValue;
  //     if (value is num) return value.toInt();
  //     if (value is String) return int.tryParse(value) ?? defaultValue;
  //     return defaultValue;
  //   }
  //
  //   print("📤 Sending request to: $url");
  //   print("📦 Payload: ${jsonEncode(payload)}");
  //
  //   try {
  //     final response = await http.post(
  //       url,
  //       headers: {"Content-Type": "application/json"},
  //       body: jsonEncode(payload),
  //     );
  //
  //     print("📥 Response Status Code: ${response.statusCode}");
  //
  //     if (response.statusCode == 200) {
  //       final jsonResponse = json.decode(response.body);
  //       print("spo2 Response Body: $jsonResponse");
  //
  //       if (jsonResponse['status'] == "SUCCESS") {
  //         print("API SUCCESS: $jsonResponse");
  //         final String? has_data = jsonResponse['has_data']?.toString();
  //         final String? no_data_message = jsonResponse['no_data_message']?.toString();
  //         final dateString = jsonResponse['date'];
  //         // final entries = (jsonResponse['hourly_spo2_data'] as List)
  //         //     .map((e) => BloodOxygenData.fromJson(e, dateString))
  //         //     .toList();
  //         // final entries1 = (jsonResponse['hourly_spo2_data'] as List)
  //         //     .map((e) => BloodOxygenData.fromJson(e, dateString))
  //         //     .toList();
  //         final entries = (jsonResponse['hourly_spo2_data'] as List)
  //             .map((e) => BloodOxygenData.fromJson(
  //           e,
  //           dateString.toString(),
  //         ))
  //             .toList();
  //
  //         final entries1 = List<BloodOxygenData>.from(entries)
  //           ..sort((a, b) => b.date.compareTo(a.date));
  //         entries1.sort(
  //               (a, b) => b.date.compareTo(a.date),
  //         );
  //         // return {
  //         //   'mainDate': jsonResponse['date'],
  //         //   'targetNormal': parseToInt(jsonResponse['target_spo2_normal'], defaultValue: 91),
  //         //   'targetHigh': parseToInt(jsonResponse['target_spo2_high'], defaultValue: 95),
  //         //   'recentSpo2': parseToInt(jsonResponse['recent_spo2']),
  //         //   'recentDatetime': jsonResponse['recent_datetime'],
  //         //   'chartData': entries,
  //         //   "reversetable":entries1,
  //         //   "has_data":has_data,
  //         //   "no_data_message":no_data_message,
  //         // };
  //         return {
  //           'mainDate': jsonResponse['date'],
  //           'targetNormal': parseToInt(
  //             jsonResponse['target_spo2_normal'],
  //             defaultValue: 91,
  //           ),
  //           'targetHigh': parseToInt(
  //             jsonResponse['target_spo2_high'],
  //             defaultValue: 95,
  //           ),
  //           'recentSpo2': jsonResponse['recent_spo2'],
  //           'recentDatetime': jsonResponse['recent_datetime'],
  //           'chartData': entries,
  //           'reversetable': entries1,
  //           'has_data': jsonResponse['has_data']?.toString() ?? 'false',
  //           'no_data_message':
  //           jsonResponse['no_data_message']?.toString() ?? '',
  //         };
  //       } else {
  //         throw Exception("API returned failure status: ${jsonResponse['status']}");
  //       }
  //     } else {
  //       throw Exception("Failed with status code: ${response.statusCode}");
  //     }
  //   } catch (e) {
  //     print("Exception in fetchDayChart: $e");
  //     rethrow;
  //   }
  // }

  Future<Map<String, dynamic>> fetchDayChart({
    required String userId,
    required String date,
    required String type,
  }) async
  {
    final url = Uri.parse('$root/daily_spo2_data');

    final payload = {
      "user_id": userId,
      "date": date,
      "type": type,
    };

    // Safe number parser
    int parseToInt(
        dynamic value, {
          int defaultValue = 0,
        }) {
      if (value == null) return defaultValue;

      if (value is num) {
        return value.toInt();
      }

      if (value is String) {
        return int.tryParse(value) ?? defaultValue;
      }

      return defaultValue;
    }

    print("📤 Sending request to: $url");
    print("📦 Payload: ${jsonEncode(payload)}");

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode(payload),
      );

      print("📥 Response Status Code: ${response.statusCode}");

      if (response.statusCode != 200) {
        throw Exception(
          "Failed with status code: ${response.statusCode}",
        );
      }

      final jsonResponse = json.decode(response.body);

      print("spo2 Response Body: $jsonResponse");

      if (jsonResponse['status'] != "SUCCESS") {
        throw Exception(
          "API returned failure status: ${jsonResponse['status']}",
        );
      }

      print("API SUCCESS: $jsonResponse");

      // ==========================================================
      // BASIC RESPONSE VALUES
      // ==========================================================

      final String hasData =
          jsonResponse['has_data']?.toString() ?? 'false';

      final String noDataMessage =
          jsonResponse['no_data_message']?.toString() ?? '';

      final String dateString =
          jsonResponse['date']?.toString() ?? date;

      // ==========================================================
      // SPO2 DATA
      // ==========================================================

      final List<dynamic> rawHourlyData =
          jsonResponse['hourly_spo2_data'] as List? ?? [];

      final entries = (jsonResponse['hourly_spo2_data'] as List)
          .map((e) => BloodOxygenData.fromJson(
        e,
        dateString.toString(),
      ))
          .where((data) => data.spo2 > 0)
          .toList();

      // Table data - newest first
      final List<BloodOxygenData> entries1 =
      List<BloodOxygenData>.from(entries)
        ..sort(
              (a, b) => b.date.compareTo(a.date),
        );

      print("📊 SPO2 chart entries: ${entries.length}");

      for (final item in entries) {
        print(
          "📈 Chart -> ${item.day} : ${item.spo2}",
        );
      }

      // ==========================================================
      // RETURN
      // ==========================================================

      return {
        'mainDate': jsonResponse['date'],
        'targetNormal': parseToInt(
          jsonResponse['target_spo2_normal'],
          defaultValue: 91,
        ),
        'targetHigh': parseToInt(
          jsonResponse['target_spo2_high'],
          defaultValue: 95,
        ),
        // Keep decimal value such as 96.6
        'recentSpo2': jsonResponse['recent_spo2'],
        'recentDatetime':
        jsonResponse['recent_datetime'],
        // Chart data
        'chartData': entries,
        // Table data
        'reversetable': entries1,
        'has_data': hasData,
        'no_data_message': noDataMessage,
      };
    } catch (e) {
      print("Exception in fetchDayChart: $e");
      rethrow;
    }
  }




  Future<Map<String, dynamic>> Week_Chart({
    required String userId,
    required String date,
  }) async{
    final String url = '$root/daily_spo2_data';
    final Map<String, dynamic> payload = {
      'user_id': userId,
      'date': date,
      'type': 'weekly'
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        print('Weekly spo2 Response: $jsonResponse');

        if (jsonResponse['status'] == "SUCCESS") {
          // Process weekly data
          List<dynamic> weeklyData = jsonResponse['weekly_spo2_data'];
          List<BloodOxygenData> chartData = [];
          final int spo2traget_normal = jsonResponse['target_spo2_normal'] ?? 91;
          final int spo2traget_high = jsonResponse['target_spo2_high'] ?? 95;
          // Get targets
          final String? recentdate = jsonResponse['recent_datetime']?.toString();
          final String? has_data = jsonResponse['has_data']?.toString();
          final String? no_data_message = jsonResponse['no_data_message']?.toString();
          // Calculate weekly averages
          double spo2Sum = 0;
          int validDays = 0;



          for (var dayData in weeklyData) {
            DateTime date = DateFormat('yyyy-MM-dd').parse(dayData['date']);
            String dayName = DateFormat('E').format(date);

            // Safely parse average_spo2 whether it's string, int, or double
            double spo2Avg = double.tryParse(dayData['average_spo2'].toString()) ?? 0;
            //int spo2Avg = (dayData['average_spo2'] as num?)?.toInt() ?? 0;

            if (spo2Avg > 0) {
              spo2Sum += spo2Avg.toDouble();
              validDays++;
            }

            chartData.add(
              BloodOxygenData(
                //spo2: spo2Avg,
                spo2: spo2Avg.toInt().toDouble(),
                day: dayName,
                date: date,
                months: '',
                Year: '',
              ),
            );
          }

          // // Calculate weekly averages
          // int recentspo2 = jsonResponse['recent_spo2']?.toInt() ?? 0;

          // Safely parse recent_spo2
          int recentspo2 = int.tryParse(jsonResponse['recent_spo2'].toString()) ?? 0;

          // Sort chart data from Sunday -> Saturday
          chartData.sort((a, b) {
            int dayOrder(DateTime date) => date.weekday % 7;
            return dayOrder(a.date).compareTo(dayOrder(b.date));
          });
          final List<BloodOxygenData> chartData1 =
          List<BloodOxygenData>.from(chartData);

          chartData1.sort(
                (a, b) => b.date.compareTo(a.date),
          );
          return {
            "reversetable":chartData1,
            'chartData': chartData,
            'weekspo2': recentspo2,
            'mainDate': '${jsonResponse['week_start']} to ${jsonResponse['week_end']}',
            'recent_datetime': recentdate,
            'target_spo2_normal': spo2traget_normal,
            'target_spo2_high': spo2traget_high,
            "has_data":has_data,
            "no_data_message":no_data_message,
          };
        } else {
          throw Exception('API Error: ${jsonResponse['message']}');
        }
      } else {
        throw Exception('Failed to load data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching weekly spo2 data: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> Month_Chart({
    required String userId,
    required String date,
  }) async {
    final String url = '$root/daily_spo2_data';
    final Map<String, dynamic> payload = {
      'user_id': userId,
      'date': date,
      'type': 'monthly',
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        print('Monthly spo2 Response: $jsonResponse');

        if (jsonResponse['status'] == "SUCCESS") {
          final Map<String, dynamic> monthlyData = jsonResponse['monthly_spo2_data'];
          List<BloodOxygenData> chartData = [];

          final int spo2TargetNormal = jsonResponse['target_spo2_normal'] ?? 91;
          final int spo2TargetHigh = jsonResponse['target_spo2_high'] ?? 95;
          final String? recentDate = jsonResponse['recent_datetime']?.toString();
          final int recentSpo2 = jsonResponse['recent_spo2']?.toInt() ?? 0;
          final String? has_data = jsonResponse['has_data']?.toString();
          final String? no_data_message = jsonResponse['no_data_message']?.toString();
          // monthlyData.forEach((weekLabel, weekData) {
          //   double spo2Avg = weekData['average_spo2']?.toDouble() ?? 0.0;
          //   DateTime startDate = DateFormat('yyyy-MM-dd').parse(weekData['start_date']);
          //   String label = weekLabel; // "W1", "W2", etc.
          //
          //   chartData.add(BloodOxygenData(
          //     spo2: spo2Avg.round(),
          //     day: '', // used as X-axis label
          //     date: startDate, months: label,
          //     Year: '',
          //
          //   ));
          // });

          final DateTime today = DateTime.now();
          final DateTime monthStart = DateTime(today.year, today.month, 1);

          for (int i = 1; i <= 5; i++) {
            String weekKey = 'W$i';
            final data = monthlyData[weekKey];

            // Fallback start date if not present
            final DateTime defaultStartDate = monthStart.add(Duration(days: (i - 1) * 7));
            final String startDateStr = data?['start_date'] ?? defaultStartDate.toIso8601String();
            final DateTime startDate = DateTime.tryParse(startDateStr) ?? defaultStartDate;

            double spo2Avg = data?['average_spo2']?.toDouble() ?? 0.0;
            //int spo2Avg = (data?['average_spo2'] as num?)?.toInt() ?? 0;

            chartData.add(BloodOxygenData(
              //spo2: spo2Avg.toDouble(),
              spo2: spo2Avg.toInt().toDouble(),
              day: '',
              date: startDate,
              months: weekKey,
              Year: '',
            ));
          }

          final List<BloodOxygenData> chartData1 =
          List<BloodOxygenData>.from(chartData);

          chartData1.sort(
                (a, b) => b.date.compareTo(a.date),
          );

          return {
            'chartData': chartData,
            "reversetable":chartData1,
            // 'chartData': chartData,
            'weekspo2': recentSpo2,
            'mainDate': '${jsonResponse['month_start']} to ${jsonResponse['month_end']}',
            'recent_datetime': recentDate,
            'target_spo2_normal': spo2TargetNormal,
            'target_spo2_high': spo2TargetHigh,
            "has_data":has_data,
            "no_data_message":no_data_message,
          };
        } else {
          throw Exception('API Error: ${jsonResponse['message']}');
        }
      } else {
        throw Exception('Failed to load data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching monthly SPO2 data: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> Year_Chart({
    required String userId,
    required String date,
  }) async {
    final String url = '$root/daily_spo2_data';
    final Map<String, dynamic> payload = {
      'user_id': userId,
      'date': date,
      'type': 'yearly',
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        print('Yearly SPO2 Response: $jsonResponse');

        if (jsonResponse['status'] == "SUCCESS") {
          final Map<String, dynamic> yearlyData = jsonResponse['yearly_spo2_data'];
          List<BloodOxygenData> chartData = [];
          final String? has_data = jsonResponse['has_data']?.toString();
          final String? no_data_message = jsonResponse['no_data_message']?.toString();
          final int spo2TargetNormal = jsonResponse['target_spo2_normal'] ?? 91;
          final int spo2TargetHigh = jsonResponse['target_spo2_high'] ?? 95;
          final String? recentDate = jsonResponse['recent_datetime']?.toString();
          final int recentSpo2 = jsonResponse['recent_spo2']?.toInt() ?? 0;

          yearlyData.forEach((monthLabel, monthData) {
            double spo2Avg = monthData['average_spo2']?.toDouble() ?? 0.0;
            //int spo2Avg = (monthData['average_spo2'] as num?)?.toInt() ?? 0;
            DateTime startDate = DateFormat('yyyy-MM-dd').parse(monthData['start_date']);

            chartData.add(BloodOxygenData(
              //spo2: spo2Avg.toDouble(),
              spo2: spo2Avg.toInt().toDouble(),
              day: '', // Not used here
              date: startDate,
              months: monthLabel,
              Year: '', // You can assign year if needed
            ));
          });
          final List<BloodOxygenData> chartData1 =
          List<BloodOxygenData>.from(chartData);

          chartData1.sort(
                (a, b) => b.date.compareTo(a.date),
          );
          return {
            'chartData': chartData,
            "reversetable":chartData1,
            // 'chartData': chartData,
            'weekspo2': recentSpo2,
            'mainDate': '${jsonResponse['year_start']} to ${jsonResponse['year_end']}',
            'recent_datetime': recentDate,
            'target_spo2_normal': spo2TargetNormal,
            'target_spo2_high': spo2TargetHigh,
            "has_data":has_data,
            "no_data_message":no_data_message,
          };
        } else {
          throw Exception('API Error: ${jsonResponse['message']}');
        }
      } else {
        throw Exception('Failed to load data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching yearly SPO2 data: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> MultiYear_Chart(String userId,  int toYear) async {
    final String url = '$root/get_multiyear_spo2_data';
    final Map<String, dynamic> payload = {
      'user_id': userId,
      //'from_year': '${fromYear.toString()}',
      'to_year': '${toYear.toString()}',
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        print('MultiYear SPO2 Response: $jsonResponse');

        if (jsonResponse['status'] == "SUCCESS") {
          final Map<String, dynamic> multiYearData = jsonResponse['multiyear_spo2_data'];
          List<BloodOxygenData> chartData = [];
          final String? has_data = jsonResponse['has_data']?.toString();
          final String? no_data_message = jsonResponse['no_data_message']?.toString();
          final int spo2TargetNormal = jsonResponse['target_spo2_normal'] ?? 91;
          final int spo2TargetHigh = jsonResponse['target_spo2_high'] ?? 95;
          final String? recentDate = jsonResponse['recent_datetime']?.toString();
          final int recentSpo2 = jsonResponse['recent_spo2']?.toInt() ?? 0;

          multiYearData.forEach((yearLabel, yearData) {
            double spo2Avg = yearData['average_spo2']?.toDouble() ?? 0.0;
            //int spo2Avg = (yearData['average_spo2'] as num?)?.toInt() ?? 0;
            DateTime startDate = DateFormat('yyyy-MM-dd').parse(yearData['start_date']);

            chartData.add(BloodOxygenData(
              //spo2: spo2Avg.toDouble(),
              spo2: spo2Avg.toInt().toDouble(),
              day: '', // Not used
              date: startDate,
              months: '', // Not used
              Year: yearLabel, // Set year label
            ));
          });
          final List<BloodOxygenData> chartData1 =
          List<BloodOxygenData>.from(chartData);

          chartData1.sort(
                (a, b) => b.date.compareTo(a.date),
          );
          return {
            'chartData': chartData,
            "reversetable":chartData1,
            'weekspo2': recentSpo2,
            'mainDate': '${jsonResponse['to_year']}',
            'recent_datetime': recentDate,
            'target_spo2_normal': spo2TargetNormal,
            'target_spo2_high': spo2TargetHigh,
            "has_data":has_data,
            "no_data_message":no_data_message,
          };
        } else {
          throw Exception('API Error: ${jsonResponse['message']}');
        }
      } else {
        throw Exception('Failed to load data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching multiyear SPO2 data: $e');
      rethrow;
    }
  }

  // Future<Map<String, dynamic>> MultiYear_Chart(
  //     String userId,
  //     int toYear,
  //     ) async {
  //   final String url = '$root/get_multiyear_spo2_data';
  //
  //   final Map<String, dynamic> payload = {
  //     'user_id': userId,
  //     'to_year': toYear.toString(),
  //   };
  //
  //   try {
  //     final response = await http.post(
  //       Uri.parse(url),
  //       headers: {
  //         'Content-Type': 'application/json',
  //       },
  //       body: jsonEncode(payload),
  //     );
  //
  //     if (response.statusCode != 200) {
  //       throw Exception(
  //         'Failed to load data. Status code: ${response.statusCode}',
  //       );
  //     }
  //
  //     final Map<String, dynamic> jsonResponse =
  //     json.decode(response.body);
  //
  //     print(
  //       'MultiYear SPO2 Response: $jsonResponse',
  //     );
  //
  //     if (jsonResponse['status'] != 'SUCCESS') {
  //       throw Exception(
  //         'API Error: ${jsonResponse['message']}',
  //       );
  //     }
  //
  //     // ==========================================================
  //     // API DATA
  //     // ==========================================================
  //
  //     final Map<String, dynamic> multiYearData =
  //     Map<String, dynamic>.from(
  //       jsonResponse['multiyear_spo2_data'] ?? {},
  //     );
  //
  //     final List<BloodOxygenData> chartData = [];
  //
  //     // ==========================================================
  //     // CONVERT API DATA -> BloodOxygenData
  //     // ==========================================================
  //
  //     multiYearData.forEach((yearLabel, rawYearData) {
  //       final Map<String, dynamic> yearData =
  //       Map<String, dynamic>.from(rawYearData);
  //
  //       final double spo2Avg =
  //           (yearData['average_spo2'] as num?)?.toDouble() ?? 0.0;
  //
  //       final String startDateString =
  //           yearData['start_date']?.toString() ?? '';
  //
  //       DateTime startDate;
  //
  //       try {
  //         startDate = DateFormat(
  //           'yyyy-MM-dd',
  //         ).parse(startDateString);
  //       } catch (_) {
  //         final int year =
  //             int.tryParse(yearLabel.toString()) ?? toYear;
  //
  //         startDate = DateTime(year, 1, 1);
  //       }
  //
  //       chartData.add(
  //         BloodOxygenData(
  //           spo2: spo2Avg,
  //           day: '',
  //           months: '',
  //           Year: yearLabel.toString(),
  //           date: startDate,
  //         ),
  //       );
  //     });
  //
  //     // ==========================================================
  //     // SORT CHART DATA ASCENDING
  //     // 2024, 2025, 2026
  //     // ==========================================================
  //
  //     chartData.sort(
  //           (a, b) => a.date.compareTo(b.date),
  //     );
  //
  //     // ==========================================================
  //     // TABLE DATA
  //     // Latest year first
  //     // 2026, 2025, 2024
  //     // ==========================================================
  //
  //     final List<BloodOxygenData> tableData =
  //     List<BloodOxygenData>.from(chartData);
  //
  //     tableData.sort(
  //           (a, b) => b.date.compareTo(a.date),
  //     );
  //
  //     // ==========================================================
  //     // RESPONSE VALUES
  //     // ==========================================================
  //
  //     final String hasData =
  //         jsonResponse['has_data']?.toString() ?? 'false';
  //
  //     final String noDataMessage =
  //         jsonResponse['no_data_message']?.toString() ?? '';
  //
  //     final int targetNormal =
  //         (jsonResponse['target_spo2_normal'] as num?)
  //             ?.toInt() ??
  //             91;
  //
  //     final int targetHigh =
  //         (jsonResponse['target_spo2_high'] as num?)
  //             ?.toInt() ??
  //             95;
  //
  //     final String? recentDate =
  //     jsonResponse['recent_datetime']?.toString();
  //
  //     final double recentSpo2 =
  //         (jsonResponse['recent_spo2'] as num?)
  //             ?.toDouble() ??
  //             0;
  //
  //     // ==========================================================
  //     // DEBUG
  //     // ==========================================================
  //
  //     print(
  //       '========== MULTI YEAR SPO2 ==========',
  //     );
  //
  //     print(
  //       'chartData length: ${chartData.length}',
  //     );
  //
  //     for (final item in chartData) {
  //       print(
  //         'YEAR: ${item.Year} | '
  //             'SPO2: ${item.spo2} | '
  //             'DATE: ${item.date}',
  //       );
  //     }
  //
  //     print(
  //       '======================================',
  //     );
  //
  //     // ==========================================================
  //     // RETURN
  //     // ==========================================================
  //
  //     return {
  //       'chartData': chartData,
  //       'reversetable': tableData,
  //
  //       // Keep this key because your UI already expects it.
  //       'weekspo2': recentSpo2,
  //
  //       'mainDate':
  //       jsonResponse['to_year']?.toString() ??
  //           toYear.toString(),
  //
  //       'recent_datetime': recentDate,
  //
  //       'target_spo2_normal': targetNormal,
  //       'target_spo2_high': targetHigh,
  //
  //       'has_data': hasData,
  //       'no_data_message': noDataMessage,
  //     };
  //   } catch (e) {
  //     print(
  //       'Error fetching multiyear SPO2 data: $e',
  //     );
  //     rethrow;
  //   }
  // }







}
