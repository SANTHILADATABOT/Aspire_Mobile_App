import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:azpire_new/Controller/spo2_controller.dart';
import 'package:azpire_new/Model/spo2_model.dart';
import 'package:azpire_new/View/profile.dart';
import 'package:azpire_new/menu/NavMneu.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/widgets/Appexithelper.dart';
import 'package:azpire_new/widgets/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_holo_date_picker/date_picker.dart';
import 'package:flutter_holo_date_picker/i18n/date_picker_i18n.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../utils/appimages.dart';
import '../utils/apptext.dart';
import '../utils/apptextstyle.dart';
import '../widgets/shimmer_effects.dart';
import 'package:azpire_new/widgets/disclaimers.dart';
import 'Dashboard_screen.dart';




class BloodoxygenPressureChartPage extends StatefulWidget {
  var name;
  var email;
  var profile;
  var noti_count;

  BloodoxygenPressureChartPage({
    Key? key,
    required this.name,
    required this.email,
    required this.profile,
    required this.noti_count,
  }) : super(key: key);

  @override
  State createState() => _BloodoxygenPressureChartPageState();
}

class _BloodoxygenPressureChartPageState
    extends State<BloodoxygenPressureChartPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;
  late Animation _opacityAnimation;

  var datetime;

  String currentTitle = 'Daily Blood Oxygen Average';
  String Reports = 'Day';

  //List chartData = [];
  List<BloodOxygenData> chartData = [];
  List<BloodOxygenData> chartData1 = [];

  final spo2Controller _spo2controller = Get.put(spo2Controller());
  final _advancedDrawerController = AdvancedDrawerController();

  int? recentSpo2;
  int? targetNormal;
  int? targetHigh;

  String? recentTime;
  String? _tappedDay;
  String? mainDate;
  String? mainDate1;

  bool _isTextVisibleblue = false;
  bool _isTextVisibleorange = false;
  bool _isTextVisiblegreen = false;
  bool _isTextVisibleaccent = false;

  bool ismmHg220 = false;
  bool ismmhg80 = false;

  bool isLoading = false;

  DateTime? selectedDate;

  TextEditingController syscontroller = TextEditingController();
  TextEditingController diacontroller = TextEditingController();

  bool is_heart_rate = false;
  bool is_oxygen = false;

  late TooltipBehavior _tooltipBehavior;

  int? fromYear;
  int? toYear;

  String yearPickerLabel = "Pick Years";
  String? Upto;

  String? username;

  var name;
  var email;
  var pofileimage;
  var noti_count;
  String? hasdata; // Variable to store the fetched date
  String? nodatamessage;
  int _chartRequestId = 0;
  // ------------------------------------------------------------
  // USERNAME
  // ------------------------------------------------------------

  Timer? _tooltipTimer;
  Future loadUsername() async {
    final prefs = await SharedPreferences.getInstance();

    if (mounted) {
      setState(() {
        username = prefs.getString("name");
      });
    }
  }

  // ------------------------------------------------------------
  // DATE FORMAT
  // ------------------------------------------------------------

  String formatDateTime(String input) {
    try {
      input = input.trim().replaceAll('--', '-');

      DateTime dateTime =
      DateFormat("yyyy-MM-dd hh:mm a").parse(input);

      return DateFormat("MMM dd, yyyy HH:mm").format(dateTime);
    } catch (e) {
      print("Error formatting date: $e");
      return input;
    }
  }

  // ------------------------------------------------------------
  // TEXT VISIBILITY
  // ------------------------------------------------------------

  void _toggleTextVisibility({
    bool isBlue = false,
    bool isOrange = false,
    bool isRed = false,
    bool isAccent = false,
  }) {
    setState(() {
      if (isBlue) {
        _isTextVisibleblue = !_isTextVisibleblue;
        _isTextVisibleorange = false;
        _isTextVisiblegreen = false;
        _isTextVisibleaccent = false;
      } else if (isOrange) {
        _isTextVisibleorange = !_isTextVisibleorange;
        _isTextVisibleblue = false;
        _isTextVisiblegreen = false;
        _isTextVisibleaccent = false;
      } else if (isRed) {
        _isTextVisiblegreen = !_isTextVisiblegreen;
        _isTextVisibleblue = false;
        _isTextVisibleorange = false;
        _isTextVisibleaccent = false;
      } else if (isAccent) {
        _isTextVisibleaccent = !_isTextVisibleaccent;
        _isTextVisibleblue = false;
        _isTextVisibleorange = false;
        _isTextVisiblegreen = false;
      }

      is_oxygen = _isTextVisibleblue ||
          _isTextVisibleorange ||
          _isTextVisiblegreen ||
          _isTextVisibleaccent;
    });
  }

  // ------------------------------------------------------------
  // LOADING
  // ------------------------------------------------------------

  Future<void> simulateLoading(
      Future Function() chartFunction) async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    try {
      await Future.delayed(const Duration(milliseconds: 300));
      await chartFunction();
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ------------------------------------------------------------
  // INFO
  // ------------------------------------------------------------

  void _toggletextinfo() {
    setState(() {
      is_heart_rate = !is_heart_rate;
      is_oxygen = !is_oxygen;
    });
  }

  // ------------------------------------------------------------
  // DATE PERIOD HELPERS
  // ------------------------------------------------------------

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  DateTime _startOfWeek(DateTime date) {
    final d = _dateOnly(date);

    // Monday = 1
    final difference = d.weekday - DateTime.monday;

    return d.subtract(Duration(days: difference));
  }

  DateTime _endOfWeek(DateTime date) {
    return _startOfWeek(date).add(const Duration(days: 6));
  }
  bool _isCurrentPeriod() {
    final now = DateTime.now();
    final selected = selectedDate ?? now;

    switch (Reports) {
      case 'Day':
        return _dateOnly(selected) == _dateOnly(now);

      case 'Week':
        return _startOfWeek(selected) == _startOfWeek(now);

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
      return (toYear ?? now.year) < now.year;
    }

    return !_isCurrentPeriod();
  }


  String _selectedPeriodLabel() {
    final date = selectedDate ?? DateTime.now();

    switch (Reports) {
      case 'Day':
        return DateFormat(
          'MMMM dd, yyyy',
        ).format(date);

    // case 'Week':
    //   final start = _startOfWeek(date);
    //   final end = _endOfWeek(date);
    //
    //   if (start.year == end.year &&
    //       start.month == end.month) {
    //     return '${DateFormat('MMM dd').format(start)} - '
    //         '${DateFormat('dd, yyyy').format(end)}';
    //   }
    //
    //   return '${DateFormat('MMM dd, yyyy').format(start)} - '
    //       '${DateFormat('MMM dd, yyyy').format(end)}';

      case 'Week':
        return DateFormat(
          'MMM dd, yyyy',
        ).format(date);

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
  // ------------------------------------------------------------
  // UPDATE TITLE
  // ------------------------------------------------------------

  void _updateReportTitle() {
    switch (Reports) {
      case 'Day':
        currentTitle = 'Daily Blood oxygen Average';
        break;

      case 'Week':
        currentTitle = 'Weekly Blood oxygen Average';
        break;

      case 'Month':
        currentTitle = 'Monthly Blood oxygen Average';
        break;

      case 'Year':
        currentTitle = 'Yearly Blood oxygen Average';
        break;

      case 'Multi-Year':
        currentTitle = 'Multi-Year Blood oxygen Average';
        break;
    }
  }

  Future<void> _navigatePeriod(int direction) async {
    final now = DateTime.now();

    // ============================================================
    // MULTI-YEAR
    // ============================================================

    if (Reports == 'Multi-Year') {
      final currentYear = toYear ?? now.year;
      final newYear = currentYear + direction;

      // Never allow future year
      if (newYear > now.year) {
        return;
      }

      // Minimum supported year
      if (newYear < 1960) {
        return;
      }

      setState(() {
        toYear = newYear;
        Upto = newYear.toString();
        yearPickerLabel = newYear.toString();
        mainDate = yearPickerLabel;
      });

      await MultiYear_Chart();
      return;
    }

    // ============================================================
    // NORMAL PERIODS
    // ============================================================

    final currentDate = selectedDate ?? now;

    DateTime newDate;

    switch (Reports) {
    // ----------------------------------------------------------
    // DAY
    // ----------------------------------------------------------

      case 'Day':
        newDate = currentDate.add(
          Duration(days: direction),
        );
        break;

    // ----------------------------------------------------------
    // WEEK
    // ----------------------------------------------------------

      case 'Week':
        newDate = currentDate.add(
          Duration(days: direction * 7),
        );
        break;

    // ----------------------------------------------------------
    // MONTH
    // ----------------------------------------------------------

      case 'Month':
        newDate = DateTime(
          currentDate.year,
          currentDate.month + direction,
          1,
        );
        break;

    // ----------------------------------------------------------
    // YEAR
    // ----------------------------------------------------------

      case 'Year':
        newDate = DateTime(
          currentDate.year + direction,
          1,
          1,
        );
        break;

      default:
        return;
    }

    // ============================================================
    // PREVENT FUTURE NAVIGATION
    // ============================================================

    if (direction > 0) {
      switch (Reports) {
        case 'Day':
          if (_dateOnly(newDate).isAfter(
            _dateOnly(now),
          )) {
            return;
          }
          break;

        case 'Week':
          if (_startOfWeek(newDate).isAfter(
            _startOfWeek(now),
          )) {
            return;
          }
          break;

        case 'Month':
          final currentMonth = DateTime(
            now.year,
            now.month,
            1,
          );

          final requestedMonth = DateTime(
            newDate.year,
            newDate.month,
            1,
          );

          if (requestedMonth.isAfter(
            currentMonth,
          )) {
            return;
          }
          break;

        case 'Year':
          if (newDate.year > now.year) {
            return;
          }
          break;
      }
    }

    // ============================================================
    // UPDATE SELECTED PERIOD
    // ============================================================

    setState(() {
      selectedDate = newDate;
      mainDate = _selectedPeriodLabel();
      _updateReportTitle();
    });

    // ============================================================
    // LOAD NEW CHART DATA
    // ============================================================

    await _loadCurrentReport();
  }
  // ------------------------------------------------------------
  // LOAD CURRENT REPORT
  // ------------------------------------------------------------

  Future<void> _loadCurrentReport() async {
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

  // ------------------------------------------------------------
  // DAY CHART
  // ------------------------------------------------------------

  Future<void> Day_Chart() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    final prefs = await SharedPreferences.getInstance();
    final user_id = prefs.getString('user_id') ?? "";

    try {
      final result = await _spo2controller.fetchDayChart(
        userId: user_id,
        date: DateFormat('yyyy-MM-dd').format(
          selectedDate ?? DateTime.now(),
        ),
        type: 'daily',
      );

      final String? recentRaw =
      result['recentDatetime'];

      final String rawDate =
      (recentRaw != null && recentRaw.trim().isNotEmpty)
          ? recentRaw
          : result['mainDate']?.toString() ?? '';

      final String formattedDate =
      rawDate.isNotEmpty ? formatDateTime(rawDate) : '';

      final double rawSpo2 =
          double.tryParse(
            result['recentSpo2'].toString(),
          ) ??
              0;

      final double finalSpo2 =
      rawSpo2 > 100 ? rawSpo2 / 10 : rawSpo2;

      if (mounted) {
        setState(() {
          //mainDate = formattedDate;
          targetNormal = result['targetNormal'];
          targetHigh = result['targetHigh'];
          recentSpo2 = finalSpo2.toInt();
          chartData1 = result['chartData'] ?? [];
          chartData = result['reversetable'] ?? [];
          hasdata=result["has_data"];
          nodatamessage=result["no_data_message"];
        });
        // Show tooltip automatically
        _showAutomaticTooltip();
      }
    } catch (e) {
      print('Error fetching SPO2 day data: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ------------------------------------------------------------
  // WEEK CHART
  // ------------------------------------------------------------

  Future<void> Week_Chart() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    final prefs = await SharedPreferences.getInstance();
    final user_id = prefs.getString('user_id') ?? "";

    try {
      final result = await _spo2controller.Week_Chart(
        userId: user_id,
        date: DateFormat('yyyy-MM-dd').format(
          selectedDate ?? DateTime.now(),
        ),
      );

      final String? recentRaw =
      result['recent_datetime'];

      final String rawDate =
      (recentRaw != null && recentRaw.trim().isNotEmpty)
          ? recentRaw
          : result['mainDate']?.toString() ?? '';

      final String formattedDate =
      rawDate.isNotEmpty ? formatDateTime(rawDate) : '';

      final double rawSpo2 =
          double.tryParse(
            result['weekspo2'].toString(),
          ) ??
              0;

      final double finalSpo2 =
      rawSpo2 > 100 ? rawSpo2 / 10 : rawSpo2;

      if (mounted) {
        setState(() {
          // mainDate = formattedDate;
          targetNormal = result['target_spo2_normal'];
          targetHigh = result['target_spo2_high'];
          recentSpo2 = finalSpo2.toInt();
          chartData1 = result['chartData'] ?? [];
          chartData = result['reversetable'] ?? [];
          //chartData = result['chartData'] ?? [];
          hasdata=result["has_data"];
          nodatamessage=result["no_data_message"];
        });
        // Show tooltip automatically
        _showAutomaticTooltip();
      }
    } catch (e) {
      print('Error fetching Weekly SPO2 data: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ------------------------------------------------------------
  // MONTH CHART
  // ------------------------------------------------------------

  Future<void> Month_Chart() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    final prefs = await SharedPreferences.getInstance();
    final user_id = prefs.getString('user_id') ?? "";

    try {
      final result = await _spo2controller.Month_Chart(
        userId: user_id,
        date: DateFormat('yyyy-MM').format(
          selectedDate ?? DateTime.now(),
        ),
      );

      final String? recentRaw =
      result['recent_datetime'];

      final String rawDate =
      (recentRaw != null && recentRaw.trim().isNotEmpty)
          ? recentRaw
          : result['mainDate']?.toString() ?? '';

      final String formattedDate =
      rawDate.isNotEmpty ? formatDateTime(rawDate) : '';

      final double rawSpo2 =
          double.tryParse(
            result['weekspo2'].toString(),
          ) ??
              0;

      final double finalSpo2 =
      rawSpo2 > 100 ? rawSpo2 / 10 : rawSpo2;

      if (mounted) {
        setState(() {
          // mainDate = formattedDate;
          targetNormal = result['target_spo2_normal'];
          targetHigh = result['target_spo2_high'];
          recentSpo2 = finalSpo2.toInt();
          chartData1 = result['chartData'] ?? [];
          chartData = result['reversetable'] ?? [];
          hasdata=result["has_data"];
          nodatamessage=result["no_data_message"];
        });
        // Show tooltip automatically
        _showAutomaticTooltip();
      }
    } catch (e) {
      print('Error fetching Monthly SPO2 data: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ------------------------------------------------------------
  // YEAR CHART
  // ------------------------------------------------------------

  Future<void> Year_Chart() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    final prefs = await SharedPreferences.getInstance();
    final user_id = prefs.getString('user_id') ?? "";

    try {
      final result = await _spo2controller.Year_Chart(
        userId: user_id,
        date: DateFormat('yyyy-MM').format(
          selectedDate ?? DateTime.now(),
        ),
      );

      final String? recentRaw =
      result['recent_datetime'];

      final String rawDate =
      (recentRaw != null && recentRaw.trim().isNotEmpty)
          ? recentRaw
          : result['mainDate']?.toString() ?? '';

      final String formattedDate =
      rawDate.isNotEmpty ? formatDateTime(rawDate) : '';

      final double rawSpo2 =
          double.tryParse(
            result['weekspo2'].toString(),
          ) ??
              0;

      final double finalSpo2 =
      rawSpo2 > 100 ? rawSpo2 / 10 : rawSpo2;

      if (mounted) {
        setState(() {
          //mainDate = formattedDate;
          targetNormal = result['target_spo2_normal'];
          targetHigh = result['target_spo2_high'];
          recentSpo2 = finalSpo2.toInt();
          chartData1 = result['chartData'] ?? [];
          chartData = result['reversetable'] ?? [];
          hasdata=result["has_data"];
          nodatamessage=result["no_data_message"];
        });
        // Show tooltip automatically
        _showAutomaticTooltip();
      }
    } catch (e) {
      print('Error fetching yearly SPO2 data: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ------------------------------------------------------------
  // MULTI YEAR
  // ------------------------------------------------------------

  Future<void> MultiYear_Chart() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    final prefs = await SharedPreferences.getInstance();
    final user_id = prefs.getString('user_id') ?? "";

    try {
      final result = await _spo2controller.MultiYear_Chart(
        user_id,
        toYear!,
      );

      final String? recentRaw =
      result['recent_datetime'];

      final String rawDate =
      (recentRaw != null && recentRaw.trim().isNotEmpty)
          ? recentRaw
          : result['mainDate']?.toString() ?? '';

      final String formattedDate =
      rawDate.isNotEmpty ? formatDateTime(rawDate) : '';

      final double rawSpo2 =
          double.tryParse(
            result['weekspo2'].toString(),
          ) ??
              0;

      final double finalSpo2 =
      rawSpo2 > 100 ? rawSpo2 / 10 : rawSpo2;

      if (mounted) {
        setState(() {
          //mainDate = formattedDate;
          targetNormal = result['target_spo2_normal'];
          targetHigh = result['target_spo2_high'];
          recentSpo2 = finalSpo2.toInt();
          chartData1 = result['chartData'] ?? [];
          chartData = result['reversetable'] ?? [];
          hasdata=result["has_data"];
          nodatamessage=result["no_data_message"];
        });
        // Show tooltip automatically
        _showAutomaticTooltip();
      }
    } catch (e) {
      print('Error fetching Multiyear SPO2 data: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
  // ------------------------------------------------------------
  // POSSESSIVE
  // ------------------------------------------------------------
  Future<void> _openPeriodPicker() async {
    // ============================================================
    // MULTI-YEAR
    // ============================================================

    if (Reports == 'Multi-Year') {
      final picked =
      await DatePicker.showSimpleDatePicker(
        context,
        initialDate: toYear != null
            ? DateTime(toYear!)
            : DateTime.now(),
        firstDate: DateTime(1960),
        lastDate: DateTime.now(),
        dateFormat: "yyyy",
        locale: DateTimePickerLocale.en_us,
        looping: false,
        titleText: 'Select End Year',
      );

      if (picked == null) {
        return;
      }

      setState(() {
        toYear = picked.year;
        Upto = picked.year.toString();
        yearPickerLabel = picked.year.toString();
        mainDate = yearPickerLabel;
      });

      await MultiYear_Chart();
      return;
    }

    // ============================================================
    // DATE FORMAT
    // ============================================================

    String dateFormatString;

    switch (Reports) {
      case 'Day':
      case 'Week':
        dateFormatString = "MMMM dd, yyyy";
        break;

      case 'Month':
        dateFormatString = "MMMM-yyyy";
        break;

      case 'Year':
        dateFormatString = "MMMM-yyyy";
        break;

      default:
        dateFormatString = "MMMM dd, yyyy";
    }

    final datePicked =
    await DatePicker.showSimpleDatePicker(
      context,
      initialDate:
      selectedDate ?? DateTime.now(),
      firstDate: DateTime(1960),
      lastDate: DateTime.now(),
      dateFormat: dateFormatString,
      locale: DateTimePickerLocale.en_us,
      looping: false,
    );

    if (datePicked == null) {
      return;
    }

    // ============================================================
    // NORMALIZE SELECTED DATE
    // ============================================================

    DateTime normalizedDate;

    switch (Reports) {
      case 'Day':
        normalizedDate = DateTime(
          datePicked.year,
          datePicked.month,
          datePicked.day,
        );
        break;

      case 'Week':
      // Keep the picked date so the API can determine
      // the corresponding week.
        normalizedDate = DateTime(
          datePicked.year,
          datePicked.month,
          datePicked.day,
        );
        break;

      case 'Month':
        normalizedDate = DateTime(
          datePicked.year,
          datePicked.month,
          1,
        );
        break;

      case 'Year':
        normalizedDate = DateTime(
          datePicked.year,
          datePicked.month,
          1,
          1,
        );
        break;

      default:
        normalizedDate = datePicked;
    }

    setState(() {
      selectedDate = normalizedDate;
      mainDate = _selectedPeriodLabel();
      _updateReportTitle();
    });

    await _loadCurrentReport();
  }
  String makePossessive(String? name) {
    if (name == null || name.trim().isEmpty) return '';

    name = name.trim();

    if (name.endsWith('s') || name.endsWith('S')) {
      return "$name'";
    } else {
      return "$name's";
    }
  }

  // ------------------------------------------------------------
  // INIT STATE
  // ------------------------------------------------------------

  @override
  // void initState() {
  //   super.initState();
  //
  //   loadUsername();
  //
  //   selectedDate = DateTime.now();
  //
  //   mainDate = DateFormat(
  //     'MMMM dd, yyyy',
  //   ).format(DateTime.now());
  //   mainDate1 = DateFormat(
  //     'MMMM dd, yyyy',
  //   ).format(DateTime.now());
  //   _controller = AnimationController(
  //     vsync: this,
  //     duration: const Duration(milliseconds: 500),
  //   )..repeat(reverse: true);
  //
  //   _opacityAnimation = Tween(
  //     begin: 1.0,
  //     end: 0.5,
  //   ).animate(_controller);
  //
  //   _tooltipBehavior = TooltipBehavior(
  //     enable: true,
  //     activationMode: ActivationMode.singleTap,
  //   );
  //
  //   Day_Chart();
  // }
  @override
  void initState() {
    super.initState();

    loadUsername();

    selectedDate = DateTime.now();

    mainDate = DateFormat(
      'MMMM dd, yyyy',
    ).format(DateTime.now());

    mainDate1 = DateFormat(
      'MMMM dd, yyyy',
    ).format(DateTime.now());

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);

    _opacityAnimation = Tween(
      begin: 1.0,
      end: 0.5,
    ).animate(_controller);

    _tooltipBehavior = TooltipBehavior(
      enable: true,
      activationMode: ActivationMode.singleTap,
      shouldAlwaysShow: false,
      textStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
      format: 'point.x : point.y %',
    );

    Day_Chart();
  }
  // ------------------------------------------------------------
  // DISPOSE
  // ------------------------------------------------------------

  @override
  void dispose() {
    _tooltipTimer?.cancel();

    _controller.dispose();
    syscontroller.dispose();
    diacontroller.dispose();
    super.dispose();
  }
// ------------------------------------------------------------
// AUTOMATIC TOOLTIP
// ------------------------------------------------------------

  void _showAutomaticTooltip() {
    // Cancel previous tooltip timer
    _tooltipTimer?.cancel();

    if (!mounted) {
      return;
    }

    // No chart data
    if (chartData1.isEmpty) {
      return;
    }

    // Find first valid SpO2 value
    final int validIndex = chartData1.indexWhere(
          (data) => data.spo2 > 0,
    );

    // No valid SpO2 data
    if (validIndex == -1) {
      return;
    }

    // Wait until chart is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      // Show tooltip automatically
      _tooltipBehavior.showByIndex(
        0,
        validIndex,
      );

      // Keep tooltip visible for 5 seconds
      _tooltipTimer = Timer(
        const Duration(seconds: 3),
            () {
          if (!mounted) {
            return;
          }

          _tooltipBehavior.hide();

          _tooltipTimer = null;
        },
      );
    });
  }
  // ------------------------------------------------------------
  // PERIOD PICKER
  // ------------------------------------------------------------


  // ------------------------------------------------------------
  // REPORT TAB
  // ------------------------------------------------------------

  Future<void> _changeReport(String report) async {
    setState(() {
      Reports = report;

      if (report == 'Day') {
        currentTitle = 'Daily Blood oxygen Average';
      } else if (report == 'Week') {
        currentTitle = 'Weekly Blood oxygen Average';
      } else if (report == 'Month') {
        currentTitle = 'Monthly Blood oxygen Average';
      } else if (report == 'Year') {
        currentTitle = 'Yearly Blood oxygen Average';
      } else if (report == 'Multi-Year') {
        currentTitle = 'Multi-Year Blood oxygen Average';
      }

      mainDate = _selectedPeriodLabel();
    });

    await _loadCurrentReport();
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;



    return WillPopScope(
      onWillPop: () async {
        if (_advancedDrawerController.value.visible) {
          _advancedDrawerController.hideDrawer();
          return false;
        }

        return true;
      },
      child: AdvancedDrawer(
        controller: _advancedDrawerController,
        backdropColor: Colors.grey.shade100,

        drawer: NavMenu(
          name: widget.name,
          email: widget.email,
          profile: widget.profile,
          noti_count: widget.noti_count,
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

          // ------------------------------------------------------
          // BODY
          // ------------------------------------------------------

          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),

                  Text(
                    AppText.blood_oxygen,
                    textAlign: TextAlign.center,
                    style: Apptextstyle.s18wbap.copyWith(color: AppColors.White),
                  ),

                  const SizedBox(height: 10),

                  // ------------------------------------------------
                  // REPORT TABS
                  // ------------------------------------------------

                  Padding(
                    padding:
                    const EdgeInsets.symmetric(
                      horizontal: 10,
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),

                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: () =>
                                  _changeReport('Day'),
                              child: Text(
                                AppText.day,
                                style: Reports == 'Day'
                                    ? Apptextstyle.s16wncR
                                    : Apptextstyle.s16wncG,
                              ),
                            ),

                            const SizedBox(width: 20),

                            GestureDetector(
                              onTap: () =>
                                  _changeReport('Week'),
                              child: Text(
                                AppText.week,
                                style: Reports == 'Week'
                                    ? Apptextstyle.s16wncR
                                    : Apptextstyle.s16wncG,
                              ),
                            ),

                            const SizedBox(width: 20),

                            GestureDetector(
                              onTap: () =>
                                  _changeReport('Month'),
                              child: Text(
                                AppText.month,
                                style: Reports == 'Month'
                                    ? Apptextstyle.s16wncR
                                    : Apptextstyle.s16wncG,
                              ),
                            ),

                            const SizedBox(width: 20),

                            GestureDetector(
                              onTap: () =>
                                  _changeReport('Year'),
                              child: Text(
                                AppText.year,
                                style: Reports == 'Year'
                                    ? Apptextstyle.s16wncR
                                    : Apptextstyle.s16wncG,
                              ),
                            ),

                            const SizedBox(width: 20),

                            GestureDetector(
                              onTap: () async {
                                final now =
                                DateTime.now();

                                setState(() {
                                  Reports = 'Multi-Year';
                                  currentTitle =
                                  'Multi-Year Blood oxygen Average';
                                  toYear = now.year;
                                  yearPickerLabel =
                                      now.year.toString();
                                });

                                await MultiYear_Chart();
                              },
                              child: Text(
                                AppText.multiyear,
                                style:
                                Reports == 'Multi-Year'
                                    ? Apptextstyle.s16wncR
                                    : Apptextstyle.s16wncG,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // ------------------------------------------------
                        // DATE PICKER
                        // ------------------------------------------------
                        Row( mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [ // LEFT
                            GestureDetector(
                              onTap: isLoading
                                  ? null
                                  : () async {
                                await _navigatePeriod(-1);
                              },
                              child: const Icon( Icons.chevron_left, size: 34,
                                color: Colors.black, ), ), const SizedBox(width: 15),
                            // DATE PICKER
                            GestureDetector( onTap: isLoading ? null : _openPeriodPicker, child: Container( decoration: BoxDecoration( color: AppColors.othersT, borderRadius: BorderRadius.circular(8), ), padding: const EdgeInsets.symmetric( horizontal: 14, vertical: 9, ), child: Row( mainAxisSize: MainAxisSize.min, children: [ Text( _selectedPeriodLabel(), style: const TextStyle( color: Colors.white, fontWeight: FontWeight.bold, ), ), const SizedBox(width: 4), const Icon( Icons.arrow_drop_down, color: Colors.white, ), ], ), ), ), const SizedBox(width: 15), // RIGHT//

                            GestureDetector(
                              onTap: (!_isCurrentPeriod() && !isLoading)
                                  ? () async {
                                await _navigatePeriod(1);
                              }
                                  : null,
                              child: Icon(
                                Icons.chevron_right,
                                size: 34,
                                color: _isCurrentPeriod()
                                    ? Colors.grey
                                    : Colors.black,
                              ),
                            ),

                          ], )


                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ------------------------------------------------
                  // CHART + NAVIGATION ARROWS
                  // ------------------------------------------------

                  if (isLoading)
                    Shimmer.fromColors(
                      baseColor: Colors.grey[300]!,
                      highlightColor: Colors.grey[100]!,
                      child: Container(
                        width: double.infinity,
                        height:
                        MediaQuery.of(context)
                            .size
                            .height *
                            0.40,
                        color: Colors.white,
                      ),
                    )
                  else
                    _buildNavigableChart(context),

                  const SizedBox(height: 30),

                  // ------------------------------------------------
                  // LEGEND
                  // ------------------------------------------------

                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                          right: 10,
                          left: 20,
                        ),
                        child: Container(
                          padding:
                          const EdgeInsets.all(8),
                          width: size.width * 0.95,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                            BorderRadius.circular(5),
                            border: Border.all(
                              color:
                              Colors.grey.shade500,
                              width: 1.0,
                            ),
                          ),
                          child: Column(
                            children: [
                              _buildLegendspo2(
                                context,
                                AppColors.spo2_n1,
                                AppColors.spo2_n2,
                                AppText.spo2_n,
                                AppText.spo2_np,
                              ),

                              const SizedBox(height: 5),

                              _buildLegendspo2(
                                context,
                                AppColors.spo2_h1,
                                AppColors.spo2_h2,
                                AppText.spo2_h,
                                AppText.spo2_mp,
                              ),

                              const SizedBox(height: 5),

                              _buildLegendspo2(
                                context,
                                AppColors.spo2_l1,
                                AppColors.spo2_l2,
                                AppText.spo2_l,
                                AppText.spo2_lp,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ------------------------------------------------
                      // LEGEND INFO
                      // ------------------------------------------------

                      AnimatedSize(
                        duration:
                        const Duration(milliseconds: 300),
                        child: AnimatedOpacity(
                          opacity:
                          _isTextVisibleblue ? 1.0 : 0.0,
                          duration:
                          const Duration(milliseconds: 300),
                          child: _isTextVisibleblue
                              ? Padding(
                            padding:
                            const EdgeInsets.all(
                                10),
                            child: Text(
                              AppText.spo2normal_info,
                              style:
                              Apptextstyle.s12wncB,
                            ),
                          )
                              : const SizedBox.shrink(),
                        ),
                      ),

                      AnimatedSize(
                        duration:
                        const Duration(milliseconds: 300),
                        child: AnimatedOpacity(
                          opacity:
                          _isTextVisibleorange ? 1.0 : 0.0,
                          duration:
                          const Duration(milliseconds: 300),
                          child: _isTextVisibleorange
                              ? Padding(
                            padding:
                            const EdgeInsets.all(
                                10),
                            child: Text(
                              AppText.sp02_concern,
                              style:
                              Apptextstyle.s12wncB,
                            ),
                          )
                              : const SizedBox.shrink(),
                        ),
                      ),

                      AnimatedSize(
                        duration:
                        const Duration(milliseconds: 300),
                        child: AnimatedOpacity(
                          opacity:
                          _isTextVisiblegreen ? 1.0 : 0.0,
                          duration:
                          const Duration(milliseconds: 300),
                          child: _isTextVisiblegreen
                              ? Padding(
                            padding:
                            const EdgeInsets.all(
                                10),
                            child: Text(
                              AppText.sp02_low,
                              style:
                              Apptextstyle.s12wncB,
                            ),
                          )
                              : const SizedBox.shrink(),
                        ),
                      ),
                    ],
                  ),

                  // ------------------------------------------------
                  // MOST RECENT SPO2
                  // ------------------------------------------------

                  recentSpo2 == null
                      ? Padding(
                    padding:
                    const EdgeInsets.fromLTRB(
                      30,
                      10,
                      20,
                      10,
                    ),
                    child: Shimmer.fromColors(
                      baseColor:
                      Colors.grey[300]!,
                      highlightColor:
                      Colors.grey[100]!,
                      child: Container(
                        width: double.infinity,
                        height: 75,
                        color: Colors.white,
                      ),
                    ),
                  )
                      : _buildRecentSpo2Card(),

                  const SizedBox(height: 20),

                  // ------------------------------------------------
                  // DATA TABLE
                  // ------------------------------------------------

                  isLoading
                      ? Center(
                    child: Image.asset(
                      Appimages.applogo,
                      height:
                      size.height * 0.07,
                      fit: BoxFit.contain,
                    ),
                  )
                      : _buildDataTable(),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // NAVIGABLE CHART
  // ------------------------------------------------------------
  Widget _buildNavigableChart(
      BuildContext context) {
    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.center,
      children: [

        // ========================================================
        // LEFT ARROW
        // ========================================================

        // SizedBox(
        //   width: 45,
        //   child: IconButton(
        //     tooltip:
        //     'Previous ${Reports.toLowerCase()}',
        //     onPressed: isLoading
        //         ? null
        //         : () async {
        //       await _navigatePeriod(-1);
        //     },
        //     icon: const Icon(
        //       Icons.arrow_back_ios,
        //       size: 22,
        //     ),
        //   ),
        // ),

        // ========================================================
        // CHART
        // ========================================================

        Expanded(
          child: _buildChartForCurrentReport(
            context,
          ),
        ),

        // ========================================================
        // RIGHT ARROW
        // ========================================================

        // SizedBox(
        //   width: 45,
        //   child: _canGoNext
        //       ? IconButton(
        //     tooltip:
        //     'Next ${Reports.toLowerCase()}',
        //     onPressed: isLoading
        //         ? null
        //         : () async {
        //       await _navigatePeriod(1);
        //     },
        //     icon: const Icon(
        //       Icons.arrow_forward_ios,
        //       size: 22,
        //     ),
        //   )
        //       : const SizedBox.shrink(),
        // ),
      ],
    );
  }
  // Widget _buildNavigableChart(
  //     BuildContext context) {
  //   return Row(
  //     crossAxisAlignment: CrossAxisAlignment.center,
  //     children: [
  //       // LEFT ARROW
  //       SizedBox(
  //         width: 45,
  //         child: IconButton(
  //           tooltip: 'Previous ${Reports.toLowerCase()}',
  //           onPressed: () {
  //             _navigatePeriod(-1);
  //           },
  //           icon: const Icon(
  //             Icons.arrow_back_ios,
  //             size: 22,
  //           ),
  //         ),
  //       ),
  //
  //       // CHART
  //       Expanded(
  //         child: _buildChartForCurrentReport(context),
  //       ),
  //
  //       // RIGHT ARROW
  //       SizedBox(
  //         width: 45,
  //         child: _canGoNext
  //             ? IconButton(
  //           tooltip:
  //           'Next ${Reports.toLowerCase()}',
  //           onPressed: () {
  //             _navigatePeriod(1);
  //           },
  //           icon: const Icon(
  //             Icons.arrow_forward_ios,
  //             size: 22,
  //           ),
  //         )
  //             : const SizedBox.shrink(),
  //       ),
  //     ],
  //   );
  // }

  // ------------------------------------------------------------
  // SELECT CHART
  // ------------------------------------------------------------
  Widget _buildChartForCurrentReport(
      BuildContext context,
      ) {
    // ==========================================================
    // DAY
    // ==========================================================

    if (Reports == 'Day') {
      print("========== DAY GRAPH ==========");
      print(
        "chartData1 length: ${chartData1.length}",
      );
      print(
        "chartData length: ${chartData.length}",
      );
      print("hasdata: $hasdata");

      for (final item in chartData1) {
        print(
          "DAY chartData1 -> "
              "${item.day} : ${item.spo2}",
        );
      }

      for (final item in chartData) {
        print(
          "DAY chartData -> "
              "${item.day} : ${item.spo2}",
        );
      }

      print("===============================");

      return buildBloodOxygenChart(
        context: context,
        chartData: chartData1,
        targetspo2noraml:
        targetNormal?.toInt() ?? 91,
        targetspo2high:
        targetHigh?.toInt() ?? 95,
        isMonth: false,
        Xaxistitle: 'Time of Day',
        title: 'Blood Oxygen for this Day',
        xValueMapper:
            (BloodOxygenData d, _) => d.day,
        hasdata: hasdata ?? 'false',
        nodatamessage: nodatamessage,
        tooltipBehavior: _tooltipBehavior,
      );
    }

    // ==========================================================
    // WEEK
    // ==========================================================

    if (Reports == 'Week') {
      return buildBloodOxygenChart(
        context: context,
        chartData: chartData1,
        targetspo2noraml:
        targetNormal?.toInt() ?? 91,
        targetspo2high:
        targetHigh?.toInt() ?? 95,
        title: 'Avg Daily Blood Oxygen',
        isMonth: false,
        Xaxistitle: 'Days',
        xValueMapper:
            (BloodOxygenData d, _) => d.day,
        hasdata: hasdata ?? 'false',
        nodatamessage: nodatamessage,
        tooltipBehavior: _tooltipBehavior,
      );
    }

    // ==========================================================
    // MONTH
    // ==========================================================

    if (Reports == 'Month') {
      return buildBloodOxygenChart(
        context: context,
        chartData: chartData1,
        targetspo2noraml:
        targetNormal?.toInt() ?? 91,
        targetspo2high:
        targetHigh?.toInt() ?? 95,
        title: 'Avg Weekly Blood Oxygen',
        isMonth: false,
        Xaxistitle: 'Weeks',
        xValueMapper:
            (BloodOxygenData d, _) => d.months,
        hasdata: hasdata ?? 'false',
        nodatamessage: nodatamessage,
        tooltipBehavior: _tooltipBehavior,
      );
    }

    // ==========================================================
    // YEAR
    // ==========================================================

    if (Reports == 'Year') {
      return buildBloodOxygenChart(
        context: context,
        chartData: chartData1,
        targetspo2noraml:
        targetNormal?.toInt() ?? 91,
        targetspo2high:
        targetHigh?.toInt() ?? 95,
        title: 'Avg Monthly Blood Oxygen',
        isMonth: true,
        Xaxistitle: 'Months',
        xValueMapper:
            (BloodOxygenData d, _) => d.months,
        hasdata: hasdata ?? 'false',
        nodatamessage: nodatamessage,
        tooltipBehavior: _tooltipBehavior,
      );
    }

    // ==========================================================
    // MULTI YEAR
    // ==========================================================

    return buildBloodOxygenChart(
      context: context,
      chartData: chartData1,
      targetspo2noraml:
      targetNormal?.toInt() ?? 91,
      targetspo2high:
      targetHigh?.toInt() ?? 95,
      title: 'Avg Yearly Blood Oxygen',
      isMonth: false,
      Xaxistitle: 'Years',
      xValueMapper:
          (BloodOxygenData d, _) => d.Year,
      hasdata: hasdata ?? 'false',
      nodatamessage: nodatamessage,
      tooltipBehavior: _tooltipBehavior,
    );
  }
  // Widget _buildChartForCurrentReport(
  //     BuildContext context) {
  //   if (Reports == 'Day') {
  //     print("========== DAY GRAPH ==========");
  //     print("chartData1 length: ${chartData1.length}");
  //     print("chartData length: ${chartData.length}");
  //     print("hasdata: $hasdata");
  //
  //     for (final item in chartData1) {
  //       print("DAY chartData1 -> ${item.day} : ${item.spo2}");
  //     }
  //
  //     for (final item in chartData) {
  //       print("DAY chartData -> ${item.day} : ${item.spo2}");
  //     }
  //
  //     print("===============================");
  //     return buildBloodOxygenChart(
  //       context: context,
  //       chartData: chartData1,
  //       targetspo2noraml:
  //       targetNormal?.toInt() ?? 91,
  //       targetspo2high:
  //       targetHigh?.toInt() ?? 95,
  //       isMonth: false,
  //       Xaxistitle: 'Time of Day',
  //       title: 'Blood Oxygen for this Day',
  //       xValueMapper:
  //           (BloodOxygenData d, _) => d.day,
  //       hasdata: hasdata!,
  //       nodatamessage: nodatamessage,
  //     );
  //   }
  //
  //   if (Reports == 'Week') {
  //     return buildBloodOxygenChart(
  //       context: context,
  //       chartData: chartData1,
  //       targetspo2noraml:
  //       targetNormal?.toInt() ?? 91,
  //       targetspo2high:
  //       targetHigh?.toInt() ?? 95,
  //       title: 'Avg Daily Blood Oxygen',
  //       isMonth: false,
  //       Xaxistitle: 'Days',
  //       xValueMapper:
  //           (BloodOxygenData d, _) => d.day,   hasdata: hasdata!,
  //       nodatamessage: nodatamessage,
  //     );
  //   }
  //
  //   if (Reports == 'Month') {
  //     return buildBloodOxygenChart(
  //       context: context,
  //       chartData: chartData1,
  //       targetspo2noraml:
  //       targetNormal?.toInt() ?? 91,
  //       targetspo2high:
  //       targetHigh?.toInt() ?? 95,
  //       title: 'Avg Weekly Blood Oxygen',
  //       isMonth: false,
  //       Xaxistitle: 'Weeks',
  //       xValueMapper:
  //           (BloodOxygenData d, _) => d.months,   hasdata: hasdata!,
  //       nodatamessage: nodatamessage,
  //     );
  //   }
  //
  //   if (Reports == 'Year') {
  //     return buildBloodOxygenChart(
  //       context: context,
  //       chartData: chartData1,
  //       targetspo2noraml:
  //       targetNormal?.toInt() ?? 91,
  //       targetspo2high:
  //       targetHigh?.toInt() ?? 95,
  //       title: 'Avg Monthly Blood Oxygen',
  //       isMonth: true,
  //       Xaxistitle: 'Months',
  //       xValueMapper:
  //           (BloodOxygenData d, _) => d.months,   hasdata: hasdata!,
  //       nodatamessage: nodatamessage,
  //     );
  //   }
  //
  //   return buildBloodOxygenChart(
  //     context: context,
  //     chartData: chartData1,
  //     targetspo2noraml:
  //     targetNormal?.toInt() ?? 91,
  //     targetspo2high:
  //     targetHigh?.toInt() ?? 95,
  //     title: 'Avg Yearly Blood Oxygen',
  //     isMonth: false,
  //     Xaxistitle: 'Years',
  //     xValueMapper:
  //         (BloodOxygenData d, _) => d.Year,   hasdata: hasdata!,
  //     nodatamessage: nodatamessage,
  //   );
  // }

  // ------------------------------------------------------------
  // RECENT SPO2 CARD
  // ------------------------------------------------------------

  Widget _buildRecentSpo2Card() {
    return Padding(
      padding: const EdgeInsets.only(
        right: 10,
        left: 20,
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              0,
              20,
              0,
              25,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                BorderRadius.circular(5),
                border: Border.all(
                  color: Colors.grey.shade500,
                  width: 1.0,
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),

                  Padding(
                    padding:
                    const EdgeInsets.symmetric(
                      horizontal: 5,
                    ),
                    child: Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(width: 5),

                        Row(
                          children: [
                            Text(
                              AppText.mostrecent,
                              style:
                              Apptextstyle.s13wbcB,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              mainDate1 ?? '',
                              style:
                              Apptextstyle.s14wbcB,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding:
                        const EdgeInsets.only(
                          left: 17,
                        ),
                        child: Text(
                          AppText.b_oxygen,
                          style:
                          Apptextstyle.s12wncB,
                        ),
                      ),

                      Padding(
                        padding:
                        const EdgeInsets.only(
                          right: 10,
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding:
                              const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColors
                                      .Heartrate_color,
                                  width: 1,
                                ),
                                borderRadius:
                                BorderRadius.circular(
                                  5,
                                ),
                              ),
                              child: Text(
                                '$recentSpo2%',
                                style:
                                Apptextstyle.s12wbcR,
                              ),
                            ),

                            const SizedBox(width: 15),

                            GestureDetector(
                              onTap:
                              _toggletextinfo,
                              child: Icon(
                                Icons
                                    .info_outline_rounded,
                                color: is_heart_rate
                                    ? AppColors
                                    .Heartrate_color
                                    : AppColors
                                    .info_changing,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  AnimatedSize(
                    duration:
                    const Duration(milliseconds: 300),
                    child: AnimatedOpacity(
                      opacity:
                      is_heart_rate ? 1.0 : 0.0,
                      duration:
                      const Duration(milliseconds: 300),
                      child: is_heart_rate
                          ? Padding(
                        padding:
                        const EdgeInsets.all(
                            10),
                        child: Text(
                          AppText.spo2_info,
                          style:
                          const TextStyle(
                            fontSize: 12,
                          ),
                          textAlign:
                          TextAlign.left,
                        ),
                      )
                          : const SizedBox.shrink(),
                    ),
                  ),

                  const SizedBox(height: 15),
                ],
              ),
            ),
          ),

          Padding(
            padding:
            const EdgeInsets.only(left: 18),
            child: AnimatedBuilder(
              animation: _controller,
              builder:
                  (context, child) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Opacity(
                      opacity:
                      _opacityAnimation.value,
                      child: Container(
                        width: 45,
                        height: 45,
                        decoration:
                        BoxDecoration(
                          color: AppColors
                              .Heartrate_color,
                          shape: BoxShape.rectangle,
                        ),
                      ),
                    ),

                    Container(
                      width: 45,
                      height: 45,
                      decoration:
                      BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage(
                            Appimages.spo2_logo,
                          ),
                          fit: BoxFit.cover,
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
    );
  }

  // ------------------------------------------------------------
  // DATA TABLE
  // ------------------------------------------------------------
  Widget _buildDataTable() {
    var tableData = chartData
        .where((data) => data.spo2 > 0)
        .toList();
    // if (Reports == 'Week') {
    //   tableData = tableData.reversed.toList();
    //
    // }

    return Padding(
      padding: const EdgeInsets.only(
        right: 15,
        left: 20,
        bottom: 10,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
            color: Colors.grey.shade500,
            width: 1,
          ),
        ),
        child: Card(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
          ),
          child: Column(
            children: [
              const SizedBox(height: 15),

              Text(
                currentTitle,
                style: TextStyle(
                  color: AppColors.othersT,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 30),

              Padding(
                padding: const EdgeInsets.fromLTRB(
                  8,
                  8,
                  8,
                  0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        Reports,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.othersT,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        AppText.b_oxygen2,
                        style: Apptextstyle.s13wbcothers,
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              ListView.builder(
                shrinkWrap: true,
                physics:
                const NeverScrollableScrollPhysics(),

                // IMPORTANT:
                // Table only gets non-zero values.
                itemCount: tableData.length,

                itemBuilder: (context, index) {
                  final data = tableData[index];

                  return Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment:
                          CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                _getTableDateTextFromData(
                                  data,
                                ),
                                overflow:
                                TextOverflow.ellipsis,
                                style:
                                const TextStyle(
                                  fontSize: 12,
                                ),
                              ),
                            ),

                            Expanded(
                              child: Padding(
                                padding:
                                const EdgeInsets.only(
                                  right: 20,
                                ),
                                child: Text(
                                  '${data.spo2.toInt()}%',
                                  textAlign:
                                  TextAlign.right,
                                  style:
                                  const TextStyle(
                                    fontSize: 12,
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
    );
  }

  String _getTableDateTextFromData(
      BloodOxygenData data) {
    switch (Reports) {
      case 'Month':
        return data.months;

      case 'Year':
        return DateFormat(
          "MMM",
        ).format(data.date);

      case 'Multi-Year':
        return DateFormat(
          "yyyy",
        ).format(data.date);

      case 'Day':
        return DateFormat(
          'MMM dd, yyyy HH:mm',
        ).format(data.date);

      default:
        return data.day;
    }
  }

  // Widget _buildDataTable() {
  //   return Padding(
  //     padding: const EdgeInsets.only(
  //       right: 15,
  //       left: 20,
  //       bottom: 10,
  //     ),
  //     child: Container(
  //       decoration: BoxDecoration(
  //         color: Colors.white,
  //         borderRadius:
  //         BorderRadius.circular(5),
  //         border: Border.all(
  //           color: Colors.grey.shade500,
  //           width: 1,
  //         ),
  //       ),
  //       child: Card(
  //         color: Colors.white,
  //         elevation: 0,
  //         shape:
  //         RoundedRectangleBorder(
  //           borderRadius:
  //           BorderRadius.circular(5),
  //         ),
  //         child: Column(
  //           children: [
  //             const SizedBox(height: 15),
  //
  //             Text(
  //               currentTitle,
  //               style: TextStyle(
  //                 color: AppColors.othersT,
  //                 fontWeight:
  //                 FontWeight.bold,
  //               ),
  //             ),
  //
  //             const SizedBox(height: 30),
  //
  //             Padding(
  //               padding:
  //               const EdgeInsets.fromLTRB(
  //                 8,
  //                 8,
  //                 8,
  //                 0,
  //               ),
  //               child: Row(
  //                 children: [
  //                   Expanded(
  //                     child: Text(
  //                       Reports,
  //                       style: TextStyle(
  //                         fontWeight:
  //                         FontWeight.bold,
  //                         color:
  //                         AppColors.othersT,
  //                       ),
  //                     ),
  //                   ),
  //
  //                   Expanded(
  //                     child: Text(
  //                       AppText.b_oxygen2,
  //                       style:
  //                       Apptextstyle
  //                           .s13wbcothers,
  //                       textAlign:
  //                       TextAlign.end,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //
  //             const SizedBox(height: 10),
  //
  //             ListView.builder(
  //               shrinkWrap: true,
  //               physics:
  //               const NeverScrollableScrollPhysics(),
  //               itemCount:
  //               chartData.length,
  //               itemBuilder:
  //                   (context, index) {
  //                 return Padding(
  //                   padding:
  //                   const EdgeInsets.all(8),
  //                   child: Column(
  //                     children: [
  //                       Row(
  //                         crossAxisAlignment:
  //                         CrossAxisAlignment
  //                             .center,
  //                         children: [
  //                           Expanded(
  //                             child: Text(
  //                               _getTableDateText(
  //                                 index,
  //                               ),
  //                               overflow:
  //                               TextOverflow
  //                                   .ellipsis,
  //                               style:
  //                               const TextStyle(
  //                                 fontSize: 12,
  //                               ),
  //                             ),
  //                           ),
  //
  //                           Expanded(
  //                             child: Padding(
  //                               padding:
  //                               const EdgeInsets
  //                                   .only(
  //                                 right: 20,
  //                               ),
  //                               child: Text(
  //                                 '${chartData[index].spo2}%',
  //                                 textAlign:
  //                                 TextAlign.right,
  //                                 style:
  //                                 const TextStyle(
  //                                   fontSize: 12,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //
  //                       const Divider(),
  //                     ],
  //                   ),
  //                 );
  //               },
  //             ),
  //
  //             DisclaimerFooter(),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  String _getTableDateText(int index) {
    final data = chartData[index];

    switch (Reports) {
      case 'Month':
        return data.months;

      case 'Year':
        return DateFormat("MMMM-yyyy").format(
          data.date,
        );

      case 'Multi-Year':
        return DateFormat("yyyy").format(
          data.date,
        );

      case 'Day':
        return DateFormat(
          'MMM dd, yyyy HH:mm',
        ).format(data.date);

      default:
        return data.day;
    }
  }

  // ------------------------------------------------------------
  // LEGEND
  // ------------------------------------------------------------

  Widget _buildLegendspo2(
      BuildContext context,
      Color backgroundColor,
      Color borderColor,
      String percentage,
      String label,
      ) {
    final double width =
        MediaQuery.of(context).size.width *
            0.55;

    return Container(
      width: width,
      padding:
      const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius:
        BorderRadius.circular(5),
        border: Border.all(
          color: borderColor,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,
        children: [
          Text(
            percentage,
            style: Apptextstyle.s11wbcB,
          ),
          Text(
            label,
            style: Apptextstyle.s11wbcB,
          ),
        ],
      ),
    );
  }
}

Widget buildBloodOxygenChart({
  required String title,
  required BuildContext context,
  required List<BloodOxygenData> chartData,
  required String hasdata,
  String? nodatamessage,
  required String Function(
      BloodOxygenData,
      int,
      ) xValueMapper,
  required int targetspo2noraml,
  required int targetspo2high,
  double minY = 85,
  double maxY = 104,
  double interval = 5,
  required bool isMonth,
  required String Xaxistitle,
  required TooltipBehavior tooltipBehavior,
}) {
  final screenSize = MediaQuery.of(context).size;

  final portraitHeight =
  screenSize.height > screenSize.width
      ? screenSize.height
      : screenSize.width;

  final chartHeight = portraitHeight * 0.40;

  // ==========================================================
  // CHECK ACTUAL DATA
  // ==========================================================

  final bool hasValidData =
      hasdata.toLowerCase() == "true" &&
          chartData.any(
                (data) => data.spo2 > 0,
          );

  // ==========================================================
  // CHART
  // ==========================================================

  return Container(
    width: double.infinity,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(5),
    ),
    height: chartHeight,
    child: SfCartesianChart(
      title: ChartTitle(
        text: title,
      ),

      // ========================================================
      // NO DATA MESSAGE
      // ========================================================

      annotations: !hasValidData
          ? <CartesianChartAnnotation>[
        CartesianChartAnnotation(
          widget: SizedBox(
            width: 260,
            child: Center(
              child: Text(
                nodatamessage ??
                    'No data available',
                //textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
          ),
          coordinateUnit:
          CoordinateUnit.percentage,
          x: '60%',
          y: '45%',
          horizontalAlignment:
          ChartAlignment.center,
          verticalAlignment:
          ChartAlignment.center,
        ),
      ]
          : <CartesianChartAnnotation>[],

      plotAreaBorderWidth: 0.0,

      backgroundColor: Colors.white,

      // ========================================================
      // TOOLTIP
      // ========================================================

      tooltipBehavior: tooltipBehavior,

      // ==========================================================
      // X AXIS
      // ==========================================================

      primaryXAxis: CategoryAxis(
        title: AxisTitle(
          text: Xaxistitle,
        ),

        labelStyle: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),

        maximumLabels:
        isMonth ? 12 : 10,

        labelIntersectAction:
        AxisLabelIntersectAction.hide,

        labelPlacement:
        LabelPlacement.onTicks,

        edgeLabelPlacement: EdgeLabelPlacement.shift,

        majorTickLines:
        const MajorTickLines(
          width: 0,
        ),

        majorGridLines:
        const MajorGridLines(
          width: 0,
        ),
      ),

      // ==========================================================
      // Y AXIS
      // ==========================================================

      primaryYAxis: NumericAxis(
        opposedPosition: false,

        title: AxisTitle(
          text: 'SpO₂ (%)',
        ),

        majorGridLines:
        const MajorGridLines(
          width: 0,
        ),

        majorTickLines:
        const MajorTickLines(
          width: 0,
        ),

        minimum: minY,
        maximum: maxY,
        interval: interval,

        labelStyle: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),

        // ======================================================
        // COLOR RANGES
        // ======================================================

        plotBands: hasValidData
            ? <PlotBand>[
          PlotBand(
            isVisible: true,
            start: 95,
            end: 100,
            color:
            const Color(0xFFD1FCD1),
          ),

          PlotBand(
            isVisible: true,
            start: 91,
            end: 95,
            color:
            const Color(0xFFFAF0CC),
          ),

          PlotBand(
            isVisible: true,
            start: 0,
            end: 91,
            color:
            const Color(0xFFF6CCCC),
          ),
        ]
            : <PlotBand>[],
      ),

      // ==========================================================
      // SERIES
      // ==========================================================

      series: hasValidData
          ? <CartesianSeries>[
        LineSeries<BloodOxygenData, String>(
          name: AppText.spo2,

          dataSource: chartData,

          xValueMapper:
              (
              BloodOxygenData data,
              int index,
              ) {
            return xValueMapper(
              data,
              index,
            );
          },

          yValueMapper:
              (
              BloodOxygenData data,
              _,
              ) {
            // Do not plot zero values
            return data.spo2 > 0
                ? data.spo2
                : null;
          },

          color:
          AppColors.Heartrate_color,

          width: 2,

          markerSettings:
          const MarkerSettings(
            isVisible: true,
            height: 12,
            width: 12,
          ),

          enableTooltip: true,
        ),
      ]
          : <CartesianSeries>[],
    ),
  );
}











