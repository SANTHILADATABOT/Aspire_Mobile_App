
import 'dart:convert';
import 'package:azpire_new/Model/sleep_model.dart';
import 'package:azpire_new/View/Sleep_chart.dart';
import 'package:azpire_new/root/root.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';




class SleepController extends GetxController{

  Future<Map<String, dynamic>> Day_Chart({
    required String userId,
    required String date,
    required String type,
  }) async
  {

    double parseDurationToHours(String duration) {
      final regex = RegExp(r'(\d+)h\s*(\d+)m');
      final match = regex.firstMatch(duration);
      if (match != null) {
        final hours = double.parse(match.group(1)!);
        final minutes = double.parse(match.group(2)!);
        return hours + (minutes / 60);
      }
      return 0;
    }

    final response = await http.post(
      Uri.parse("$root/weekly_sleep_data"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'date': date,
        'type': type,
      }),
    );

    print("Day_sleep_chart_Api:${response.body}");

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);

       // final data = jsonResponse['sleep_data'] as Map<String, dynamic>;
      final Map<String, dynamic> data =
      jsonResponse['sleep_data'] is Map
          ? Map<String, dynamic>.from(jsonResponse['sleep_data'])
          : {};
        final recentSleepList = jsonResponse['sleep_list'] ?? [];
        final recentDatetime = jsonResponse['recent_datetime'];
        final targetsleep = jsonResponse['target_sleep'];
      final String? has_data = jsonResponse['has_data']?.toString();
      final String? no_data_message = jsonResponse['no_data_message']?.toString();
        print("SleepList:$recentSleepList");

        String? recentDeep;
        String? recentLight;
        String? recentMiddle;
        String? recentTotal;
        String? recentDeepPercent;
        String? recentLightPercent;
        String? recentMiddlePercent;
        String? recenttotalPercent;

        double yAxisMax = 0.0;

        for (var item in recentSleepList) {
          switch (item['sleep_value']) {
            case 2:
              recentLight = item['hours'];
              recentLightPercent = item['percentage'];
              break;
            case 3:
              recentDeep = item['hours'];
              recentDeepPercent = item['percentage'];
              break;
            case 4:
              recentMiddle = item['hours'];
              recentMiddlePercent = item['percentage'];
              break;
            case 6:
              recentTotal = item['hours'];
              recenttotalPercent = item['percentage'];
              break;
          }
        }

        print('recentTotal:$recentTotal');

        List<SleepBarData> dailyBars = [];
        List<SleepDataChart1> daySummaryList = [];
        double maxTotalSleep = 0.0;

        for (var entry in data.entries) {
          final summary = entry.value['sleep_summary'] ?? {};
          DateTime date = DateTime.tryParse(entry.value['date']) ??
              DateTime.now();

          final lightRaw = summary['2'] ?? '0h 0m';
          final deepRaw = summary['3'] ?? '0h 0m';
          final remRaw = summary['4'] ?? '0h 0m';
          final totalSleepRaw = summary['total'] ?? '0h 0m';

          final lightSleepHours = parseDurationToHours(lightRaw);
          final deepSleepHours = parseDurationToHours(deepRaw);
          final remSleepHours = parseDurationToHours(remRaw);
          final totalSleepHours = parseDurationToHours(totalSleepRaw);

          if (totalSleepHours > maxTotalSleep) {
            maxTotalSleep = totalSleepHours;
          }

          double lightStart = 0;
          double lightEnd = lightSleepHours;

          double deepStart = lightEnd;
          double deepEnd = deepStart + deepSleepHours;

          double remStart = deepEnd;
          double remEnd = remStart + remSleepHours;

          double currentStart = 0;

          if (lightSleepHours > 0) {
            double lightStart = currentStart;
            double lightEnd = lightStart + lightSleepHours;
            dailyBars.add(SleepBarData(
              label: '', // or day name
              startHour: lightStart,
              endHour: lightEnd,
              value: 2, // Light
            ));
            currentStart = lightEnd;
          }

          if (remSleepHours > 0) {
            double remStart = currentStart;
            double remEnd = remStart + remSleepHours;
            dailyBars.add(SleepBarData(
              label: '',
              startHour: remStart,
              endHour: remEnd,
              value: 4, // REM (Middle)
            ));
            currentStart = remEnd;
          }

          if (deepSleepHours > 0) {
            double deepStart = currentStart;
            double deepEnd = deepStart + deepSleepHours;
            dailyBars.add(SleepBarData(
              label: '',
              startHour: deepStart,
              endHour: deepEnd,
              value: 3, // Deep
            ));
          }


          daySummaryList.add(SleepDataChart1(
            time_s: date,
            day_name: '',
            month_name: '',
            years: '',
            awake_s: 0,
            lightSleep_s: 0,
            deepSleep_s: 0,
            remSleep_s: 0,
            awake_s1: 0,
            lightSleep_s1: 0,
            remSleep_s1: 0,
            total_sleep: totalSleepRaw,
            totalLight: lightRaw,
            totalMiddle: remRaw,
            totalDeep: deepRaw,
            light2: 0,
            week_names: '',
          ));

        }

      // Final yAxisMax calculation (rounded to next even number after adding 2 hours)
      final roundedTotal = maxTotalSleep.ceil();
      yAxisMax = ((roundedTotal + 4) / 2).ceil() * 2;

      // final roundedTotal = maxTotalSleep.ceil();
      //
      // yAxisMax = ((roundedTotal + 4) / 2).ceil() * 2;
      //
      // final targetSleepHours =
      // parseDurationToHours(targetsleep?.toString() ?? '0h 0m');
      //
      // if (targetSleepHours > 0 && yAxisMax < targetSleepHours) {
      //   yAxisMax = ((targetSleepHours + 2) / 2).ceil() * 2;
      // }
      //
      // if (yAxisMax <= 0) {
      //   yAxisMax = 12;
      // }

      // return {
      //   'chartData': dailyBars,
      //   'summaryData': daySummaryList,
      //   'recent_datetime': recentDatetime?.toString(),
      //   'recent_sleep_list': recentSleepList,
      //   'recent_light': recentLight?.toString(),
      //   'recent_deep': recentDeep?.toString(),
      //   'recent_rem': recentMiddle?.toString(),
      //   'recent_light_percent': recentLightPercent?.toString(),
      //   'recent_deep_percent': recentDeepPercent?.toString(),
      //   'recent_rem_percent': recentMiddlePercent?.toString(),
      //   'y_axis_max': yAxisMax.toDouble(),
      //   'recent_total': recentTotal?.toString(),
      //   'recent_total_percent': recenttotalPercent?.toString(),
      //   'target_sleep': targetsleep?.toString(),
      // };
     // daySummaryList.sort((a, b) => b.time_s.compareTo(a.time_s));

      return {
        'chartData': dailyBars,
        'summaryData': daySummaryList,
        'recent_datetime': recentDatetime,
        'recent_sleep_list': recentSleepList,
        'recent_light': recentLight,
        'recent_deep': recentDeep,
        'recent_rem': recentMiddle,
        'recent_light_percent': recentLightPercent,
        'recent_deep_percent': recentDeepPercent,
        'recent_rem_percent': recentMiddlePercent,
        'y_axis_max': yAxisMax,
         'recent_total': recentTotal,
         'recent_total_percent':recenttotalPercent,
        'target_sleep':targetsleep,
        "has_data":has_data,
        "no_data_message":no_data_message,
      };
    } else {
      throw Exception('Failed to fetch sleep daily chart');
    }
  }



  Future<Map<String, dynamic>> Week_Chart({
    required String userId,
    required String date,
    required String type,
  }) async {

    double parseDurationToHours(String duration) {
      final regex = RegExp(r'(\d+)h\s*(\d+)m');
      final match = regex.firstMatch(duration);
      if (match != null) {
        final hours = double.parse(match.group(1)!);
        final minutes = double.parse(match.group(2)!);
        return hours + (minutes / 60);
      }
      return 0;
    }

    final response = await http.post(
      Uri.parse("$root/weekly_sleep_data"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'date': date,
        'type': type,
      }),
    );

    print("week_sleep_chart_Api:${response.body}");

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch sleep weekly chart');
    }

    // final Map<String, dynamic> jsonResponse = json.decode(response.body);
    // final Map<String, dynamic> data =
    // (jsonResponse['sleep_data'] ?? {}) as Map<String, dynamic>;
    //
    // final recentSleepList = jsonResponse['sleep_list'] ?? [];
    // final targetsleep = jsonResponse['target_sleep'];
    // final avgsleep = jsonResponse['daily_avg_sleep'];
    // final String? has_data = jsonResponse['has_data']?.toString();
    // final String? no_data_message = jsonResponse['no_data_message']?.toString();

    final Map<String, dynamic> jsonResponse =
    json.decode(response.body) as Map<String, dynamic>;

// ------------------------------------------------------------
// sleep_data
// API can return either:
//   { "sunday": {...}, ... }
// or:
//   []
// ------------------------------------------------------------
    final dynamic sleepDataRaw = jsonResponse['sleep_data'];

    final Map<String, dynamic> data =
    sleepDataRaw is Map
        ? Map<String, dynamic>.from(sleepDataRaw)
        : <String, dynamic>{};

// ------------------------------------------------------------
// sleep_list
// ------------------------------------------------------------
    final dynamic recentSleepRaw = jsonResponse['sleep_list'];

    final List<dynamic> recentSleepList =
    recentSleepRaw is List ? recentSleepRaw : <dynamic>[];

// ------------------------------------------------------------
// target sleep
// ------------------------------------------------------------
    final targetsleep = jsonResponse['target_sleep'];

// ------------------------------------------------------------
// daily average sleep
// ------------------------------------------------------------
    final dynamic avgSleepRaw = jsonResponse['daily_avg_sleep'];

    final List<dynamic> avgsleep =
    avgSleepRaw is List ? avgSleepRaw : <dynamic>[];

// ------------------------------------------------------------
// no-data information
// ------------------------------------------------------------
    final String? has_data =
    jsonResponse['has_data']?.toString();

    final String? no_data_message =
    jsonResponse['no_data_message']?.toString();

    List<SleepBarData> weeklyBars = [];
    List<SleepDataChart1> weekSummaryList = [];
    double maxTotalSleep = 0.0;

    final daysOfWeekMap = {
      'sunday': 'Sun',
      'monday': 'Mon',
      'tuesday': 'Tue',
      'wednesday': 'Wed',
      'thursday': 'Thu',
      'friday': 'Fri',
      'saturday': 'Sat',
    };

    /// ✅ FIXED ORDER (Mon → Sun)
    // final List<String> orderedDays = [
    //   'monday',
    //   'tuesday',
    //   'wednesday',
    //   'thursday',
    //   'friday',
    //   'saturday',
    //   'sunday',
    // ];

    /// FIXED ORDER (Sun → Sat)
    final List<String> orderedDays = [
      'sunday',
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
    ];

    String? recentDeep;
    String? recentLight;
    String? recentMiddle;
    String? recentTotal;
    String? recentDeepPercent;
    String? recentLightPercent;
    String? recentMiddlePercent;
    String? recenttotalPercent;

    for (var item in recentSleepList) {
      switch (item['sleep_value']) {
        case 2:
          recentLight = item['hours'];
          recentLightPercent = item['percentage'];
          break;
        case 3:
          recentDeep = item['hours'];
          recentDeepPercent = item['percentage'];
          break;
        case 4:
          recentMiddle = item['hours'];
          recentMiddlePercent = item['percentage'];
          break;
        case 6:
          recentTotal = item['hours'];
          recenttotalPercent = item['percentage'];
          break;
      }
    }

    /// 🔥 MAIN LOOP – ALL 7 DAYS GUARANTEED

    for (final dayKey in orderedDays) {
      final dayData = data[dayKey];
      final summary = dayData?['sleep_summary'] ?? {};

      final dateTime =
          DateTime.tryParse(dayData?['date'] ?? '') ?? DateTime.now();

      final lightRaw = summary['2'] ?? '0h 0m';
      final deepRaw = summary['3'] ?? '0h 0m';
      final remRaw = summary['4'] ?? '0h 0m';
      final totalRaw = summary['total'] ?? '0h 0m';

      final lightSleepHours = parseDurationToHours(lightRaw);
      final deepSleepHours = parseDurationToHours(deepRaw);
      final remSleepHours = parseDurationToHours(remRaw);
      final totalSleepHours = parseDurationToHours(totalRaw);

      if (totalSleepHours > maxTotalSleep) {
        maxTotalSleep = totalSleepHours;
      }

      final label = daysOfWeekMap[dayKey]!;

      double currentStart = 0;
      bool hasDaySleepData = false;

      // Light Sleep
      if (lightSleepHours > 0) {
        hasDaySleepData = true;

        weeklyBars.add(
          SleepBarData(
            label: label,
            startHour: currentStart,
            endHour: currentStart + lightSleepHours,
            value: 2,
          ),
        );

        currentStart += lightSleepHours;
      }

      // REM Sleep
      if (remSleepHours > 0) {
        hasDaySleepData = true;

        weeklyBars.add(
          SleepBarData(
            label: label,
            startHour: currentStart,
            endHour: currentStart + remSleepHours,
            value: 4,
          ),
        );

        currentStart += remSleepHours;
      }

      // Deep Sleep
      if (deepSleepHours > 0) {
        hasDaySleepData = true;

        weeklyBars.add(
          SleepBarData(
            label: label,
            startHour: currentStart,
            endHour: currentStart + deepSleepHours,
            value: 3,
          ),
        );

        currentStart += deepSleepHours;
      }

      // ==========================================================
      // GRAPH ONLY
      // Always add zero-height bar so Sun-Sat labels are displayed
      // ==========================================================
      if (!hasDaySleepData) {
        weeklyBars.add(
          SleepBarData(
            label: label,
            startHour: 0,
            endHour: 0,
            value: 0,
          ),
        );
      }

      // ==========================================================
      // TABLE ONLY
      // Add the day only when total sleep is greater than zero
      // ==========================================================
      if (totalSleepHours > 0) {
        weekSummaryList.add(
          SleepDataChart1(
            time_s: dateTime,
            day_name: label,
            month_name: '',
            years: '',
            awake_s: 0,
            lightSleep_s: 0,
            deepSleep_s: 0,
            remSleep_s: 0,
            awake_s1: 0,
            lightSleep_s1: 0,
            remSleep_s1: 0,
            total_sleep: totalRaw,
            totalLight: lightRaw,
            totalMiddle: remRaw,
            totalDeep: deepRaw,
            light2: 0,
            week_names: '',
          ),
        );
      }
    }

    final roundedTotal = maxTotalSleep.ceil();
    final yAxisMax = ((roundedTotal + 2) / 2).ceil() * 2;
    weekSummaryList.sort(
          (a, b) => b.time_s.compareTo(a.time_s),
    );
    return {
      'chartData': weeklyBars,
      'summaryData': weekSummaryList,
      'y_axis_max': yAxisMax,
      'recent_sleep_list': recentSleepList,
      'recent_light': recentLight,
      'recent_deep': recentDeep,
      'recent_rem': recentMiddle,
      'recent_light_percent': recentLightPercent,
      'recent_deep_percent': recentDeepPercent,
      'recent_rem_percent': recentMiddlePercent,
      'recent_total': recentTotal,
      'recent_total_percent': recenttotalPercent,
      'target_sleep': targetsleep?.toString(),
      'daily_avg_sleep': avgsleep,
      "has_data":has_data,
      "no_data_message":no_data_message,
    };
  }


  Future<Map<String, dynamic>> Month_Chart({
    required String userId,
    required String date,
    required String type,
  }) async
  {
    String formatHourMinute(double hours) {
      final int h = hours.floor();
      final int m = ((hours - h) * 60).round();
      return '${h}h ${m}m';
    }

    double parseDuration(DateTime start, DateTime end) {
      return end.difference(start).inMinutes / 60.0;
    }

    final response = await http.post(
      Uri.parse("$root/weekly_sleep_data"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'date': date,
        'type': type,
      }),
    );

    print("month_sleep_chart_Api:${response.body}");
    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      // final rawList = jsonResponse['sleep_data']['overall_sleep_sessions'] as List;
      // final recentSleepList = jsonResponse['sleep_list'] ?? [];
      final dynamic sleepData = jsonResponse['sleep_data'];

      List<dynamic> rawList = [];

      if (sleepData is Map<String, dynamic>) {
        final dynamic sessions = sleepData['overall_sleep_sessions'];

        if (sessions is List) {
          rawList = sessions;
        }
      }

      final dynamic sleepListData = jsonResponse['sleep_list'];

      final List<dynamic> recentSleepList =
      sleepListData is List ? sleepListData : [];
      final targetsleep = jsonResponse['target_sleep'];
      final avgsleep = jsonResponse['daily_avg_sleep'];
      final String? has_data = jsonResponse['has_data']?.toString();
      final String? no_data_message = jsonResponse['no_data_message']?.toString();
      String? recentDeepPercent;
      String? recentLightPercent;
      String? recentMiddlePercent;
      String? recenttotalPercent;

      if (jsonResponse['has_data'] != true) {
        DateTime monthStart;

        if (RegExp(r'^\d{4}-\d{2}$').hasMatch(date)) {
          final parts = date.split('-');

          monthStart = DateTime(
            int.parse(parts[0]),
            int.parse(parts[1]),
            1,
          );
        } else {
          monthStart = DateTime.parse(date);
        }

        final int totalDays = DateUtils.getDaysInMonth(
          monthStart.year,
          monthStart.month,
        );

        final List<SleepBarData> emptyBars = [];

        for (int i = 1; i <= totalDays; i++) {
          emptyBars.add(
            SleepBarData(
              label: i.toString(),
              startHour: 0,
              endHour: 0,
              value: 0,
            ),
          );
        }

        return {
          'chartData': emptyBars,
          'summaryData': <SleepDataChart1>[],

          // Keep a valid Y axis when there is no data.
          'y_axis_max': 10.0,

          'mainDate': date,

          'recent_light_percent': '0',
          'recent_deep_percent': '0',
          'recent_rem_percent': '0',
          'recent_total_percent': '0',

          'target_sleep': targetsleep,

          'daily_avg_sleep': '0',

          'has_data': 'false',

          'no_data_message': no_data_message ??
              'No data is available yet. Please continue wearing your wearable. '
                  'Your health data will appear once enough data has been collected.',
        };
      }

      for (var item in recentSleepList) {
        switch (item['sleep_value']) {
          case 2:
            recentLightPercent = item['percentage'];
            break;
          case 3:
            recentDeepPercent = item['percentage'];
            break;
          case 4:
            recentMiddlePercent = item['percentage'];
            break;
          case 6:
            recenttotalPercent = item['percentage'];
            break;
        }
      }

      Map<String, dynamic> dateMap = {};
      for (var item in rawList) {
        final dayKey = (item as Map<String, dynamic>).keys.first;
        final dayData = item[dayKey];
        final dateStr = dayData['date'];
        dateMap[dateStr] = dayData;
      }

      // ✅ Dynamically parse month start
      DateTime monthStart;
      if (RegExp(r'^\d{4}-\d{2}$').hasMatch(date)) {
        final parts = date.split('-');
        final year = int.parse(parts[0]);
        final month = int.parse(parts[1]);
        monthStart = DateTime(year, month, 1);
      } else {
        monthStart = DateTime.parse(date);
      }

      int totalDays = DateUtils.getDaysInMonth(monthStart.year, monthStart.month);

      List<SleepBarData> monthlyBars = [];
      List<SleepDataChart1> monthlySummaryList = [];
      double maxTotalSleep = 0;




      for (int i = 1; i <= totalDays; i++) {
        DateTime current = DateTime(
          monthStart.year,
          monthStart.month,
          i,
        );

        String dateKey = DateFormat('yyyy-MM-dd').format(current);

        final data = dateMap[dateKey];

        final sessions =
        (data != null && data['sleep_sessions'] != null)
            ? data['sleep_sessions'] as List
            : [];

        final summary =
        (data != null && data['sleep_summary'] != null)
            ? data['sleep_summary']
            : {};

        final totalSleepRaw = summary['total'] ?? '0h 0m';

        double light = 0;
        double deep = 0;
        double rem = 0;
        double total = 0;

        final dateFormat = DateFormat('yyyy-MM-dd hh:mm a');

        for (var session in sessions) {
          try {
            final start = dateFormat.parse(session['start_at']);
            final end = dateFormat.parse(session['end_at']);

            final value = session['sleep_value'];

            final hours = parseDuration(start, end);

            switch (value) {
              case 2:
                light += hours;
                break;

              case 3:
                deep += hours;
                break;

              case 4:
                rem += hours;
                break;
            }
          } catch (e) {
            print('⚠️ Failed to parse date in session: $e');
          }
        }

        total = light + deep + rem;

        if (total > maxTotalSleep) {
          maxTotalSleep = total;
        }

        // ---------------------------------------------------------
        // TOTAL SLEEP TO DISPLAY
        // ---------------------------------------------------------

        String finalTotalSleep;

        if (totalSleepRaw == '0h 0m' && total > 0) {
          finalTotalSleep = formatHourMinute(total);
        } else {
          finalTotalSleep = totalSleepRaw;
        }

        // ---------------------------------------------------------
        // GRAPH
        // Always keep the day so X-axis shows 1,2,3...31
        // ---------------------------------------------------------

        double lightStart = 0;
        double lightEnd = lightStart + light;

        double remStart = lightEnd;
        double remEnd = remStart + rem;

        double deepStart = remEnd;
        double deepEnd = deepStart + deep;

        bool hasDaySleepData = total > 0;

        if (hasDaySleepData) {
          // Light
          if (light > 0) {
            monthlyBars.add(
              SleepBarData(
                label: i.toString(),
                startHour: lightStart,
                endHour: lightEnd,
                value: 2,
              ),
            );
          }

          // REM
          if (rem > 0) {
            monthlyBars.add(
              SleepBarData(
                label: i.toString(),
                startHour: remStart,
                endHour: remEnd,
                value: 4,
              ),
            );
          }

          // Deep
          if (deep > 0) {
            monthlyBars.add(
              SleepBarData(
                label: i.toString(),
                startHour: deepStart,
                endHour: deepEnd,
                value: 3,
              ),
            );
          }
        } else {
          // -------------------------------------------------------
          // ZERO SLEEP DAY
          // Add zero-height bar ONLY for graph X-axis label
          // -------------------------------------------------------

          monthlyBars.add(
            SleepBarData(
              label: i.toString(),
              startHour: 0,
              endHour: 0,
              value: 0,
            ),
          );
        }

        // ---------------------------------------------------------
        // TABLE
        // Add ONLY when there is actual sleep
        // ---------------------------------------------------------

        if (total > 0) {
          monthlySummaryList.add(
            SleepDataChart1(
              time_s: current,
              day_name: DateFormat('EEEE').format(current),
              month_name: DateFormat('MMM dd').format(current),
              years: current.year.toString(),
              awake_s: 0,
              lightSleep_s: 0,
              deepSleep_s: 0,
              remSleep_s: 0,
              awake_s1: 0,
              lightSleep_s1: 0,
              remSleep_s1: 0,
              total_sleep: finalTotalSleep,
              totalLight: formatHourMinute(light),
              totalMiddle: formatHourMinute(rem),
              totalDeep: formatHourMinute(deep),
              light2: 0,
              week_names: '',
            ),
          );
        }
      }
// Sort latest date → oldest date
      monthlySummaryList.sort(
            (a, b) => b.time_s.compareTo(a.time_s),
      );
      final yAxisMax = ((maxTotalSleep + 2) / 2).ceil() * 2;

      return {
        'chartData': monthlyBars,
        'summaryData': monthlySummaryList,
        'y_axis_max': yAxisMax,
        'mainDate': date,
        // 'recent_light_percent': recentLightPercent,
        // 'recent_deep_percent': recentDeepPercent,
        // 'recent_rem_percent': recentMiddlePercent,
        // 'recent_total_percent': recenttotalPercent,
        'recent_light_percent': recentLightPercent?.toString(),
        'recent_deep_percent': recentDeepPercent?.toString(),
        'recent_rem_percent': recentMiddlePercent?.toString(),
        'recent_total_percent': recenttotalPercent?.toString(),
        'target_sleep':targetsleep,
        'daily_avg_sleep':avgsleep,
        "has_data":has_data,
        "no_data_message":no_data_message,
      };
    } else {
      throw Exception('Failed to fetch month sleep chart');
    }
  }




  Future<Map<String, dynamic>> Year_Chart({
    required String userId,
    required String date,
    required String type,
  }) async
  {
    String formatHourMinute(double hours) {
      final int h = hours.floor();
      final int m = ((hours - h) * 60).round();
      return '${h}h ${m}m';
    }

    double parseDurationFromString(String duration) {
      try {
        duration = duration.replaceAll('\u00a0', ' ').replaceAll('\u200b', '').trim();
        final regex = RegExp(r'(\d+)h\s*(\d+)m');
        final match = regex.firstMatch(duration);
        if (match != null) {
          final hours = int.tryParse(match.group(1)!) ?? 0;
          final minutes = int.tryParse(match.group(2)!) ?? 0;
          return hours + (minutes / 60.0);
        }
      } catch (e) {
        print("Error parsing duration: $duration");
      }
      return 0.0;
    }

    final response = await http.post(
      Uri.parse("$root/weekly_sleep_data"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'date': date,
        'type': type,
      }),
    );

    print("yearly_sleep_chart_Api:${response.body}");

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      print("Yearlyresponse: $jsonResponse");

      // final Map<String, dynamic> yearData = jsonResponse['sleep_data'] ?? {};
      // final List<dynamic> recentSleepList = jsonResponse['sleep_list'] ?? [];
      // final targetsleep = jsonResponse['target_sleep'];
      // final avgsleep = jsonResponse['daily_avg_sleep'];
      final dynamic sleepDataRaw = jsonResponse['sleep_data'];

      final Map<String, dynamic> yearData =
      sleepDataRaw is Map
          ? Map<String, dynamic>.from(sleepDataRaw)
          : <String, dynamic>{};

      final dynamic sleepListRaw = jsonResponse['sleep_list'];

      final List<dynamic> recentSleepList =
      sleepListRaw is List ? sleepListRaw : <dynamic>[];

      final targetsleep = jsonResponse['target_sleep'];

      final dynamic avgSleepRaw = jsonResponse['daily_avg_sleep'];

      final List<dynamic> avgsleep =
      avgSleepRaw is List ? avgSleepRaw : <dynamic>[];
      final String? has_data = jsonResponse['has_data']?.toString();
      final String? no_data_message = jsonResponse['no_data_message']?.toString();
      String? recentDeepPercent;
      String? recentLightPercent;
      String? recentMiddlePercent;
      String? recentTotalPercent;

      for (var item in recentSleepList) {
        if (item is Map<String, dynamic>) {
          switch (item['sleep_value']) {
            case 2:
              recentLightPercent = item['percentage'];
              break;
            case 3:
              recentDeepPercent = item['percentage'];
              break;
            case 4:
              recentMiddlePercent = item['percentage'];
              break;
            case 6:
              recentTotalPercent = item['percentage'];
              break;
          }
        }
      }

      List<SleepBarData> yearlyBars = [];
      List<SleepDataChart1> yearlySummaryList = [];
      double maxTotalSleep = 0;

      final monthNames = {
        'Jan': 1, 'Feb': 2, 'Mar': 3, 'Apr': 4,
        'May': 5, 'Jun': 6, 'Jul': 7, 'Aug': 8,
        'Sep': 9, 'Oct': 10, 'Nov': 11, 'Dec': 12
      };

      /// Safely extract year even if date is in "yyyy-MM" or "yyyy-MM-dd"
      int parsedYear = 0;
      try {
        parsedYear = DateTime.parse(date.length == 7 ? "$date-01" : date).year;
      } catch (e) {
        print("❌ Failed to parse year from date: $date");
        throw FormatException("Invalid date format: $date");
      }

//       for (var monthKey in monthNames.keys) {
//         print('Processing month: $monthKey');
//         final monthData = yearData[monthKey];
//
//         if (monthData is Map<String, dynamic>) {
//           final summary = monthData;
//           print('Raw Summary for $monthKey: $summary');
//
//           if (summary is Map<String, dynamic>) {
//             final lightStr = summary['2']?.toString() ?? summary[2]?.toString() ?? '0h 0m';
//             final deepStr  = summary['3']?.toString() ?? summary[3]?.toString() ?? '0h 0m';
//             final remStr   = summary['4']?.toString() ?? summary[4]?.toString() ?? '0h 0m';
//             final totalStr = summary['total']?.toString() ?? '0h 0m';
//
//             final light = parseDurationFromString(lightStr);
//             final deep  = parseDurationFromString(deepStr);
//             final rem   = parseDurationFromString(remStr);
//             final total = parseDurationFromString(totalStr);
//
//             print("📊 $monthKey → Light: $lightStr → $light, Deep: $deepStr → $deep, REM: $remStr → $rem");
//
//             // if (light == 0 && deep == 0 && rem == 0) {
//             //   print('⚠️ Skipping $monthKey due to 0 values');
//             //   continue;
//             // }
//
//             if (total > maxTotalSleep) {
//               maxTotalSleep = total;
//             }
//
//           //   double start = 0;
//           //
//           //   // Light (bottom)
//           //   yearlyBars.add(SleepBarData(
//           //     label: monthKey,
//           //     startHour: start,
//           //     endHour: start + light,
//           //     value: 2,
//           //   ));
//           //   start += light;
//           //
//           //   // REM (middle)
//           //   yearlyBars.add(SleepBarData(
//           //     label: monthKey,
//           //     startHour: start,
//           //     endHour: start + rem,
//           //     value: 4,
//           //   ));
//           //   start += rem;
//           //
//           //   // Deep (top)
//           //   yearlyBars.add(SleepBarData(
//           //     label: monthKey,
//           //     startHour: start,
//           //     endHour: start + deep,
//           //     value: 3,
//           //   ));
//           //
//           //   final dummyDate = DateTime(parsedYear, monthNames[monthKey]!, 1);
//           //
//           //   yearlySummaryList.add(SleepDataChart1(
//           //     time_s: dummyDate,
//           //     day_name: DateFormat('EEEE').format(dummyDate),
//           //     month_name: monthKey,
//           //     years: dummyDate.year.toString(),
//           //     awake_s: 0,
//           //     lightSleep_s: 0,
//           //     deepSleep_s: 0,
//           //     remSleep_s: 0,
//           //     awake_s1: 0,
//           //     lightSleep_s1: 0,
//           //     remSleep_s1: 0,
//           //     total_sleep: totalStr,
//           //     totalLight: formatHourMinute(light),
//           //     totalMiddle: formatHourMinute(rem),
//           //     totalDeep: formatHourMinute(deep),
//           //     light2: 0,
//           //     week_names: '',
//           //   ));
//           // }
//             double start = 0;
//             bool hasData = false;
//
// // Light
//             if (light > 0) {
//               hasData = true;
//
//               yearlyBars.add(
//                 SleepBarData(
//                   label: monthKey,
//                   startHour: start,
//                   endHour: start + light,
//                   value: 2,
//                 ),
//               );
//
//               start += light;
//             }
//
// // REM
//             if (rem > 0) {
//               hasData = true;
//
//               yearlyBars.add(
//                 SleepBarData(
//                   label: monthKey,
//                   startHour: start,
//                   endHour: start + rem,
//                   value: 4,
//                 ),
//               );
//
//               start += rem;
//             }
//
// // Deep
//             if (deep > 0) {
//               hasData = true;
//
//               yearlyBars.add(
//                 SleepBarData(
//                   label: monthKey,
//                   startHour: start,
//                   endHour: start + deep,
//                   value: 3,
//                 ),
//               );
//             }
//
//             /// Graph: force month label when there is no data
//             if (!hasData) {
//               yearlyBars.add(
//                 SleepBarData(
//                   label: monthKey,
//                   startHour: 0,
//                   endHour: 0,
//                   value: 0,
//                 ),
//               );
//             }
//
//             final dummyDate = DateTime(
//               parsedYear,
//               monthNames[monthKey]!,
//               1,
//             );
//
//             /// Table: add ONLY when month has data
//             if (hasData) {
//               yearlySummaryList.add(
//                 SleepDataChart1(
//                   time_s: dummyDate,
//                   day_name: DateFormat('EEEE').format(dummyDate),
//                   month_name: monthKey,
//                   years: dummyDate.year.toString(),
//                   awake_s: 0,
//                   lightSleep_s: 0,
//                   deepSleep_s: 0,
//                   remSleep_s: 0,
//                   awake_s1: 0,
//                   lightSleep_s1: 0,
//                   remSleep_s1: 0,
//                   total_sleep: totalStr,
//                   totalLight: formatHourMinute(light),
//                   totalMiddle: formatHourMinute(rem),
//                   totalDeep: formatHourMinute(deep),
//                   light2: 0,
//                   week_names: '',
//                 ),
//               );
//             }
//
//           }}
//       }
      for (final monthKey in monthNames.keys) {
        final monthData = yearData[monthKey];

        final Map<String, dynamic> summary =
        monthData is Map
            ? Map<String, dynamic>.from(monthData)
            : <String, dynamic>{};

        final lightStr =
            summary['2']?.toString() ?? '0h 0m';

        final deepStr =
            summary['3']?.toString() ?? '0h 0m';

        final remStr =
            summary['4']?.toString() ?? '0h 0m';

        final totalStr =
            summary['total']?.toString() ?? '0h 0m';

        final light = parseDurationFromString(lightStr);
        final deep = parseDurationFromString(deepStr);
        final rem = parseDurationFromString(remStr);
        final total = parseDurationFromString(totalStr);

        if (total > maxTotalSleep) {
          maxTotalSleep = total;
        }

        double start = 0;
        bool hasMonthData = false;

        // Light
        if (light > 0) {
          hasMonthData = true;

          yearlyBars.add(
            SleepBarData(
              label: monthKey,
              startHour: start,
              endHour: start + light,
              value: 2,
            ),
          );

          start += light;
        }

        // REM
        if (rem > 0) {
          hasMonthData = true;

          yearlyBars.add(
            SleepBarData(
              label: monthKey,
              startHour: start,
              endHour: start + rem,
              value: 4,
            ),
          );

          start += rem;
        }

        // Deep
        if (deep > 0) {
          hasMonthData = true;

          yearlyBars.add(
            SleepBarData(
              label: monthKey,
              startHour: start,
              endHour: start + deep,
              value: 3,
            ),
          );

          start += deep;
        }

        // IMPORTANT:
        // Always add zero-height bar so Jan-Dec labels appear
        if (!hasMonthData) {
          yearlyBars.add(
            SleepBarData(
              label: monthKey,
              startHour: 0,
              endHour: 0,
              value: 0,
            ),
          );
        }

        final dummyDate = DateTime(
          parsedYear,
          monthNames[monthKey]!,
          1,
        );

        // Table only when data exists
        if (hasMonthData) {
          yearlySummaryList.add(
            SleepDataChart1(
              time_s: dummyDate,
              day_name: DateFormat('EEEE').format(dummyDate),
              month_name: monthKey,
              years: dummyDate.year.toString(),
              awake_s: 0,
              lightSleep_s: 0,
              deepSleep_s: 0,
              remSleep_s: 0,
              awake_s1: 0,
              lightSleep_s1: 0,
              remSleep_s1: 0,
              total_sleep: totalStr,
              totalLight: formatHourMinute(light),
              totalMiddle: formatHourMinute(rem),
              totalDeep: formatHourMinute(deep),
              light2: 0,
              week_names: '',
            ),
          );
        }
      }
      yearlySummaryList.sort(
            (a, b) => b.time_s.compareTo(a.time_s),
      );
      final yAxisMax = ((maxTotalSleep + 2) / 2).ceil() * 2;

      return {
        'chartData': yearlyBars,
        'summaryData': yearlySummaryList,
        'y_axis_max': yAxisMax,
        'mainDate': date,
        'recent_light_percent': recentLightPercent,
        'recent_deep_percent': recentDeepPercent,
        'recent_rem_percent': recentMiddlePercent,
        'recent_total_percent': recentTotalPercent,
        'target_sleep':targetsleep,
        'daily_avg_sleep':avgsleep,
        "has_data":has_data,
        "no_data_message":no_data_message,
      };
    } else {
      throw Exception('Failed to fetch year sleep chart');
    }
  }







  Future<Map<String, dynamic>> MultiYear_Chart({
    required String userId,
    required int toYear,
  }) async
  {
    String formatHourMinute(double hours) {
      final int h = hours.floor();
      final int m = ((hours - h) * 60).round();
      return '${h}h ${m}m';
    }

    double parseDurationFromString(String duration) {
      try {
        duration = duration.replaceAll('\u00a0', ' ').replaceAll('\u200b', '').trim();
        final regex = RegExp(r'(\d+)h\s*(\d+)m');
        final match = regex.firstMatch(duration);
        if (match != null) {
          final hours = int.tryParse(match.group(1)!) ?? 0;
          final minutes = int.tryParse(match.group(2)!) ?? 0;
          return hours + (minutes / 60.0);
        }
      } catch (e) {
        print("Error parsing duration: $duration");
      }
      return 0.0;
    }

    final response = await http.post(
      Uri.parse("$root/get_multiyear_sleep_data"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'to_year': '$toYear',
      }),
    );

    print("multiyear_sleep_chart_Api:${response.body}");

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      print("MultiYear Sleep Response: $jsonResponse");

      final Map<String, dynamic> yearData = jsonResponse['sleep_data'] ?? {};
      final List<dynamic> recentSleepList = jsonResponse['sleep_list'] ?? [];
      final targetsleep = jsonResponse['target_sleep'];
      final avgsleep = jsonResponse['daily_avg_sleep'];
      final String? has_data = jsonResponse['has_data']?.toString();
      final String? no_data_message = jsonResponse['no_data_message']?.toString();
      String? recentDeepPercent;
      String? recentLightPercent;
      String? recentMiddlePercent;
      String? recentTotalPercent;

      for (var item in recentSleepList) {
        if (item is Map<String, dynamic>) {
          switch (item['sleep_value']) {
            case 2:
              recentLightPercent = item['percentage'];
              break;
            case 3:
              recentDeepPercent = item['percentage'];
              break;
            case 4:
              recentMiddlePercent = item['percentage'];
              break;
            case 6:
              recentTotalPercent = item['percentage'];
              break;
          }
        }
      }

      List<SleepBarData> multiYearBars = [];
      List<SleepDataChart1> summaryList = [];
      double maxTotalSleep = 0;

      for (var yearKey in yearData.keys) {
        final yearSleep = yearData[yearKey];
        if (yearSleep is Map<String, dynamic>) {
          final lightStr = yearSleep['2']?.toString() ?? '0h 0m';
          final deepStr = yearSleep['3']?.toString() ?? '0h 0m';
          final remStr = yearSleep['4']?.toString() ?? '0h 0m';
          final totalStr = yearSleep['total']?.toString() ?? '0h 0m';

          final light = parseDurationFromString(lightStr);
          final deep = parseDurationFromString(deepStr);
          final rem = parseDurationFromString(remStr);
          final total = parseDurationFromString(totalStr);

          print("📅 Year: $yearKey → Light: $lightStr → $light, Deep: $deepStr → $deep, REM: $remStr → $rem");

          if (total > maxTotalSleep) {
            maxTotalSleep = total;
          }

          double start = 0;

          multiYearBars.add(SleepBarData(
            label: yearKey,
            startHour: start,
            endHour: start + light,
            value: 2,
          ));
          start += light;

          multiYearBars.add(SleepBarData(
            label: yearKey,
            startHour: start,
            endHour: start + rem,
            value: 4,
          ));
          start += rem;

          multiYearBars.add(SleepBarData(
            label: yearKey,
            startHour: start,
            endHour: start + deep,
            value: 3,
          ));

          final yearDate = DateTime(int.parse(yearKey));

          summaryList.add(SleepDataChart1(
            time_s: yearDate,
            day_name: DateFormat('EEEE').format(yearDate),
            month_name: '',
            years: yearKey,
            awake_s: 0,
            lightSleep_s: 0,
            deepSleep_s: 0,
            remSleep_s: 0,
            awake_s1: 0,
            lightSleep_s1: 0,
            remSleep_s1: 0,
            total_sleep: totalStr,
            totalLight: formatHourMinute(light),
            totalMiddle: formatHourMinute(rem),
            totalDeep: formatHourMinute(deep),
            light2: 0,
            week_names: '',
          ));
        }
      }
      summaryList.sort(
            (a, b) => b.time_s.compareTo(a.time_s),
      );
      final yAxisMax = ((maxTotalSleep + 2) / 2).ceil() * 2;

      return {
        'chartData': multiYearBars,
        'summaryData': summaryList,
        'y_axis_max': yAxisMax,
        'recent_light_percent': recentLightPercent,
        'recent_deep_percent': recentDeepPercent,
        'recent_rem_percent': recentMiddlePercent,
        'recent_total_percent': recentTotalPercent,
        'target_sleep': targetsleep,
        'daily_avg_sleep': avgsleep,
        'mainDate': DateFormat('yyyy-MM-dd').format(DateTime.now()),
        "has_data":has_data,
        "no_data_message":no_data_message,
      };
    } else {
      throw Exception('Failed to fetch multiyear sleep chart');
    }
  }



}

