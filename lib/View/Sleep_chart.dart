import 'dart:async';
import 'dart:convert';
import 'package:azpire_new/Controller/sleep_controller.dart';
import 'package:azpire_new/Model/sleep_model.dart';
import 'package:azpire_new/View/profile.dart';
import 'package:azpire_new/menu/NavMneu.dart';
import 'package:azpire_new/root/root.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/utils/apptext.dart';
import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:azpire_new/widgets/Appexithelper.dart';
import 'package:azpire_new/widgets/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_holo_date_picker/date_picker.dart';
import 'package:flutter_holo_date_picker/flutter_holo_date_picker.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../utils/appimages.dart';
import '../widgets/shimmer_effects.dart';
import 'package:azpire_new/widgets/disclaimers.dart';
import 'Dashboard_screen.dart';



class SleepChartPage extends StatefulWidget {
  var name;
  var email, profile, noti_count;

  SleepChartPage({
    Key? key,
    required this.name,
    required this.email,
    required this.profile,
    required this.noti_count,
  }) : super(key: key);

  @override
  State<SleepChartPage> createState() => _SleepChartPageState();
}

class _SleepChartPageState extends State<SleepChartPage>
    with SingleTickerProviderStateMixin {
  List<SleepData> sleepDataList = [];
  List<SleepDataChart>? sleepDataChartList;

  final List<String> daysOfWeek = [
    'Su',
    'Mo',
    'Tu',
    'We',
    'Th',
    'Fr',
    'Sa',
  ];

  late Animation<double> _opacityAnimation;
  late AnimationController _controller;

  final _advancedDrawerController = AdvancedDrawerController();

  String Reports = 'Day';
  String currentTitle = 'Daily Sleep Average';

  List<SleepDataChart1> _sleepsData = [];

  bool _isLoading = false;
  bool isLoading = false;
  bool is_steps = false;

  String? mainDate;
  String? deepsleep;
  String? lightsleep;
  String? remsleep;
  String? totalsleep;
  String? awake;

  bool _isTextVisibleblue = false;
  bool _isTextVisibleorange = false;
  bool _isTextVisiblered = false;
  bool _isTextVisibleaccent = false;

  DateTime? selectedDate;
  var time;

  List<SleepBarData> _daySleepBars = [];
  List<SleepBarData> _weekSleepBars = [];
  List<SleepBarData> _monthSleepBars = [];
  List<SleepBarData> _yearsleepBars = [];
  List<SleepBarData> _multiYearSleepBars = [];

  String? totalSleepRaw;

  double _getHourValue(DateTime dt) =>
      dt.hour + dt.minute / 60.0;

  final SleepController _sleepcontroller =
  Get.put(SleepController());

  String? deepPercentage;
  String? lightPercentage;
  String? middlePercentage;
  String? totalPercentage;

  double yAxisMax = 0;

  int? fromYear;
  int? toYear;

  String yearPickerLabel = "Pick Years";
  String? Upto;

  String? target_sleep;
  String? day_target_sleep;

  double? targetSleepValue;
  bool target_visible = false;

  late Map<String, Map<String, String>> daySummaries = {};

  // ============================================================
  // AUTO TOOLTIP
  // ============================================================

  late TooltipBehavior _tooltipBehavior;

  final GlobalKey<SfCartesianChartState> _sleepChartKey =
  GlobalKey<SfCartesianChartState>();

  Timer? _tooltipTimer;

  bool _autoTooltipEnabled = true;

  String? username;
  var name;
  var email;
  var pofileimage;
  var noti_count;

  String? hasdata;
  String? nodatamessage;
  int _chartRequestId = 0;

  // ============================================================
  // USERNAME
  // ============================================================

  Future<void> loadUsername() async {
    final prefs = await SharedPreferences.getInstance();

    if (mounted) {
      setState(() {
        username = prefs.getString("name");
      });
    }
  }

  // ============================================================
  // DATE FORMAT
  // ============================================================

  String formatDateTime(String input) {
    try {
      input = input.trim().replaceAll('--', '-');

      DateTime dateTime =
      DateFormat("yyyy-MM-dd hh:mm a").parse(input);

      return DateFormat("MMM dd, yyyy HH:mm")
          .format(dateTime);
    } catch (e) {
      print("Error formatting date: $e");
      return input;
    }
  }

  // ============================================================
  // TARGET SLEEP
  // ============================================================

  double parseTargetSleep(String targetSleepString) {
    final regex = RegExp(
      r'(\d+)\s*h(?:rs?)?\s*(\d+)?\s*m(?:ins?)?',
      caseSensitive: false,
    );

    final match = regex.firstMatch(targetSleepString);

    if (match != null) {
      final hours =
          double.tryParse(match.group(1) ?? '0') ?? 0;

      final minutes =
          double.tryParse(match.group(2) ?? '0') ?? 0;

      return hours + (minutes / 60.0);
    }

    return 0;
  }

  // ============================================================
  // PERCENTAGE
  // ============================================================

  String? _formatPercentage(dynamic value) {
    if (value is String) {
      final stripped = value.replaceAll('%', '');

      final parsed = double.tryParse(stripped);

      return parsed != null
          ? '${parsed.toStringAsFixed(1)}%'
          : null;
    } else if (value is num) {
      return '${value.toDouble().toStringAsFixed(1)}%';
    }

    return null;
  }

  // ============================================================
  // LOADING
  // ============================================================

  void simulateLoading(
      Future<void> Function() chartFunction) async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    await Future.delayed(
      const Duration(milliseconds: 100),
    );

    try {
      await chartFunction();
    } catch (e) {
      print('Chart loading error: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // DATE HELPERS
  // ============================================================

  DateTime _dateOnly(DateTime date) {
    return DateTime(
      date.year,
      date.month,
      date.day,
    );
  }

  DateTime _startOfWeek(DateTime date) {
    final d = _dateOnly(date);

    final difference =
        d.weekday - DateTime.monday;

    return d.subtract(
      Duration(days: difference),
    );
  }

  DateTime _endOfWeek(DateTime date) {
    return _startOfWeek(date).add(
      const Duration(days: 6),
    );
  }

  // ============================================================
  // CURRENT PERIOD
  // ============================================================

  bool _isCurrentPeriod() {
    final now = DateTime.now();
    final selected = selectedDate ?? now;

    switch (Reports) {
      case 'Day':
        return selected.year == now.year &&
            selected.month == now.month &&
            selected.day == now.day;

      case 'Week':
        final selectedWeekStart =
        _startOfWeek(selected);

        final currentWeekStart =
        _startOfWeek(now);

        return DateUtils.isSameDay(
          selectedWeekStart,
          currentWeekStart,
        );

      case 'Month':
        return selected.year == now.year &&
            selected.month == now.month;

      case 'Year':
        return selected.year == now.year;

      case 'Multi-Year':
        return (toYear ?? now.year) >= now.year;

      default:
        return true;
    }
  }

  bool get _canGoNext {
    if (Reports == 'Multi-Year') {
      final now = DateTime.now();

      return (toYear ?? now.year) <
          now.year;
    }

    return !_isCurrentPeriod();
  }

  // ============================================================
  // AUTO TOOLTIP DATA
  // ============================================================

  List<SleepBarData> _getCurrentChartData() {
    switch (Reports) {
      case 'Day':
        return _daySleepBars;

      case 'Week':
        return _weekSleepBars;

      case 'Month':
        return _monthSleepBars;

      case 'Year':
        return _yearsleepBars;

      case 'Multi-Year':
        return _multiYearSleepBars;

      default:
        return [];
    }
  }

  // ============================================================
  // AUTO TOOLTIP POINT INDEX
  //
  // IMPORTANT:
  // Always return FIRST data point.
  // Previously this method searched from the last item,
  // which caused the last tooltip to appear automatically.
  // ============================================================

  int _getTooltipPointIndex() {
    final data = _getCurrentChartData();

    if (data.isEmpty) {
      return 0;
    }

    // ALWAYS SHOW FIRST DATA POINT
    return 0;
  }

  // ============================================================
  // AUTO TOOLTIP
  // ============================================================

  // void _showAutoTooltip() {
  //   // Cancel previous timer.
  //   _tooltipTimer?.cancel();
  //
  //   if (!mounted) {
  //     return;
  //   }
  //
  //   if (!_autoTooltipEnabled) {
  //     return;
  //   }
  //
  //   // Wait until SfCartesianChart has finished rendering.
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     if (!mounted) {
  //       return;
  //     }
  //
  //     final data = _getCurrentChartData();
  //
  //     if (data.isEmpty) {
  //       return;
  //     }
  //
  //     if (hasdata == "false") {
  //       return;
  //     }
  //
  //     // ========================================================
  //     // ALWAYS SELECT FIRST DATA POINT
  //     // ========================================================
  //
  //     final int seriesIndex = 0;
  //     final int pointIndex =
  //     _getTooltipPointIndex();
  //
  //     try {
  //       _tooltipBehavior.showByIndex(
  //         seriesIndex,
  //         pointIndex,
  //       );
  //
  //       // Hide after 5 seconds.
  //       _tooltipTimer = Timer(
  //         const Duration(seconds: 3),
  //             () {
  //           if (!mounted) {
  //             return;
  //           }
  //
  //           _tooltipBehavior.hide();
  //         },
  //       );
  //     } catch (e) {
  //       debugPrint(
  //         "Auto tooltip error: $e",
  //       );
  //     }
  //   });
  // }

  void _showAutoTooltip(int requestId) {
    // Cancel previous timer.
    _tooltipTimer?.cancel();
    _tooltipTimer = null;

    if (!mounted) {
      return;
    }

    // Ignore old chart requests.
    if (requestId != _chartRequestId) {
      return;
    }

    if (!_autoTooltipEnabled) {
      return;
    }

    // Wait until SfCartesianChart has finished rendering.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      // IMPORTANT:
      // A newer chart request may have started while waiting
      // for the next frame.
      if (requestId != _chartRequestId) {
        return;
      }

      final data = _getCurrentChartData();

      if (data.isEmpty) {
        return;
      }

      if (hasdata == "false") {
        return;
      }

      // ========================================================
      // ALWAYS SELECT FIRST DATA POINT
      // ========================================================

      final int seriesIndex = 0;
      final int pointIndex = _getTooltipPointIndex();

      try {
        _tooltipBehavior.showByIndex(
          seriesIndex,
          pointIndex,
        );

        // Hide after 3 seconds.
        _tooltipTimer = Timer(
          const Duration(seconds: 3),
              () {
            if (!mounted) {
              return;
            }

            // Don't touch an old chart.
            if (requestId != _chartRequestId) {
              return;
            }

            try {
              _tooltipBehavior.hide();
            } catch (e) {
              debugPrint(
                'Auto tooltip hide error: $e',
              );
            }
          },
        );
      } catch (e) {
        debugPrint(
          'Auto tooltip error: $e',
        );
      }
    });
  }

  // ============================================================
  // PREVIOUS PERIOD
  // ============================================================

  Future<void> _goToPreviousPeriod() async {
    final current =
        selectedDate ?? DateTime.now();

    if (Reports == 'Day') {
      setState(() {
        selectedDate =
            current.subtract(
              const Duration(days: 1),
            );

        mainDate = DateFormat(
          'MMMM dd, yyyy',
        ).format(selectedDate!);
      });

      await Day_Chart();
      return;
    }

    if (Reports == 'Week') {
      setState(() {
        selectedDate =
            current.subtract(
              const Duration(days: 7),
            );

        mainDate = DateFormat(
          'MMMM dd, yyyy',
        ).format(selectedDate!);
      });

      await Week_Chart();
      return;
    }

    if (Reports == 'Month') {
      setState(() {
        selectedDate = DateTime(
          current.year,
          current.month - 1,
          1,
        );

        mainDate = DateFormat(
          'MMMM-yyyy',
        ).format(selectedDate!);
      });

      await Month_Chart();
      return;
    }

    if (Reports == 'Year') {
      setState(() {
        selectedDate = DateTime(
          current.year - 1,
          1,
          1,
        );

        mainDate = DateFormat(
          'yyyy',
        ).format(selectedDate!);
      });

      await Year_Chart();
      return;
    }

    if (Reports == 'Multi-Year') {
      setState(() {
        toYear =
            (toYear ?? DateTime.now().year) - 1;

        Upto = toYear.toString();

        yearPickerLabel =
            toYear.toString();

        mainDate =
            yearPickerLabel;
      });

      await MultiYear_Chart();
    }
  }

  // ============================================================
  // NEXT PERIOD
  // ============================================================

  Future<void> _goToNextPeriod() async {
    if (!_canGoNext) {
      return;
    }

    final current =
        selectedDate ?? DateTime.now();

    final now = DateTime.now();

    if (Reports == 'Day') {
      DateTime nextDate =
      current.add(
        const Duration(days: 1),
      );

      if (nextDate.isAfter(now)) {
        nextDate = _dateOnly(now);
      }

      setState(() {
        selectedDate = nextDate;

        mainDate = DateFormat(
          'MMMM dd, yyyy',
        ).format(selectedDate!);
      });

      await Day_Chart();
      return;
    }

    if (Reports == 'Week') {
      DateTime nextDate =
      current.add(
        const Duration(days: 7),
      );

      if (nextDate.isAfter(now)) {
        nextDate = now;
      }

      setState(() {
        selectedDate = nextDate;

        mainDate = DateFormat(
          'MMMM dd, yyyy',
        ).format(selectedDate!);
      });

      await Week_Chart();
      return;
    }

    if (Reports == 'Month') {
      final currentMonth = DateTime(
        now.year,
        now.month,
        1,
      );

      DateTime nextMonth = DateTime(
        current.year,
        current.month + 1,
        1,
      );

      if (nextMonth.isAfter(currentMonth)) {
        nextMonth = currentMonth;
      }

      setState(() {
        selectedDate = nextMonth;

        mainDate = DateFormat(
          'MMMM-yyyy',
        ).format(selectedDate!);
      });

      await Month_Chart();
      return;
    }

    if (Reports == 'Year') {
      int nextYear =
          current.year + 1;

      if (nextYear > now.year) {
        nextYear = now.year;
      }

      setState(() {
        selectedDate = DateTime(
          nextYear,
          1,
          1,
        );

        mainDate = DateFormat(
          'yyyy',
        ).format(selectedDate!);
      });

      await Year_Chart();
      return;
    }

    if (Reports == 'Multi-Year') {
      final nextYear =
          (toYear ?? now.year) + 1;

      if (nextYear > now.year) {
        return;
      }

      setState(() {
        toYear = nextYear;

        Upto = toYear.toString();

        yearPickerLabel =
            toYear.toString();

        mainDate =
            yearPickerLabel;
      });

      await MultiYear_Chart();
    }
  }

  // ============================================================
  // DATE PICKER
  // ============================================================

  Future<void> _openDatePicker() async {
    if (Reports == 'Multi-Year') {
      final picked =
      await DatePicker.showSimpleDatePicker(
        context,
        initialDate: toYear != null
            ? DateTime(toYear!)
            : DateTime.now(),
        firstDate: DateTime(1960),
        lastDate: DateTime.now(),
        dateFormat: 'yyyy',
        locale: DateTimePickerLocale.en_us,
        looping: false,
        titleText: 'Select End Year',
      );

      if (picked == null) {
        return;
      }

      setState(() {
        toYear = picked.year;

        Upto = toYear.toString();

        yearPickerLabel =
            toYear.toString();

        mainDate =
            yearPickerLabel;
      });

      await MultiYear_Chart();

      return;
    }

    String dateFormat;

    switch (Reports) {
      case 'Day':
        dateFormat = 'MMMM dd, yyyy';
        break;

      case 'Week':
        dateFormat = 'MMMM dd, yyyy';
        break;

      case 'Month':
        dateFormat = 'MMMM-yyyy';
        break;

      case 'Year':
        dateFormat = 'MMMM-yyyy';
        break;

      default:
        dateFormat = 'MMMM dd, yyyy';
    }

    final picked =
    await DatePicker.showSimpleDatePicker(
      context,
      initialDate:
      selectedDate ?? DateTime.now(),
      firstDate:
      DateTime(1960),
      lastDate:
      DateTime.now(),
      dateFormat: dateFormat,
      locale: DateTimePickerLocale.en_us,
      looping: false,
    );

    if (picked == null) {
      return;
    }

    if (Reports == 'Day') {
      setState(() {
        selectedDate = picked;

        currentTitle =
        'Daily Sleep';

        mainDate = DateFormat(
          'MMMM dd, yyyy',
        ).format(picked);
      });

      await Day_Chart();
    } else if (Reports == 'Week') {
      setState(() {
        selectedDate = picked;

        currentTitle =
        'Weekly Sleep Average';

        mainDate = DateFormat(
          'MMMM dd, yyyy',
        ).format(picked);
      });

      await Week_Chart();
    } else if (Reports == 'Month') {
      setState(() {
        selectedDate = DateTime(
          picked.year,
          picked.month,
          1,
        );

        currentTitle =
        'Monthly Sleep Average';

        mainDate = DateFormat(
          'MMMM-yyyy',
        ).format(selectedDate!);
      });

      await Month_Chart();
    } else if (Reports == 'Year') {
      setState(() {
        selectedDate = DateTime(
          picked.year,
          picked.month,
          1,
        );

        mainDate = DateFormat(
          'MMMM-yyyy',
        ).format(selectedDate!);
      });

      await Year_Chart();
    }
  }

  // ============================================================
  // SELECTED PERIOD
  // ============================================================

  String _selectedPeriodLabel() {
    final date =
        selectedDate ?? DateTime.now();

    switch (Reports) {
      case 'Day':
        return DateFormat(
          'MMMM dd, yyyy',
        ).format(date);

      case 'Week':
        final start =
        _startOfWeek(date);

        final end =
        _endOfWeek(date);

        if (start.year == end.year &&
            start.month == end.month) {
          return '${DateFormat('MMM dd').format(start)} - '
              '${DateFormat('dd, yyyy').format(end)}';
        }

        return '${DateFormat('MMM dd, yyyy').format(start)} - '
            '${DateFormat('MMM dd, yyyy').format(end)}';

      case 'Month':
        return DateFormat(
          'MMMM-yyyy',
        ).format(date);

      case 'Year':
        return DateFormat(
          'MMMM-yyyy',
        ).format(date);

      case 'Multi-Year':
        return yearPickerLabel;

      default:
        return DateFormat(
          'MMMM dd, yyyy',
        ).format(date);
    }
  }

  // ============================================================
  // TITLE
  // ============================================================

  void _updateReportTitle() {
    switch (Reports) {
      case 'Day':
        currentTitle =
        'Daily Sleep Average';
        break;

      case 'Week':
        currentTitle =
        'Weekly Sleep Average';
        break;

      case 'Month':
        currentTitle =
        'Monthly Sleep Average';
        break;

      case 'Year':
        currentTitle =
        'Yearly Sleep Average';
        break;

      case 'Multi-Year':
        currentTitle =
        'Multi-Year Sleep Average';
        break;
    }
  }

  // ============================================================
  // NAVIGATION
  // ============================================================

  Future _navigatePeriod(int direction) async {
    if (Reports == 'Multi-Year') {
      final now = DateTime.now();

      final currentYear =
          toYear ?? now.year;

      final newYear =
          currentYear + direction;

      if (newYear > now.year) {
        return;
      }

      if (newYear < 1960) {
        return;
      }

      setState(() {
        toYear = newYear;

        Upto =
            newYear.toString();

        yearPickerLabel =
            newYear.toString();

        mainDate =
            yearPickerLabel;
      });

      await MultiYear_Chart();

      return;
    }

    if (selectedDate == null) {
      selectedDate =
          DateTime.now();
    }

    DateTime newDate =
    selectedDate!;

    switch (Reports) {
      case 'Day':
        newDate =
            selectedDate!.add(
              Duration(days: direction),
            );
        break;

      case 'Week':
        newDate =
            selectedDate!.add(
              Duration(
                days: direction * 7,
              ),
            );
        break;

      case 'Month':
        newDate = DateTime(
          selectedDate!.year,
          selectedDate!.month + direction,
          1,
        );
        break;

      case 'Year':
        newDate = DateTime(
          selectedDate!.year + direction,
          1,
          1,
        );
        break;
    }

    final now = DateTime.now();

    if (direction > 0) {
      switch (Reports) {
        case 'Day':
          if (_dateOnly(newDate)
              .isAfter(_dateOnly(now))) {
            return;
          }
          break;

        case 'Week':
          if (_startOfWeek(newDate)
              .isAfter(_startOfWeek(now))) {
            return;
          }
          break;

        case 'Month':
          final currentMonth =
          DateTime(
            now.year,
            now.month,
          );

          final requestedMonth =
          DateTime(
            newDate.year,
            newDate.month,
          );

          if (requestedMonth
              .isAfter(currentMonth)) {
            return;
          }
          break;

        case 'Year':
          if (newDate.year >
              now.year) {
            return;
          }
          break;
      }
    }

    setState(() {
      selectedDate = newDate;

      mainDate =
          _selectedPeriodLabel();

      _updateReportTitle();
    });

    await _loadCurrentReport();
  }

  // ============================================================
  // LOAD CURRENT REPORT
  // ============================================================

  Future _loadCurrentReport() async {
    switch (Reports) {
      case 'Day':
        await Day_Chart();
        break;

      case 'Week':
        await Week_Chart();
        break;

      case 'Month':
        await Month_Chart();
        break;

      case 'Year':
        await Year_Chart();
        break;

      case 'Multi-Year':
        await MultiYear_Chart();
        break;
    }
  }

  // ============================================================
  // CHART NAVIGATION
  // ============================================================

  Widget _buildNavigableChart(
      BuildContext context) {
    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.center,
      children: [
        Expanded(
          child:
          _buildChartForCurrentReport(
            context,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // CURRENT CHART
  // ============================================================

  Widget _buildChartForCurrentReport(
      BuildContext context) {
    if (Reports == "Day") {
      return buildSleepChart(
        context: context,
        title: "Sleep for this Day",
        xAxisTitle:
        selectedDate != null
            ? DateFormat(
          'MMM dd, yyyy',
        ).format(selectedDate!)
            : '',
        chartData:
        _daySleepBars,
        fullSleepData:
        _sleepsData,
        yAxisMax:
        yAxisMax,
        yAxisInterval: 1,
        targetSleepValue:
        targetSleepValue,
        onTooltipRenderCustom:
            (TooltipArgs args) {
          args.header = 'Sleep';

          final summary =
          _sleepsData.isNotEmpty
              ? _sleepsData.first
              : null;

          if (summary != null) {
            args.text =
            'Deep : ${summary.totalDeep}\n'
                'Middle : ${summary.totalMiddle}\n'
                'Light : ${summary.totalLight}';
          }
        },
        ismonth: true,
        xAxisInterval: 1,
        isyears: false,
      );
    }

    if (Reports == "Week") {
      return buildSleepChart(
        context: context,
        title: "Avg Daily Sleep",
        xAxisTitle: 'Day',
        chartData:
        _weekSleepBars,
        fullSleepData:
        _sleepsData,
        yAxisMax:
        yAxisMax,
        yAxisInterval: 1,
        targetSleepValue:
        targetSleepValue,
        onTooltipRenderCustom:
            (TooltipArgs args) {
          args.header = "Sleep";

          if (args.dataPoints == null ||
              args.pointIndex == null ||
              args.pointIndex! <
                  0 ||
              args.pointIndex! >=
                  args.dataPoints!.length) {
            return;
          }

          final dayLabel =
              args.dataPoints![
              args.pointIndex!.toInt()
              ].x;

          final summary =
          _sleepsData.firstWhere(
                (e) =>
            e.day_name ==
                dayLabel,
            orElse: () =>
                SleepDataChart1(
                  day_name: '',
                  totalLight: '0h 0m',
                  totalDeep: '0h 0m',
                  totalMiddle: '0h 0m',
                  total_sleep: '0h 0m',
                  light2: 0,
                  week_names: '',
                  awake_s: 0,
                  lightSleep_s: 0,
                  deepSleep_s: 0,
                  remSleep_s: 0,
                  awake_s1: 0,
                  lightSleep_s1: 0,
                  remSleep_s1: 0,
                  time_s: DateTime.now(),
                  month_name: '',
                  years: '',
                ),
          );

          args.text =
          'Deep : ${summary.totalDeep}\n'
              'Middle : ${summary.totalMiddle}\n'
              'Light : ${summary.totalLight}';
        },
        ismonth: true,
        xAxisInterval: 1,
        isyears: false,
      );
    }

    if (Reports == "Month") {
      return buildSleepChart(
        context: context,
        title: "Avg Daily Sleep",
        xAxisTitle: 'Days',
        chartData:
        _monthSleepBars,
        fullSleepData:
        _sleepsData,
        yAxisMax:
        yAxisMax,
        yAxisInterval: 1,
        targetSleepValue:
        targetSleepValue,
        onTooltipRenderCustom:
            (TooltipArgs args) {
          args.header = 'Sleep';

          if (args.dataPoints == null ||
              args.pointIndex == null ||
              args.pointIndex! <
                  0 ||
              args.pointIndex! >=
                  args.dataPoints!.length) {
            return;
          }

          final label =
              args.dataPoints![
              args.pointIndex!.toInt()
              ].x;

          final summary =
          _sleepsData.firstWhere(
                (e) =>
            e.time_s.day
                .toString() ==
                label,
            orElse: () =>
                SleepDataChart1(
                  time_s: DateTime.now(),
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
                  total_sleep: '',
                  totalLight: '0h 0m',
                  totalMiddle: '0h 0m',
                  totalDeep: '0h 0m',
                  light2: 0,
                  week_names: '',
                ),
          );

          args.text =
          'Deep : ${summary.totalDeep}\n'
              'Middle : ${summary.totalMiddle}\n'
              'Light : ${summary.totalLight}';
        },
        ismonth: true,
        xAxisInterval: 2,
        isyears: false,
      );
    }

    if (Reports == "Year") {
      return buildSleepChart(
        context: context,
        title: "Avg Monthly Sleep",
        xAxisTitle: 'Months',
        chartData:
        _yearsleepBars,
        fullSleepData:
        _sleepsData,
        yAxisMax:
        yAxisMax,
        yAxisInterval: 1,
        targetSleepValue:
        targetSleepValue,
        onTooltipRenderCustom:
            (TooltipArgs args) {
          args.header = 'Sleep';

          if (args.dataPoints == null ||
              args.pointIndex == null ||
              args.pointIndex! <
                  0 ||
              args.pointIndex! >=
                  args.dataPoints!.length) {
            return;
          }

          final label =
              args.dataPoints![
              args.pointIndex!.toInt()
              ].x;

          final summary =
          _sleepsData.firstWhere(
                (e) =>
            e.month_name ==
                label,
            orElse: () =>
                SleepDataChart1(
                  time_s: DateTime.now(),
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
                  total_sleep: '',
                  totalLight: '0h 0m',
                  totalMiddle: '0h 0m',
                  totalDeep: '0h 0m',
                  light2: 0,
                  week_names: '',
                ),
          );

          args.text =
          'Deep : ${summary.totalDeep}\n'
              'Middle : ${summary.totalMiddle}\n'
              'Light : ${summary.totalLight}';
        },
        ismonth: false,
        xAxisInterval: 1,
        isyears: false,
      );
    }

    return buildSleepChart(
      context: context,
      title: "Avg Yearly Sleep",
      xAxisTitle: 'Years',
      chartData:
      _multiYearSleepBars,
      fullSleepData:
      _sleepsData,
      yAxisMax:
      yAxisMax,
      yAxisInterval: 1,
      targetSleepValue:
      targetSleepValue,
      onTooltipRenderCustom:
          (TooltipArgs args) {
        args.header = 'Sleep';

        if (args.dataPoints == null ||
            args.pointIndex == null ||
            args.pointIndex! < 0 ||
            args.pointIndex! >=
                args.dataPoints!.length) {
          return;
        }

        final label =
            args.dataPoints![
            args.pointIndex!.toInt()
            ].x;

        final summary =
        _sleepsData.firstWhere(
              (e) =>
          e.years ==
              label,
          orElse: () =>
              SleepDataChart1(
                time_s: DateTime.now(),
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
                total_sleep: '',
                totalLight: '0h 0m',
                totalMiddle: '0h 0m',
                totalDeep: '0h 0m',
                light2: 0,
                week_names: '',
              ),
        );

        args.text =
        'Deep : ${summary.totalDeep}\n'
            'Middle : ${summary.totalMiddle}\n'
            'Light : ${summary.totalLight}';
      },
      ismonth: false,
      xAxisInterval: 1,
      isyears: true,
    );
  }

  // ============================================================
  // INIT STATE
  // ============================================================

  @override
  void initState() {
    super.initState();

    loadUsername();

    _tooltipBehavior = TooltipBehavior(
      enable: true,
      canShowMarker: false,
      textStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );

    _controller =
    AnimationController(
      vsync: this,
      duration:
      const Duration(milliseconds: 500),
    )..repeat(reverse: true);

    _opacityAnimation =
        Tween<double>(
          begin: 1.0,
          end: 0.7,
        ).animate(_controller);

    selectedDate =
        DateTime.now();

    mainDate = DateFormat(
      'MMMM dd, yyyy',
    ).format(selectedDate!);

    Day_Chart();
  }

  // ============================================================
  // COLOR
  // ============================================================

  Color _getColor(int value) {
    switch (value) {
      case 2:
        return const Color(0xFFa4bce7);

      case 4:
        return const Color(0xFFef989e);

      case 3:
        return const Color(0xFFb5e78c);

      case 5:
        return Colors.green;

      default:
        return Colors.white;
    }
  }

  // ============================================================
  // DESCRIPTION
  // ============================================================

  String _getTextBasedOnCondition() {
    if (_isTextVisibleblue) {
      return 'Deep Sleep Level refers to the restorative sleep stage essential for body repair, muscle growth, overall recovery.';
    } else if (_isTextVisibleorange) {
      return 'Light Sleep refers to the sleep stage where the body begins to relax, heart rate slows, and muscle activity decreases.';
    } else if (_isTextVisiblered) {
      return 'Middle Sleep refers to the stage where the body relaxes, heart rate slows, and memory consolidation begins. It bridges light and deep sleep.';
    } else if (_isTextVisibleaccent) {
      return 'Total Sleep refers to the overall duration of time spent sleeping, encompassing all sleep stages.';
    }

    return '';
  }

  final Map<String, String> daysOfWeekMap = {
    'sunday': 'Su',
    'monday': 'Mo',
    'tuesday': 'Tu',
    'wednesday': 'We',
    'thursday': 'Th',
    'friday': 'Fr',
    'saturday': 'Sa',
  };

  // ============================================================
  // DAY API
  // ============================================================

  Future<void> Day_Chart() async {

    final int requestId = ++_chartRequestId;

    if (!mounted) return;

    if (mounted) {
      setState(() => _isLoading = true);
    }

    final SharedPreferences prefs =
    await SharedPreferences.getInstance();

    var user_id =
        prefs.getString('user_id') ?? "";

    try {
      final result =
      await _sleepcontroller.Day_Chart(
        userId: user_id,
        date: DateFormat(
          'yyyy-MM-dd',
        ).format(
          selectedDate ??
              DateTime.now(),
        ),
        type: 'daily',
      );

      if (mounted) {
        setState(() {
          _daySleepBars =
          result['chartData'];

          _sleepsData =
          result['summaryData'];

          mainDate =
          result['mainDate'];

          deepsleep =
          result['recent_deep'];

          lightsleep =
          result['recent_light'];

          remsleep =
          result['recent_rem'];

          deepPercentage =
              _formatPercentage(
                result[
                'recent_deep_percent'],
              );

          lightPercentage =
              _formatPercentage(
                result[
                'recent_light_percent'],
              );

          middlePercentage =
              _formatPercentage(
                result[
                'recent_rem_percent'],
              );

          yAxisMax =
          result['y_axis_max'];

          totalsleep =
          result['recent_total'];

          totalPercentage =
          result[
          'recent_total_percent'];

          day_target_sleep =
          result['target_sleep'];

          targetSleepValue =
              parseTargetSleep(
                day_target_sleep ?? "0",
              );

          target_visible = true;

          hasdata =
          result["has_data"];

          nodatamessage =
          result[
          "no_data_message"];
        });

        // SHOW FIRST DATA TOOLTIP
        _showAutoTooltip(requestId);
      }

      print(
          "✅ Sleep Chart Data Loaded");
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      print(
          '❌ Error loading sleep chart: $e');
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      if (mounted) {
        setState(
              () => _isLoading = false,
        );
      }
    }
  }

  // ============================================================
  // WEEK API
  // ============================================================

  Future<void> Week_Chart() async {
    final int requestId = ++_chartRequestId;

    if (!mounted) return;
    if (mounted) {
      setState(() => _isLoading = true);
    }

    final SharedPreferences prefs =
    await SharedPreferences.getInstance();

    var user_id =
        prefs.getString('user_id') ?? "";

    try {
      final result =
      await _sleepcontroller.Week_Chart(
        userId: user_id,
        date: DateFormat(
          'yyyy-MM-dd',
        ).format(
          selectedDate ??
              DateTime.now(),
        ),
        type: 'weekly',
      );

      deepsleep =
      result['recent_deep'];

      lightsleep =
      result['recent_light'];

      remsleep =
      result['recent_rem'];

      deepPercentage =
          _formatPercentage(
            result[
            'recent_deep_percent'],
          );

      lightPercentage =
          _formatPercentage(
            result[
            'recent_light_percent'],
          );

      middlePercentage =
          _formatPercentage(
            result[
            'recent_rem_percent'],
          );

      // totalsleep =
      // result['recent_total'];
      //
      // totalPercentage =
      // result[
      // 'recent_total_percent'];
      //
      // totalsleep =
      // result['daily_avg_sleep'];

      totalsleep =
      result['recent_total'];

      totalPercentage =
      result['recent_total_percent'];

      if (mounted) {
        setState(() {
          _weekSleepBars =
          result['chartData'];

          _sleepsData =
          result['summaryData'];

          yAxisMax =
              (result['y_axis_max']
              as num)
                  .toDouble();

          mainDate =
          result['mainDate'];

          target_sleep =
          result['target_sleep'];

          targetSleepValue =
              parseTargetSleep(
                target_sleep ?? "0",
              );

          target_visible = true;

          hasdata =
          result["has_data"];

          nodatamessage =
          result[
          "no_data_message"];
        });

        // SHOW FIRST DATA TOOLTIP
        _showAutoTooltip(requestId);
      }

      print(
          "✅ Weekly Sleep Chart Data Loaded");
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      print(
          '❌ Error loading weekly sleep chart: $e');
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      if (mounted) {
        setState(
              () => _isLoading = false,
        );
      }
    }
  }

  // ============================================================
  // MONTH API
  // ============================================================

  Future<void> Month_Chart() async {

    final int requestId = ++_chartRequestId;

    if (!mounted) return;

    if (mounted) {
      setState(() => _isLoading = true);
    }

    final SharedPreferences prefs =
    await SharedPreferences.getInstance();

    var user_id =
        prefs.getString('user_id') ?? "";

    try {
      final result =
      await _sleepcontroller.Month_Chart(
        userId: user_id,
        date: DateFormat(
          'yyyy-MM',
        ).format(
          selectedDate ??
              DateTime.now(),
        ),
        type: 'monthly',
      );

      deepPercentage =
          _formatPercentage(
            result[
            'recent_deep_percent']
                ?.toString() ??
                "0",
          );

      lightPercentage =
          _formatPercentage(
            result[
            'recent_light_percent']
                ?.toString() ??
                "0",
          );

      middlePercentage =
          _formatPercentage(
            result[
            'recent_rem_percent']
                ?.toString() ??
                "0",
          );

      // totalsleep =
      //     result[
      //     'daily_avg_sleep']
      //         ?.toString() ??
      //         "0";

      final dynamic avgSleep = result['daily_avg_sleep'];

      if (avgSleep is List && avgSleep.isEmpty) {
        totalsleep = "0";
      } else if (avgSleep == null) {
        totalsleep = "0";
      } else {
        totalsleep = avgSleep.toString();
      }

      totalPercentage =
          result[
          'recent_total_percent']
              ?.toString() ??
              "0";

      if (mounted) {
        setState(() {
          _monthSleepBars =
              result['chartData'] ?? [];

          _sleepsData =
              result[
              'summaryData'] ??
                  [];

          mainDate =
              result[
              'mainDate']
                  ?.toString() ??
                  "";

          yAxisMax =
              double.tryParse(
                result[
                'y_axis_max']
                    ?.toString() ??
                    "0",
              ) ??
                  0;

          target_sleep =
              result[
              'target_sleep']
                  ?.toString();

          targetSleepValue =
              parseTargetSleep(
                target_sleep ?? "0",
              );

          target_visible = true;

          hasdata =
          result["has_data"];

          nodatamessage =
          result[
          "no_data_message"];
        });

        // SHOW FIRST DATA TOOLTIP
        _showAutoTooltip(requestId);
      }

      print(
          "Monthly Sleep Chart Data Loaded");
    } catch (e, stackTrace) {
      if (!mounted || requestId != _chartRequestId) return;
      print(
          '❌ Error loading Monthly sleep chart: $e');

      print(
          '🪵 StackTrace: $stackTrace');
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      if (mounted) {
        setState(
              () => _isLoading = false,
        );
      }
    }
  }

  // ============================================================
  // YEAR API
  // ============================================================

  Future<void> Year_Chart() async {

    final int requestId = ++_chartRequestId;

    if (!mounted) return;

    if (mounted) {
      setState(() => _isLoading = true);
    }

    final SharedPreferences prefs =
    await SharedPreferences.getInstance();

    var user_id =
        prefs.getString('user_id') ?? "";

    try {
      final result =
      await _sleepcontroller.Year_Chart(
        userId: user_id,
        date: DateFormat(
          'yyyy-MM',
        ).format(
          selectedDate ??
              DateTime.now(),
        ),
        type: 'yearly',
      );

      deepPercentage =
          _formatPercentage(
            result[
            'recent_deep_percent'],
          );

      lightPercentage =
          _formatPercentage(
            result[
            'recent_light_percent'],
          );

      middlePercentage =
          _formatPercentage(
            result[
            'recent_rem_percent'],
          );

      // totalsleep =
      // result[
      // 'daily_avg_sleep'];

      if (mounted) {
        setState(() {
          _yearsleepBars =
          result['chartData'];

          _sleepsData =
          result['summaryData'];

          mainDate =
          result['mainDate'];

          yAxisMax =
              (result['y_axis_max']
              as num)
                  .toDouble();

          target_sleep =
              result[
              'target_sleep']
                  ?.toString();

          targetSleepValue =
              parseTargetSleep(
                target_sleep ?? "0",
              );

          target_visible = true;

          hasdata =
          result["has_data"];

          nodatamessage =
          result[
          "no_data_message"];
        });

        // SHOW FIRST DATA TOOLTIP
        _showAutoTooltip(requestId);
      }

      print(
          "✅ yearly Sleep Chart Data Loaded");
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      print(
          '❌ Error loading Yearly sleep chart: $e');
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      if (mounted) {
        setState(
              () => _isLoading = false,
        );
      }
    }
  }

  // ============================================================
  // MULTI YEAR API
  // ============================================================

  Future<void> MultiYear_Chart() async {

    final int requestId = ++_chartRequestId;

    if (!mounted) return;

    if (mounted) {
      setState(() => _isLoading = true);
    }

    final SharedPreferences prefs =
    await SharedPreferences.getInstance();

    var user_id =
        prefs.getString('user_id') ?? "";

    try {
      final result =
      await _sleepcontroller.MultiYear_Chart(
        userId: user_id,
        toYear: toYear!,
      );

      deepPercentage =
          _formatPercentage(
            result[
            'recent_deep_percent'],
          );

      lightPercentage =
          _formatPercentage(
            result[
            'recent_light_percent'],
          );

      middlePercentage =
          _formatPercentage(
            result[
            'recent_rem_percent'],
          );

      totalsleep =
      result[
      'daily_avg_sleep'];

      if (mounted) {
        setState(() {
          _multiYearSleepBars =
          result['chartData'];

          _sleepsData =
          result['summaryData'];

          mainDate =
          result['mainDate'];

          yAxisMax =
              (result['y_axis_max']
              as num)
                  .toDouble();

          target_sleep =
          result['target_sleep'];

          targetSleepValue =
              parseTargetSleep(
                target_sleep ?? "0",
              );

          target_visible = true;

          hasdata =
          result["has_data"];

          nodatamessage =
          result[
          "no_data_message"];
        });

        // SHOW FIRST DATA TOOLTIP
        _showAutoTooltip(requestId);
      }

      print(
          "✅ Multiyear Sleep Chart Data Loaded");
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      print(
          '❌ Error loading MultiYear sleep chart: $e');
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      if (mounted) {
        setState(
              () => _isLoading = false,
        );
      }
    }
  }

  // ============================================================
  // BUILD SLEEP CHART
  // ============================================================

  Widget buildSleepChart({
    required BuildContext context,
    required String title,
    required String xAxisTitle,
    required List<SleepBarData> chartData,
    required List<SleepDataChart1> fullSleepData,
    required double yAxisMax,
    double yAxisInterval = 1,
    required double? targetSleepValue,
    required bool ismonth,
    required bool isyears,
    required double xAxisInterval,
    required void Function(TooltipArgs)
    onTooltipRenderCustom,
  }) {
    final screenSize =
        MediaQuery.of(context).size;

    final portraitHeight =
    screenSize.height >
        screenSize.width
        ? screenSize.height
        : screenSize.width;

    final chartHeight =
        portraitHeight * 0.4;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
      ),
      height: chartHeight,
      child: SfCartesianChart(
        key: _sleepChartKey,
        annotations:
        hasdata == "false"
            ? <CartesianChartAnnotation>[
          CartesianChartAnnotation(
            widget: SizedBox(
              width: 210,
              child: Center(
                child: Text(
                  nodatamessage ??
                      '',
                  style:
                  TextStyle(
                    fontSize: 12,
                    fontWeight:
                    FontWeight
                        .bold,
                    color: Colors
                        .grey
                        .shade700,
                  ),
                ),
              ),
            ),
            coordinateUnit:
            CoordinateUnit
                .percentage,
            x: '60%',
            y: '30%',
            horizontalAlignment:
            ChartAlignment
                .center,
            verticalAlignment:
            ChartAlignment
                .center,
          ),
        ]
            : <CartesianChartAnnotation>[],

        // ======================================================
        // TOOLTIP
        // ======================================================

        tooltipBehavior:
        _tooltipBehavior,

        onTooltipRender:
        onTooltipRenderCustom,

        title:
        ChartTitle(text: title),

        backgroundColor:
        AppColors.White,

        plotAreaBorderWidth:
        0.0,

        plotAreaBorderColor:
        AppColors
            .greyshaded100,

        // ======================================================
        // X AXIS
        // ======================================================

        primaryXAxis:
        ismonth == true
            ? CategoryAxis(
          majorGridLines:
          MajorGridLines(
            width: 0,
          ),
          majorTickLines:
          MajorTickLines(
            width: 0,
          ),
          axisLine:
          AxisLine(
            width: 1,
            color:
            AppColors.Grey,
          ),
          labelStyle:
          const TextStyle(
            fontSize: 9,
            fontWeight:
            FontWeight.bold,
            color:
            Colors.black,
          ),
          title:
          AxisTitle(
            text:
            xAxisTitle,
          ),
          interval:
          xAxisInterval,
        )
            : isyears == true
            ? CategoryAxis(
          title:
          AxisTitle(
            text:
            xAxisTitle,
          ),
          labelStyle:
          const TextStyle(
            fontSize: 9,
            fontWeight:
            FontWeight
                .bold,
            color:
            Colors.black,
          ),
          majorTickLines:
          MajorTickLines(
            width: 0,
          ),
          majorGridLines:
          MajorGridLines(
            width: 0,
          ),
        )
            : CategoryAxis(
          majorGridLines:
          MajorGridLines(
            width: 0,
          ),
          majorTickLines:
          MajorTickLines(
            width: 0,
          ),
          axisLine:
          AxisLine(
            width: 1,
            color:
            AppColors
                .Grey,
          ),
          labelStyle:
          const TextStyle(
            fontSize: 9,
            fontWeight:
            FontWeight
                .bold,
            color:
            Colors.black,
          ),
          title:
          AxisTitle(
            text:
            xAxisTitle,
          ),
          labelIntersectAction:
          AxisLabelIntersectAction
              .none,
          maximumLabels:
          12,
        ),

        // ======================================================
        // Y AXIS
        // ======================================================

        primaryYAxis:
        NumericAxis(
          minimum: 0,
          maximum: yAxisMax,
          interval:
          yAxisInterval,
          title:
          const AxisTitle(
            text: 'Hours',
          ),
          labelStyle:
          const TextStyle(
            fontSize: 9,
            fontWeight:
            FontWeight.bold,
            color: Colors.black,
          ),
          majorGridLines:
          MajorGridLines(
            width: 0,
          ),
          minorGridLines:
          MinorGridLines(
            width: 0,
          ),
          majorTickLines:
          MajorTickLines(
            width: 0,
          ),
          plotBands: [
            if (targetSleepValue !=
                null &&
                targetSleepValue! >
                    0)
              PlotBand(
                isVisible: true,
                start:
                targetSleepValue!,
                end:
                targetSleepValue!,
                borderColor:
                AppColors
                    .target_color,
                borderWidth: 2,
                text: '',
                horizontalTextAlignment:
                TextAnchor.end,
                verticalTextAlignment:
                TextAnchor.middle,
              ),
          ],
        ),

        // ======================================================
        // SERIES
        // ======================================================

        series: <
            RangeColumnSeries<
                SleepBarData,
                String>>[
          RangeColumnSeries<
              SleepBarData,
              String>(
            dataSource:
            chartData,
            xValueMapper:
                (d, _) =>
            d.label,
            lowValueMapper:
                (d, _) =>
            d.startHour,
            highValueMapper:
                (d, _) =>
            d.endHour,
            pointColorMapper:
                (d, _) =>
                _getColor(
                  d.value,
                ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    // Cancel tooltip timer.
    _tooltipTimer?.cancel();

    // Hide tooltip before disposing.
    try {
      _tooltipBehavior.hide();
    } catch (_) {}

    _controller.dispose();

    super.dispose();
  }

  // ============================================================
  // POSSESSIVE
  // ============================================================

  String makePossessive(
      String? name) {
    if (name == null ||
        name.trim().isEmpty) {
      return '';
    }

    name = name.trim();

    if (name.endsWith('s') ||
        name.endsWith('S')) {
      return "$name'";
    } else {
      return "$name's";
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(
      BuildContext context) {
    Size size =
        MediaQuery.of(context).size;

    return WillPopScope(
      onWillPop: () async {
        if (_advancedDrawerController
            .value.visible) {
          _advancedDrawerController
              .hideDrawer();

          return false;
        }

        return true;
      },
      child: AdvancedDrawer(
        controller:
        _advancedDrawerController,
        backdropColor:
        Colors.grey.shade100,
        drawer: NavMenu(
          name: widget.name,
          email: widget.email,
          profile: widget.profile,
          noti_count:
          widget.noti_count,
        ),
        child: Scaffold(
          backgroundColor: AppColors.updatedcolor,
          appBar: AppBar(
            centerTitle: true,
            title: widget.profile == null ? ShimmerLoadingItem() : Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: (){
                    Get.to(()=>Profile());
                  },
                  child: CircleAvatar(
                    backgroundImage: NetworkImage(widget.profile),
                    radius: 20,
                  ),
                ),
                SizedBox(width: 20),
                TextTitle1(
                  title: "Hi, ${username.toString().capitalizeFirst}",
                  color: AppColors.White,
                ),
                Spacer(),
                IconButton(
                  onPressed: () {
                    _advancedDrawerController.showDrawer();
                  },
                  icon: Icon(
                    Icons.menu,
                    color: AppColors.White,
                  ),
                ),
              ],
            ),
            leading: IconButton(
              onPressed: () {
                if (_advancedDrawerController.value.visible) {
                  _advancedDrawerController.hideDrawer();
                }
                else {
                  Get.back();
                  // Get.offAll(() => DashboardScreen(
                  //   deviceID: '', // pass params if needed
                  // ));
                }
              },
              icon: Icon(Icons.arrow_back_ios, color: AppColors.White,),
            ),
            backgroundColor: AppColors.updatedcolor,
          ),
          body: SafeArea(
            child:
            SingleChildScrollView(
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment
                    .center,
                children: [
                  Text(
                    AppText.sleep_heading,
                    textAlign:
                    TextAlign.center,
                    style: Apptextstyle.s18wbap.copyWith(color: AppColors.White),
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  // ==================================================
                  // REPORT TYPES
                  // ==================================================

                  Padding(
                    padding:
                    const EdgeInsets
                        .symmetric(
                      horizontal: 10,
                    ),
                    child: Column(
                      children: [
                        Align(
                          alignment:
                          Alignment
                              .center,
                          child: Row(
                            mainAxisSize:
                            MainAxisSize
                                .min,
                            children: [
                              GestureDetector(
                                child: Text(
                                  AppText.day,
                                  style: Reports ==
                                      'Day'
                                      ? Apptextstyle
                                      .s16wncR
                                      : Apptextstyle
                                      .s16wncG,
                                ),
                                onTap: () {
                                  setState(() {
                                    Reports =
                                    "Day";

                                    currentTitle =
                                    'Daily Sleep Average';
                                  });

                                  // simulateLoading(
                                  //   Day_Chart,
                                  // );
                                  Day_Chart();
                                },
                              ),

                              const SizedBox(
                                width: 20,
                              ),

                              GestureDetector(
                                child: Text(
                                  AppText.week,
                                  style: Reports ==
                                      'Week'
                                      ? Apptextstyle
                                      .s16wncR
                                      : Apptextstyle
                                      .s16wncG,
                                ),
                                onTap: () {
                                  setState(() {
                                    Reports =
                                    "Week";

                                    currentTitle =
                                    'Weekly Sleep Average';
                                  });

                                  // simulateLoading(
                                  //   Week_Chart,
                                  // );
                                  Week_Chart();
                                },
                              ),

                              const SizedBox(
                                width: 20,
                              ),

                              GestureDetector(
                                child: Text(
                                  AppText.month,
                                  style: Reports ==
                                      'Month'
                                      ? Apptextstyle
                                      .s16wncR
                                      : Apptextstyle
                                      .s16wncG,
                                ),
                                onTap: () {
                                  setState(() {
                                    Reports =
                                    "Month";

                                    currentTitle =
                                    'Monthly Sleep Average';
                                  });

                                  // simulateLoading(
                                  //   Month_Chart,
                                  // );
                                  Month_Chart();
                                },
                              ),

                              const SizedBox(
                                width: 20,
                              ),

                              GestureDetector(
                                child: Text(
                                  AppText.year,
                                  style: Reports ==
                                      'Year'
                                      ? Apptextstyle
                                      .s16wncR
                                      : Apptextstyle
                                      .s16wncG,
                                ),
                                onTap: () {
                                  setState(() {
                                    Reports =
                                    "Year";

                                    currentTitle =
                                    'Yearly Sleep Average';
                                  });

                                  // simulateLoading(
                                  //   Year_Chart,
                                  // );
                                  Year_Chart();
                                },
                              ),

                              const SizedBox(
                                width: 20,
                              ),

                              GestureDetector(
                                child: Text(
                                  AppText.multiyear,
                                  style: Reports ==
                                      'Multi-Year'
                                      ? Apptextstyle
                                      .s16wncR
                                      : Apptextstyle
                                      .s16wncG,
                                ),
                                onTap: () {
                                  setState(() {
                                    Reports =
                                    "Multi-Year";

                                    currentTitle =
                                    'Multi-Year Sleep Average';

                                    final now =
                                    DateTime.now();

                                    toYear =
                                        now.year;

                                    yearPickerLabel =
                                        DateFormat(
                                          'yyyy',
                                        ).format(
                                          DateTime(
                                              toYear!),
                                        );
                                  });

                                  // simulateLoading(
                                  //   MultiYear_Chart,
                                  // );
                                  MultiYear_Chart();
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(
                          height: 10,
                        ),

                        // ==================================================
                        // DATE NAVIGATION
                        // ==================================================

                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment
                              .center,
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .center,
                          children: [
                            GestureDetector(
                              onTap: isLoading
                                  ? null
                                  : _goToPreviousPeriod,
                              child:
                              const Icon(
                                Icons
                                    .chevron_left,
                                size: 34,
                                color:
                                Colors.black,
                              ),
                            ),

                            const SizedBox(
                              width: 15,
                            ),

                            GestureDetector(
                              onTap: isLoading
                                  ? null
                                  : _openDatePicker,
                              child:
                              Container(
                                decoration:
                                BoxDecoration(
                                  color: AppColors
                                      .othersT,
                                  borderRadius:
                                  BorderRadius
                                      .circular(
                                    8,
                                  ),
                                ),
                                padding:
                                const EdgeInsets
                                    .symmetric(
                                  horizontal:
                                  14,
                                  vertical: 9,
                                ),
                                child: Row(
                                  mainAxisSize:
                                  MainAxisSize
                                      .min,
                                  children: [
                                    Text(
                                      Reports ==
                                          'Multi-Year'
                                          ? yearPickerLabel
                                          : Reports ==
                                          'Day'
                                          ? DateFormat(
                                        'MMMM dd, yyyy',
                                      ).format(
                                        selectedDate ??
                                            DateTime.now(),
                                      )
                                          : Reports ==
                                          'Week'
                                          ? DateFormat(
                                        'MMMM dd, yyyy',
                                      ).format(
                                        selectedDate ??
                                            DateTime.now(),
                                      )
                                          : DateFormat(
                                        'MMMM-yyyy',
                                      ).format(
                                        selectedDate ??
                                            DateTime.now(),
                                      ),
                                      style:
                                      const TextStyle(
                                        color:
                                        Colors.white,
                                        fontWeight:
                                        FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(
                                      width: 4,
                                    ),

                                    const Icon(
                                      Icons
                                          .arrow_drop_down,
                                      color:
                                      Colors.white,
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(
                              width: 15,
                            ),

                            GestureDetector(
                              onTap: (_canGoNext &&
                                  !isLoading)
                                  ? _goToNextPeriod
                                  : null,
                              child: Icon(
                                Icons
                                    .chevron_right,
                                size: 34,
                                color: _canGoNext
                                    ? Colors.black
                                    : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(
                    height: 25,
                  ),

                  // ==================================================
                  // CHART
                  // ==================================================

                  if (_isLoading)
                    Shimmer.fromColors(
                      baseColor:
                      Colors.grey[300]!,
                      highlightColor:
                      Colors.grey[100]!,
                      child: Container(
                        width:
                        double.infinity,
                        height:
                        size.height * 0.3,
                        color:
                        Colors.white,
                      ),
                    )
                  else
                    _buildNavigableChart(
                      context,
                    ),

                  const SizedBox(
                    height: 20,
                  ),

                  // ==================================================
                  // SLEEP SUMMARY
                  // ==================================================

                  deepPercentage == null
                      ? const SizedBox()
                      : Padding(
                    padding:
                    const EdgeInsets
                        .only(
                      right: 10,
                      left: 20,
                    ),
                    child:
                    Stack(
                      children: [
                        Padding(
                          padding:
                          const EdgeInsets
                              .fromLTRB(
                            0,
                            20,
                            0,
                            25,
                          ),
                          child:
                          Container(
                            decoration:
                            BoxDecoration(
                              color:
                              const Color(
                                  0xFFffffff),
                              borderRadius:
                              BorderRadius
                                  .circular(
                                5,
                              ),
                              border:
                              Border.all(
                                color: Colors
                                    .grey
                                    .shade500,
                                width: 1,
                              ),
                            ),
                            child:
                            Column(
                              children: [
                                const SizedBox(
                                  height:
                                  30,
                                ),

                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment
                                      .spaceEvenly,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              decoration:
                                              BoxDecoration(
                                                color:
                                                AppColors.others_D,
                                                borderRadius:
                                                BorderRadius.circular(
                                                  5,
                                                ),
                                              ),
                                              padding:
                                              const EdgeInsets.all(
                                                8,
                                              ),
                                              child:
                                              Text(
                                                deepPercentage ??
                                                    '',
                                                style:
                                                Apptextstyle.s10wbcB,
                                              ),
                                            ),

                                            const SizedBox(
                                              width:
                                              5,
                                            ),

                                            Text(
                                              AppText
                                                  .deepsleep,
                                              style:
                                              Apptextstyle.s10wbcB,
                                            ),
                                          ],
                                        ),

                                        const SizedBox(
                                          height:
                                          7,
                                        ),

                                        Row(
                                          children: [
                                            Container(
                                              decoration:
                                              BoxDecoration(
                                                color:
                                                AppColors.others_M,
                                                borderRadius:
                                                BorderRadius.circular(
                                                  5,
                                                ),
                                              ),
                                              padding:
                                              const EdgeInsets.all(
                                                8,
                                              ),
                                              child:
                                              Text(
                                                middlePercentage ??
                                                    '',
                                                style:
                                                Apptextstyle.s10wbcB,
                                              ),
                                            ),

                                            const SizedBox(
                                              width:
                                              5,
                                            ),

                                            Text(
                                              AppText
                                                  .middlesleep,
                                              style:
                                              Apptextstyle.s10wbcB,
                                            ),
                                          ],
                                        ),

                                        const SizedBox(
                                          height:
                                          7,
                                        ),

                                        Row(
                                          children: [
                                            Container(
                                              decoration:
                                              BoxDecoration(
                                                color:
                                                AppColors.others_L,
                                                borderRadius:
                                                BorderRadius.circular(
                                                  5,
                                                ),
                                              ),
                                              padding:
                                              const EdgeInsets.all(
                                                8,
                                              ),
                                              child:
                                              Text(
                                                lightPercentage ??
                                                    '',
                                                style:
                                                Apptextstyle.s10wbcB,
                                              ),
                                            ),

                                            const SizedBox(
                                              width:
                                              5,
                                            ),

                                            Text(
                                              AppText
                                                  .lightsleep,
                                              style:
                                              Apptextstyle.s10wbcB,
                                            ),
                                          ],
                                        ),

                                        const SizedBox(
                                          height:
                                          7,
                                        ),

                                        if (target_visible)
                                          Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment
                                                .center,
                                            children: [
                                              Text(
                                                'Target Daily Sleep is $day_target_sleep',
                                                style:
                                                Apptextstyle.s12wbcG,
                                              ),
                                            ],
                                          ),

                                        const SizedBox(
                                          height:
                                          7,
                                        ),

                                        Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment
                                              .center,
                                          children: [
                                            Text(
                                              'Current Actual Daily Average Sleep is $totalsleep',
                                              style:
                                              Apptextstyle.s12wbcG,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),

                                const SizedBox(
                                  height:
                                  10,
                                ),

                                AnimatedSize(
                                  duration:
                                  const Duration(
                                    milliseconds:
                                    300,
                                  ),
                                  curve:
                                  Curves.easeInCubic,
                                  child:
                                  AnimatedOpacity(
                                    opacity:
                                    is_steps
                                        ? 1.0
                                        : 0.0,
                                    duration:
                                    const Duration(
                                      milliseconds:
                                      300,
                                    ),
                                    child:
                                    is_steps
                                        ? Padding(
                                      padding:
                                      const EdgeInsets.all(
                                        10,
                                      ),
                                      child:
                                      Text(
                                        _getTextBasedOnCondition(),
                                        style:
                                        const TextStyle(
                                          fontSize:
                                          12,
                                        ),
                                      ),
                                    )
                                        : const SizedBox
                                        .shrink(),
                                  ),
                                ),

                                const SizedBox(
                                  height:
                                  15,
                                ),
                              ],
                            ),
                          ),
                        ),

                        Padding(
                          padding:
                          const EdgeInsets
                              .only(
                            left: 18,
                          ),
                          child:
                          AnimatedBuilder(
                            animation:
                            _controller,
                            builder:
                                (context,
                                child) {
                              return Stack(
                                alignment:
                                Alignment
                                    .center,
                                children: [
                                  Opacity(
                                    opacity:
                                    _opacityAnimation
                                        .value,
                                    child:
                                    Container(
                                      width:
                                      45,
                                      height:
                                      45,
                                      decoration:
                                      const BoxDecoration(
                                        color:
                                        Color(
                                          0xFF008080,
                                        ),
                                        shape:
                                        BoxShape.rectangle,
                                      ),
                                    ),
                                  ),

                                  Container(
                                    width:
                                    45,
                                    height:
                                    45,
                                    decoration:
                                    BoxDecoration(
                                      image:
                                      DecorationImage(
                                        image:
                                        AssetImage(
                                          Appimages
                                              .sleep_logo,
                                        ),
                                        fit:
                                        BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ==================================================
                  // TABLE
                  // ==================================================

                  _isLoading
                      ? Center(
                    child:
                    Image.asset(
                      Appimages
                          .applogo,
                      height:
                      size.height *
                          0.07,
                      fit: BoxFit
                          .contain,
                    ),
                  )
                      : Padding(
                    padding:
                    const EdgeInsets
                        .only(
                      left: 20,
                      right: 10,
                      bottom: 10,
                    ),
                    child:
                    Container(
                      decoration:
                      BoxDecoration(
                        color:
                        Colors.white,
                        borderRadius:
                        BorderRadius
                            .circular(
                          5,
                        ),
                        border:
                        Border.all(
                          color:
                          Colors.grey,
                          width: 1,
                        ),
                      ),
                      child:
                      Card(
                        elevation:
                        0,
                        color:
                        Colors.white,
                        child:
                        Column(
                          children: [
                            const SizedBox(
                              height:
                              10,
                            ),

                            Text(
                              currentTitle,
                              style:
                              TextStyle(
                                color:
                                AppColors
                                    .othersT,
                                fontWeight:
                                FontWeight
                                    .bold,
                              ),
                            ),

                            const SizedBox(
                              height:
                              30,
                            ),

                            Padding(
                              padding:
                              const EdgeInsets
                                  .fromLTRB(
                                10,
                                8,
                                0,
                                0,
                              ),
                              child:
                              Row(
                                children: [
                                  Expanded(
                                    child:
                                    Text(
                                      "Date",
                                      style:
                                      TextStyle(
                                        fontWeight:
                                        FontWeight.bold,
                                        color:
                                        AppColors.othersT,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child:
                                    Text(
                                      AppText
                                          .deep,
                                      textAlign:
                                      TextAlign.center,
                                      style:
                                      TextStyle(
                                        fontWeight:
                                        FontWeight.bold,
                                        color:
                                        AppColors.othersT,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child:
                                    Text(
                                      AppText
                                          .middle,
                                      textAlign:
                                      TextAlign.center,
                                      style:
                                      TextStyle(
                                        fontWeight:
                                        FontWeight.bold,
                                        color:
                                        AppColors.othersT,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child:
                                    Text(
                                      AppText
                                          .light,
                                      textAlign:
                                      TextAlign.center,
                                      style:
                                      TextStyle(
                                        fontWeight:
                                        FontWeight.bold,
                                        color:
                                        AppColors.othersT,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child:
                                    Text(
                                      AppText
                                          .total_s1,
                                      textAlign:
                                      TextAlign.center,
                                      style:
                                      TextStyle(
                                        fontWeight:
                                        FontWeight.bold,
                                        color:
                                        AppColors.othersT,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(
                              height:
                              10,
                            ),

                            ListView
                                .builder(
                              padding:
                              const EdgeInsets
                                  .symmetric(
                                horizontal:
                                10,
                              ),
                              shrinkWrap:
                              true,
                              physics:
                              const NeverScrollableScrollPhysics(),
                              itemCount:
                              _sleepsData
                                  .length,
                              itemBuilder:
                                  (context,
                                  index) {
                                return Padding(
                                  padding:
                                  const EdgeInsets
                                      .fromLTRB(
                                    0,
                                    8,
                                    0,
                                    0,
                                  ),
                                  child:
                                  Column(
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child:
                                            Text(
                                              Reports ==
                                                  'Month'
                                                  ? _sleepsData[index]
                                                  .month_name
                                                  : Reports ==
                                                  'Year'
                                                  ? DateFormat(
                                                "MMM",
                                              ).format(
                                                _sleepsData[index]
                                                    .time_s,
                                              )
                                                  : Reports ==
                                                  'Multi-Year'
                                                  ? DateFormat(
                                                "yyyy",
                                              ).format(
                                                _sleepsData[index]
                                                    .time_s,
                                              )
                                                  : Reports ==
                                                  'Week'
                                                  ? _sleepsData[index]
                                                  .day_name
                                                  : DateFormat(
                                                'MMM dd, yyyy',
                                              ).format(
                                                _sleepsData[index]
                                                    .time_s,
                                              ),
                                              style:
                                              const TextStyle(
                                                fontSize:
                                                12,
                                              ),
                                            ),
                                          ),

                                          Expanded(
                                            child:
                                            Center(
                                              child:
                                              Text(
                                                _sleepsData[index]
                                                    .totalDeep,
                                                style:
                                                const TextStyle(
                                                  fontSize:
                                                  12,
                                                ),
                                              ),
                                            ),
                                          ),

                                          Expanded(
                                            child:
                                            Center(
                                              child:
                                              Text(
                                                _sleepsData[index]
                                                    .totalMiddle,
                                                style:
                                                const TextStyle(
                                                  fontSize:
                                                  12,
                                                ),
                                              ),
                                            ),
                                          ),

                                          Expanded(
                                            child:
                                            Center(
                                              child:
                                              Text(
                                                _sleepsData[index]
                                                    .totalLight,
                                                style:
                                                const TextStyle(
                                                  fontSize:
                                                  12,
                                                ),
                                              ),
                                            ),
                                          ),

                                          Expanded(
                                            child:
                                            Center(
                                              child:
                                              Text(
                                                _sleepsData[index]
                                                    .total_sleep,
                                                style:
                                                const TextStyle(
                                                  fontSize:
                                                  12,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      const Divider(),
                                    ],
                                  ),
                                );
                              },
                            ),

                            DisclaimerFooter2(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ================================================================
// SLEEP DATA MODEL
// ================================================================

class SleepDataChart1 {
  final DateTime time_s;

  final String day_name;
  final String month_name;
  final String years;

  final double awake_s;
  final double lightSleep_s;
  final double deepSleep_s;
  final double remSleep_s;

  final double awake_s1;

  final String total_sleep;

  final double lightSleep_s1;
  final double remSleep_s1;

  final String totalLight;
  final String totalMiddle;
  final String totalDeep;

  final double light2;

  final String week_names;

  SleepDataChart1({
    required this.light2,
    required this.totalLight,
    required this.totalMiddle,
    required this.totalDeep,
    required this.total_sleep,
    required this.month_name,
    required this.years,
    required this.day_name,
    required this.time_s,
    required this.awake_s,
    required this.lightSleep_s,
    required this.deepSleep_s,
    required this.remSleep_s,
    required this.awake_s1,
    required this.lightSleep_s1,
    required this.remSleep_s1,
    required this.week_names,
  });
}

