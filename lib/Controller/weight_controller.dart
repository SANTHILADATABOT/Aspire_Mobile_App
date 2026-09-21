
import 'dart:convert';
import 'package:azpire_new/Model/weight_model.dart';
import 'package:azpire_new/root/root.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:azpire_new/root/root.dart';


class WeightController extends GetxController {

  String _getAbbreviatedDay(String dayName) {
    switch (dayName) {
      case 'Sunday':
        return 'Su';
      case 'Monday':
        return 'Mo';
      case 'Tuesday':
        return 'Tu';
      case 'Wednesday':
        return 'We';
      case 'Thursday':
        return 'Th';
      case 'Friday':
        return 'Fr';
      case 'Saturday':
        return 'Sa';
      default:
        return 'Unknown'; // Return 'Unknown' if the day doesn't match
    }
  }

  Future<Map<String, dynamic>> Day_Chart(
      String userId,
      String date,
      ) async
  {
    final String url = "$root/weight";

    final Map<String, dynamic> payload = {
      'user_id': userId,
      'date': date,
      'filter': 'day',
    };

    print('Sending Day payload: $payload');

    try {
      final response = await http.post(
        Uri.parse(url),
        body: payload,
      );

      print("Day Response Status: ${response.statusCode}");
      print("Day Response Body: ${response.body}");

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to load day weight data. Status: ${response.statusCode}',
        );
      }

      final Map<String, dynamic> jsonResponse =
      json.decode(response.body);

      print("Daily Weight Response: $jsonResponse");

      if (jsonResponse['status'] != "SUCCESS") {
        throw Exception(
          'API Error: ${jsonResponse['message']}',
        );
      }

      final dayData = jsonResponse['day_chart_weight'];

      List<WeightChartData> chartData = [];

      int weightTarget =
          jsonResponse['weight_target'] ?? 215;

      int bmiTarget =
          jsonResponse['bmi_target'] ?? 30;

      final String? hasData =
      jsonResponse['has_data']?.toString();

      final String? noDataMessage =
      jsonResponse['no_data_message']?.toString();

      // if (dayData != null) {
      //   final String datetime =
      //       dayData['datetime']?.toString() ?? '';
      //
      //   DateTime parsedDate;
      //
      //   try {
      //     parsedDate = DateFormat(
      //       'yyyy-MM-dd hh:mm:ss a',
      //     ).parse(datetime);
      //   } catch (_) {
      //     parsedDate = DateTime.now();
      //   }
      //
      //   final double weight =
      //       (dayData['weight_chart'] as num?)
      //           ?.toDouble() ??
      //           0.0;
      //
      //   final double bmi =
      //       (dayData['bmi_chart'] as num?)
      //           ?.toDouble() ??
      //           0.0;
      //
      //   chartData.add(
      //     WeightChartData(
      //       date: parsedDate,
      //       day: DateFormat('hh:mm a').format(parsedDate),
      //       weightrate: weight,
      //       bmidata: bmi,
      //       months: '',
      //       Years: '',
      //     ),
      //   );
      // }

      if (dayData != null && jsonResponse['has_data'] == true) {
        final String datetime =
            dayData['datetime']?.toString() ?? '';

        DateTime parsedDate;

        try {
          parsedDate = DateFormat(
            'yyyy-MM-dd hh:mm:ss a',
          ).parse(datetime);
        } catch (_) {
          parsedDate = DateTime.now();
        }

        final double? weight =
        (dayData['weight_chart'] as num?)?.toDouble();

        final double? bmi =
        (dayData['bmi_chart'] as num?)?.toDouble();

        // Only add data when actual values exist.
        if (weight != null || bmi != null) {
          chartData.add(
            WeightChartData(
              date: parsedDate,
              day: DateFormat('hh:mm a').format(parsedDate),
              weightrate: weight ?? 0.0,
              bmidata: bmi ?? 0.0,
              months: '',
              Years: '',
            ),
          );
        }
      }

      return {
        'chartData': chartData,

        // Same structure as your Week_Chart
        'weight': jsonResponse['week_weight'],
        'bmi': jsonResponse['bmi'],

        'mainDate': jsonResponse['week_date_time'] ??
            jsonResponse['day_date_time'] ??
            date,

        'weight_target': weightTarget,
        'bmi_target': bmiTarget,

        'has_data': hasData,
        'no_data_message': noDataMessage,
      };
    } catch (e) {
      print('Error fetching daily weight data: $e');
      rethrow;
    }
  }

  // Future<Map<String, dynamic>> Week_Chart(String userId, String date) async {
  //   final String url = "$root/weight";
  //   final Map<String, dynamic> payload = {
  //     'user_id': userId,
  //     'date': date,
  //     'filter': 'week',
  //   };
  //
  //   print('Sending payload: $payload');
  //
  //   try {
  //     final response = await http.post(Uri.parse(url), body: payload);
  //
  //     print("Response Status: ${response.statusCode}");
  //     print("Response Body: ${response.body}");
  //
  //     if (response.statusCode == 200) {
  //       final Map<String, dynamic> jsonResponse = json.decode(response.body);
  //       print("Weekly Weight Response: $jsonResponse");
  //
  //       if (jsonResponse['status'] == "SUCCESS") {
  //         List<dynamic> weeklyData = jsonResponse['week_chart_weight'] ?? [];
  //         final String? has_data = jsonResponse['has_data']?.toString();
  //         final String? no_data_message = jsonResponse['no_data_message']?.toString();
  //         List<WeightChartData> chartData = [];
  //         int weighttarget = jsonResponse['weight_target'] ?? 215;
  //         int bmitarget = jsonResponse['bmi_target'] ?? 30;
  //
  //         print("weighttarget:$weighttarget");
  //         print("bmitarget:$bmitarget");
  //
  //         // ✅ get first data point’s date or fallback to now
  //         DateTime rawDate;
  //         try {
  //           rawDate = weeklyData.isNotEmpty
  //               ? DateTime.parse(weeklyData.first['datetime']).toUtc()
  //               : DateTime.now().toUtc();
  //         } catch (_) {
  //           rawDate = DateTime.now().toUtc();
  //         }
  //
  //         // ✅ align Monday as start of the week (Monday = 1)
  //         // int weekday = rawDate.weekday; // 1 = Mon, 7 = Sun
  //         // DateTime weekStartDate = rawDate.subtract(Duration(days: weekday - 1));
  //
  //         // Align Sunday as start of the week
  //         int daysFromSunday = rawDate.weekday % 7;
  //         DateTime weekStartDate = rawDate.subtract(Duration(days: daysFromSunday));
  //
  //         // ✅ loop from Monday to Sunday
  //         for (int i = 0; i < 7; i++) {
  //           DateTime currentDate = weekStartDate.add(Duration(days: i));
  //           String dateStr = DateFormat('yyyy-MM-dd').format(currentDate);
  //           String dayName = DateFormat('E').format(currentDate.toLocal());
  //
  //           var dayData = weeklyData.firstWhere(
  //                 (entry) {
  //               DateTime entryDate = DateTime.parse(entry['datetime']).toUtc();
  //               return DateFormat('yyyy-MM-dd').format(entryDate) == dateStr;
  //             },
  //             orElse: () => null,
  //           );
  //
  //           double weightValRaw =
  //               (dayData?['weight_chart'] as num?)?.toDouble() ?? 0.0;
  //           double bmiValRaw = (dayData?['bmi_chart'] as num?)?.toDouble() ?? 0.0;
  //
  //           double weightVal = weightValRaw.roundToDouble();
  //           int bmiVal = bmiValRaw.truncate();
  //
  //           print(
  //               "$dayName [$dateStr] → match: ${dayData != null} | weight: $weightVal, bmi: $bmiVal");
  //
  //           chartData.add(WeightChartData(
  //             date: currentDate.toLocal(),
  //             day: dayName,
  //             weightrate: weightVal,
  //             bmidata: bmiVal.toDouble(),
  //             months: '',
  //             Years: '',
  //           ));
  //         }
  //
  //
  //
  //         return {
  //           'chartData': chartData,
  //           'weight': jsonResponse['week_weight'],
  //           'bmi': jsonResponse['bmi'],
  //           'mainDate': jsonResponse['week_date_time'],
  //           'weight_target':weighttarget,
  //           'bmi_target':bmitarget,
  //           "has_data":has_data,
  //           "no_data_message":no_data_message,
  //
  //         };
  //       } else {
  //         throw Exception('API Error: ${jsonResponse['message']}');
  //       }
  //     } else {
  //       throw Exception(
  //           'Failed to load weight data. Status: ${response.statusCode}');
  //     }
  //   } catch (e) {
  //     print('Error fetching weekly weight data: $e');
  //     rethrow;
  //   }
  // }

  Future<Map<String, dynamic>> Week_Chart(
      String userId,
      String date,
      ) async {
    final String url = "$root/weight";

    final Map<String, dynamic> payload = {
      'user_id': userId,
      'date': date,
      'filter': 'week',
    };

    print('Sending payload: $payload');

    try {
      final response = await http.post(
        Uri.parse(url),
        body: payload,
      );

      print("Response Status: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse =
        json.decode(response.body);

        print("Weekly Weight Response: $jsonResponse");

        if (jsonResponse['status'] == "SUCCESS") {
          List<dynamic> weeklyData =
              jsonResponse['week_chart_weight'] ?? [];

          final String? has_data =
          jsonResponse['has_data']?.toString();

          final String? no_data_message =
          jsonResponse['no_data_message']?.toString();

          // Chart list - contains all 7 days
          List<WeightChartData> chartData = [];

          // Table list - contains only days with actual values
          List<WeightChartData> tableData = [];

          int weighttarget =
              jsonResponse['weight_target'] ?? 215;

          int bmitarget =
              jsonResponse['bmi_target'] ?? 30;

          print("weighttarget:$weighttarget");
          print("bmitarget:$bmitarget");

          // Get first API date
          DateTime rawDate;

          try {
            rawDate = weeklyData.isNotEmpty
                ? DateTime.parse(
              weeklyData.first['datetime'],
            )
                : DateTime.now();
          } catch (_) {
            rawDate = DateTime.now();
          }

          // Sunday as start of week
          int daysFromSunday = rawDate.weekday % 7;

          DateTime weekStartDate = rawDate.subtract(
            Duration(days: daysFromSunday),
          );

          // Sun -> Sat
          // for (int i = 0; i < 7; i++) {
          //   DateTime currentDate =
          //   weekStartDate.add(Duration(days: i));
          //
          //   String dateStr =
          //   DateFormat('yyyy-MM-dd').format(currentDate);
          //
          //   String dayName =
          //   DateFormat('E').format(currentDate);
          //
          //   dynamic dayData;
          //
          //   for (final entry in weeklyData) {
          //     try {
          //       final entryDate =
          //       DateTime.parse(entry['datetime']);
          //
          //       final entryDateStr =
          //       DateFormat('yyyy-MM-dd').format(entryDate);
          //
          //       if (entryDateStr == dateStr) {
          //         dayData = entry;
          //         break;
          //       }
          //     } catch (_) {}
          //   }
          //
          //   double weightVal =
          //       (dayData?['weight_chart'] as num?)
          //           ?.toDouble() ??
          //           0.0;
          //
          //   double bmiVal =
          //       (dayData?['bmi_chart'] as num?)
          //           ?.toDouble() ??
          //           0.0;
          //
          //   print(
          //     "$dayName [$dateStr] → "
          //         "match: ${dayData != null} | "
          //         "weight: $weightVal | bmi: $bmiVal",
          //   );
          //
          //   final weightData = WeightChartData(
          //     date: currentDate,
          //     day: dayName,
          //     weightrate: weightVal,
          //     bmidata: bmiVal,
          //     months: '',
          //     Years: '',
          //   );
          //
          //   // =====================================================
          //   // CHART
          //   // Keep all 7 days so Sun-Sat labels are displayed
          //   // =====================================================
          //   chartData.add(weightData);
          //
          //   // =====================================================
          //   // TABLE
          //   // Add only when there is actual data
          //   // =====================================================
          //   if (weightVal != 0 || bmiVal != 0) {
          //     tableData.add(weightData);
          //   }
          // }

          for (int i = 0; i < 7; i++) {
            DateTime currentDate =
            weekStartDate.add(Duration(days: i));

            String dateStr =
            DateFormat('yyyy-MM-dd').format(currentDate);

            String dayName =
            DateFormat('E').format(currentDate);

            dynamic dayData;

            for (final entry in weeklyData) {
              try {
                final entryDate =
                DateTime.parse(entry['datetime']);

                final entryDateStr =
                DateFormat('yyyy-MM-dd').format(entryDate);

                if (entryDateStr == dateStr) {
                  dayData = entry;
                  break;
                }
              } catch (_) {}
            }

            double weightVal =
                (dayData?['weight_chart'] as num?)
                    ?.toDouble() ??
                    0.0;

            double bmiVal =
                (dayData?['bmi_chart'] as num?)
                    ?.toDouble() ??
                    0.0;

            final weightData = WeightChartData(
              date: currentDate,
              day: dayName,
              weightrate: weightVal,
              bmidata: bmiVal,
              months: '',
              Years: '',
            );

            // Chart: keep Sun -> Sat
            chartData.add(weightData);

            // Table: only actual weight/BMI data
            if (weightVal > 0 || bmiVal > 0) {
              tableData.add(weightData);
            }
          }

// IMPORTANT: reverse only table data
          tableData = tableData.reversed.toList();

          print(
            'Final table order: ${tableData.map((e) => '${e.day} ${e.weightrate} ${e.bmidata}').toList()}',
          );

          return {
            'chartData': chartData,
            'tableData': tableData,

            'weight': jsonResponse['week_weight'],
            'bmi': jsonResponse['bmi'],
            'mainDate': jsonResponse['week_date_time'],
            'weight_target': weighttarget,
            'bmi_target': bmitarget,
            'has_data': has_data,
            'no_data_message': no_data_message,
          };

          return {
            // 7 days - used for graph
            'chartData': chartData,

            // Only actual values - used for table
            'tableData': tableData,

            'weight': jsonResponse['week_weight'],
            'bmi': jsonResponse['bmi'],
            'mainDate': jsonResponse['week_date_time'],
            'weight_target': weighttarget,
            'bmi_target': bmitarget,
            'has_data': has_data,
            'no_data_message': no_data_message,
          };
        } else {
          throw Exception(
            'API Error: ${jsonResponse['message']}',
          );
        }
      } else {
        throw Exception(
          'Failed to load weight data. '
              'Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Error fetching weekly weight data: $e');
      rethrow;
    }
  }



  Future<Map<String, dynamic>> Month_Chart(String userId, String date) async {
    final String url = "$root/weight";
    final Map<String, dynamic> payload = {
      'user_id': userId,
      'date': date,
      'filter': 'month',
    };

    print('Sending payload: $payload');

    List<String> generateWeekLabels(String yearMonth) {
      final parts = yearMonth.split("-");
      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);

      final firstDay = DateTime(year, month, 1);
      final lastDay = DateTime(year, month + 1, 0); // Last day of month

      int totalDays = lastDay.day;
      int offsetDays = firstDay.weekday - 1; // Days before 1st to align with week
      int numWeeks = ((offsetDays + totalDays) / 7).ceil();

      return List.generate(numWeeks, (index) => 'W${index + 1}');
    }

    try {
      final response = await http.post(Uri.parse(url), body: payload);

      print("Response Status: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        print("Monthly Weight Response: $jsonResponse");

        if (jsonResponse['status'] == "SUCCESS") {
          final Map<String, dynamic> monthChartData = jsonResponse['month_chart_weight'] ?? {};
          List<WeightChartData> chartData = [];
          int weighttarget = jsonResponse['weight_target'] ?? 215;
          int bmitarget = jsonResponse['bmi_target'] ?? 30;
          final String? has_data = jsonResponse['has_data']?.toString();
          final String? no_data_message = jsonResponse['no_data_message']?.toString();
          // 🔁 Dynamically generate week labels based on the selected month
          final List<String> weekLabels = generateWeekLabels(date);

          for (String weekKey in weekLabels) {
            if (monthChartData.containsKey(weekKey)) {
              final weekData = monthChartData[weekKey];

              String startDateStr = weekData['start_date'] ?? '';
              String endDateStr = weekData['end_date'] ?? '';

              DateTime startDate = DateTime.tryParse(startDateStr) ?? DateTime.now();
              DateTime endDate = DateTime.tryParse(endDateStr) ?? DateTime.now();

              double avgWeight = (weekData['average_weight'] as num?)?.toDouble() ?? 0.0;
              double avgBmi = (weekData['average_bmi'] as num?)?.toDouble() ?? 0.0;

              double weightVal = avgWeight.roundToDouble();
              int bmiVal = avgBmi.truncate();

              print(
                  "$weekKey [${DateFormat('MMM dd').format(startDate)} - ${DateFormat('MMM dd').format(endDate)}] → weight: $weightVal, bmi: $bmiVal");

              chartData.add(
                WeightChartData(
                  date: startDate.toLocal(),
                  day: '',
                  weightrate: weightVal,
                  bmidata: bmiVal.toDouble(),
                  months: weekKey,
                  Years: '',
                ),
              );
            } else {
              // No data for this week → fill with 0
              chartData.add(
                WeightChartData(
                  date: DateTime.now(), // Optional placeholder
                  day: '',
                  weightrate: 0.0,
                  bmidata: 0.0,
                  months: weekKey,
                  Years: '',
                ),
              );
            }
          }
          // final List<WeightChartData> chartData1 =
          // List<WeightChartData>.from(chartData);
          //
          // chartData1.sort(
          //       (a, b) => b.date.compareTo(a.date),
          // );
          final List<WeightChartData> chartData1 = chartData
              .where((item) =>
          item.weightrate != 0 ||
              item.bmidata != 0)
              .toList();

          chartData1.sort(
                (a, b) => b.date.compareTo(a.date),
          );
          return {
            //'chartData': chartData,
            'chartData': chartData,
            "reversetable":chartData1,
            'weight': jsonResponse['month_weight'],
            'bmi': jsonResponse['bmi'],
            'mainDate': jsonResponse['month_date_time'],
            'weight_target': weighttarget,
            'bmi_target': bmitarget,
            "has_data":has_data,
            "no_data_message":no_data_message,
          };
        } else {
          throw Exception('API Error: ${jsonResponse['message']}');
        }
      } else {
        throw Exception('Failed to load month weight data. Status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching monthly weight data: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> Year_Chart(String userId, String date) async {
    final String url = "$root/weight";
    final Map<String, dynamic> payload = {
      'user_id': userId,
      'date': date,
      'filter': 'year',
    };

    print('Sending payload: $payload');

    try {
      final response = await http.post(Uri.parse(url), body: payload);

      print("Response Status: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        print("Yearly Weight Response: $jsonResponse");

        if (jsonResponse['status'] == "SUCCESS") {
          List<dynamic> yearlyData = jsonResponse['year_chart_weight'] ?? [];
          //List<WeightChartData> chartData = [];
          List<WeightChartData> chartData = [];
          List<WeightChartData> tableData = [];
          int weighttarget = jsonResponse['weight_target'] ?? 215;
          int bmitarget = jsonResponse['bmi_target'] ?? 30;
          final String? has_data = jsonResponse['has_data']?.toString();
          final String? no_data_message = jsonResponse['no_data_message']?.toString();
          // ✅ Sort data by date_time in ascending order
          yearlyData.sort((a, b) {
            DateTime dateA = DateFormat('yyyy-MM').parse(a['date_time'], true);
            DateTime dateB = DateFormat('yyyy-MM').parse(b['date_time'], true);

            return dateA.compareTo(dateB); // Jan → Dec
          });

          for (var entry in yearlyData) {
            String dateStr = entry['date_time'];
            String monthName = entry['month_name'];

            DateTime parsedDate;
            try {
              parsedDate = DateFormat('yyyy-MM').parse(dateStr, true).toUtc();
            } catch (_) {
              parsedDate = DateTime.now().toUtc();
            }


            double weightValRaw = (entry['weight_chart'] as num?)?.toDouble() ?? 0.0;
            double bmiValRaw = (entry['bmi_chart'] as num?)?.toDouble() ?? 0.0;

            double weightVal = weightValRaw.roundToDouble();
            int bmiVal = bmiValRaw.truncate();

            print("$monthName [$dateStr] → weight: $weightVal, bmi: $bmiVal");

            // chartData.add(WeightChartData(
            //   date: parsedDate.toLocal(),
            //   day: '',
            //   weightrate: weightVal,
            //   bmidata: bmiVal.toDouble(),
            //   months: DateFormat('MMM').format(parsedDate), // Short month
            //   Years: parsedDate.year.toString(),
            // ));
            final weightData = WeightChartData(
              date: parsedDate.toLocal(),
              day: '',
              weightrate: weightVal,
              bmidata: bmiVal.toDouble(),
              months: DateFormat('MMM').format(parsedDate),
              Years: parsedDate.year.toString(),
            );

// Graph → keep zero values
            chartData.add(weightData);

// Table → only keep actual values
            if (weightVal != 0 || bmiVal != 0) {
              tableData.add(weightData);
            }
          }



          // final List<WeightChartData> chartData1 =
          // List<WeightChartData>.from(chartData);

          final List<WeightChartData> chartData1 =
          List<WeightChartData>.from(tableData);

          chartData1.sort(
                (a, b) => b.date.compareTo(a.date),
          );
          return {
            //'chartData': chartData,
            'chartData': chartData,
            "reversetable":chartData1,
            'weight': jsonResponse['year_weight'],
            'bmi': jsonResponse['bmi'],
            'mainDate': jsonResponse['month_datetime'],
            'weight_target':weighttarget,
            'bmi_target':bmitarget,
            "has_data":has_data,
            "no_data_message":no_data_message,
          };
        }
        else {
          throw Exception('API Error: ${jsonResponse['message']}');
        }
      } else {
        throw Exception('Failed to load year data. Status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching yearly weight data: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> MultiYear_Chart(String userId,  int toYear) async {
    final String url = '$root/weight';
    print("URL: $url");

    final Map<String, dynamic> payload = {
      'user_id': userId,
      'filter':'multiyear',
      // 'from_year': '${fromYear.toString()}',
      'date': '${toYear.toString()}',
    };

    print('Sending payload: $payload');

    try {
      final response = await http.post(Uri.parse(url), body: payload);

      print("Response Status: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        print("Multi-Year Weight Response: $jsonResponse");

        if (jsonResponse['status'] == "SUCCESS") {
          List<dynamic> multiyearData = jsonResponse['multiyear_chart_weight'] ?? [];
          List<WeightChartData> chartData = [];
          int weighttarget = jsonResponse['weight_target'] ?? 215;
          int bmitarget = jsonResponse['bmi_target'] ?? 30;
          final String? has_data = jsonResponse['has_data']?.toString();
          final String? no_data_message = jsonResponse['no_data_message']?.toString();
          // ✅ Sort by date_time ascending (old to recent)
          multiyearData.sort((a, b) {
            DateTime dateA = DateFormat('yyyy-MM-dd HH:mm:ss').parse(a['date_time'], true);
            DateTime dateB = DateFormat('yyyy-MM-dd HH:mm:ss').parse(b['date_time'], true);

            return dateA.compareTo(dateB);
          });

          for (var entry in multiyearData) {
            String dateStr = entry['date_time'];
            String yearLabel = entry['year'];

            DateTime parsedDate;
            try {
              parsedDate = DateFormat('yyyy-MM-dd HH:mm:ss').parse(dateStr, true).toUtc();
            } catch (_) {
              parsedDate = DateTime.now().toUtc();
            }

            double weightValRaw = (entry['weight_chart'] as num?)?.toDouble() ?? 0.0;
            double bmiValRaw = (entry['bmi_chart'] as num?)?.toDouble() ?? 0.0;

            double weightVal = weightValRaw.roundToDouble();
            int bmiVal = bmiValRaw.truncate();

            print("$yearLabel [$dateStr] → weight: $weightVal, bmi: $bmiVal");

            chartData.add(WeightChartData(
              date: parsedDate.toLocal(),
              day: '',
              weightrate: weightVal,
              bmidata: bmiVal.toDouble(),
              months: '',
              Years: parsedDate.year.toString(),
            ));
          }
          final List<WeightChartData> chartData1 =
          List<WeightChartData>.from(chartData);

          chartData1.sort(
                (a, b) => b.date.compareTo(a.date),
          );
          return {
           // 'chartData': chartData,
            'chartData': chartData,
            "reversetable":chartData1,
            'weight': jsonResponse['year_weight'],
            'bmi': jsonResponse['bmi'],
            'mainDate': jsonResponse['year_datetime'],
            'weight_target':weighttarget,
            'bmi_target':bmitarget,
            "has_data":has_data,
            "no_data_message":no_data_message,
          };
        } else {
          throw Exception('API Error: ${jsonResponse['message']}');
        }
      } else {
        throw Exception('Failed to load multiyear data. Status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching multiyear weight data: $e');
      rethrow;
    }
  }



}