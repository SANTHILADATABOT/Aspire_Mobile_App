
import 'dart:async';
import 'dart:convert';
import 'package:azpire_new/Controller/Heartrate_controller.dart';
import 'package:azpire_new/Model/Heartrate_model.dart';
import 'package:azpire_new/View/profile.dart';
import 'package:azpire_new/menu/NavMneu.dart';
import 'package:azpire_new/widgets/Appexithelper.dart';
import 'package:azpire_new/widgets/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_holo_date_picker/date_picker.dart';
import 'package:flutter_holo_date_picker/i18n/date_picker_i18n.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../utils/app_color.dart';
import '../utils/appimages.dart';
import '../utils/apptext.dart';
import '../utils/apptextstyle.dart';
import '../widgets/shimmer_effects.dart';
import 'package:azpire_new/widgets/disclaimers.dart';
import 'Dashboard_screen.dart';


class HeartRateChart extends StatefulWidget {
  var name;

  var email, profile, noti_count;

  HeartRateChart({Key? key, required this.name, required this.email, required this.profile, required this.noti_count,}) : super(key: key);
  @override
  State<HeartRateChart> createState() => _HeartRateChartState();
}

class _HeartRateChartState extends State<HeartRateChart> with SingleTickerProviderStateMixin {

  List<HeartRateData> chartData = [];
  List<HeartRateData> chartData1 = [];
  String Reports = 'Day';
  String currentTitle = 'Daily Heart Rate Average';
  String selectedPeriod = 'Day';
  bool selectColor = false;
  bool isLoading = false;
  bool is_heart_rate = false;
  DateTime? selectedDate;
  String? mainDate;
  String? mainDate1; // Variable to store the fetched date
  int? weekhearrtrate; // Variable to store the systolic value
  int? heartrateValue;
  double? sd_low;
  double? sd_high;
  final HeartRatecontroller _Heartratecontroller = Get.put(
      HeartRatecontroller());
  final _advancedDrawerController = AdvancedDrawerController();

  //animation controller
  late Animation<double> _opacityAnimation;
  late AnimationController _controller;
  int? HeartateValue;
  int? target_HR;
  double? heartrate_sd_high;
  double? heartrate_sd_low;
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
   TooltipBehavior? _heartRateTooltipBehavior;
  int _chartRequestId = 0;

  String? _lastTooltipKey;

  Timer? _tooltipTimer;

  int _getDayHour(HeartRateData data) {
    if (data.day.contains(':')) {
      final parsed = int.tryParse(data.day
          .split(':')
          .first);
      if (parsed != null) return parsed;
    }
    return (data.date.hour == 0 && data.day.startsWith('24')) ? 24 : data.date
        .hour;
  }

  Future<void> loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString("name"); // or "username"
    });
  }

// ============================================================
// SHOW FIRST VALID HEART RATE TOOLTIP
// ============================================================

  // void _showFirstHeartRateTooltip({
  //   required List<HeartRateData> data,
  //   required bool isDay,
  //   required TooltipBehavior tooltipBehavior,
  // }) {
  //   if (!mounted || data.isEmpty) {
  //     return;
  //   }
  //
  //   // Find the FIRST actual heart-rate value.
  //   //
  //   // This is important because chartData can contain:
  //   //
  //   // index 0 -> HR = 0
  //   // index 1 -> HR = 0
  //   // index 2 -> HR = 72
  //   //
  //   // We want index 2, not the last data.
  //   final int firstValidIndex = data.indexWhere(
  //         (item) => item.heartrate > 0,
  //   );
  //
  //   // No valid heart-rate data
  //   if (firstValidIndex == -1) {
  //     return;
  //   }
  //
  //   final HeartRateData firstData = data[firstValidIndex];
  //
  //   // Create a unique key for the current chart data.
  //   //
  //   // This prevents the tooltip from restarting on every build()
  //   // caused by unrelated UI changes.
  //   final String tooltipKey =
  //       '${Reports}_'
  //       '${selectedDate?.year}_'
  //       '${selectedDate?.month}_'
  //       '${selectedDate?.day}_'
  //       '${firstData.date.toIso8601String()}_'
  //       '${firstData.heartrate}';
  //
  //   if (_lastTooltipKey == tooltipKey) {
  //     return;
  //   }
  //
  //   _lastTooltipKey = tooltipKey;
  //
  //   // Cancel any previous tooltip timer.
  //   _tooltipTimer?.cancel();
  //
  //   // Wait until SfCartesianChart has finished rendering.
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     if (!mounted) {
  //       return;
  //     }
  //
  //     // Cancel if another chart/data has already replaced this one.
  //     if (_lastTooltipKey != tooltipKey) {
  //       return;
  //     }
  //
  //     try {
  //       // --------------------------------------------------------
  //       // IMPORTANT:
  //       //
  //       // Series order:
  //       //
  //       // If SD range exists:
  //       //     0 = SD Range
  //       //     1 = Heart Rate
  //       //
  //       // If SD range does NOT exist:
  //       //     0 = Heart Rate
  //       // --------------------------------------------------------
  //
  //       final bool hasSdSeries =
  //           sd_low != null &&
  //               sd_high != null;
  //
  //       final int heartRateSeriesIndex =
  //       hasSdSeries ? 1 : 0;
  //
  //       tooltipBehavior.showByIndex(
  //         heartRateSeriesIndex,
  //         firstValidIndex,
  //       );
  //
  //       // Keep tooltip visible for 5 seconds.
  //       _tooltipTimer = Timer(
  //         const Duration(seconds: 5),
  //             () {
  //           if (!mounted) {
  //             return;
  //           }
  //
  //           try {
  //             tooltipBehavior.hide();
  //           } catch (e) {
  //             debugPrint(
  //               'Tooltip hide error: $e',
  //             );
  //           }
  //         },
  //       );
  //     } catch (e) {
  //       debugPrint(
  //         'Auto tooltip error: $e',
  //       );
  //     }
  //   });
  // }

  void _showFirstHeartRateTooltip({
    required List<HeartRateData> data,
    required bool isDay,
    required TooltipBehavior tooltipBehavior,
    required int requestId,
  }) {
    if (!mounted || data.isEmpty) {
      return;
    }

    // Ignore this tooltip if a newer chart request has started.
    if (requestId != _chartRequestId) {
      return;
    }

    // Find the FIRST actual heart-rate value.
    final int firstValidIndex = data.indexWhere(
          (item) => item.heartrate > 0,
    );

    if (firstValidIndex == -1) {
      return;
    }

    final HeartRateData firstData = data[firstValidIndex];

    // Create a unique key for the current chart data.
    final String tooltipKey =
        '${Reports}_'
        '${selectedDate?.year}_'
        '${selectedDate?.month}_'
        '${selectedDate?.day}_'
        '${firstData.date.toIso8601String()}_'
        '${firstData.heartrate}';

    if (_lastTooltipKey == tooltipKey) {
      return;
    }

    _lastTooltipKey = tooltipKey;

    // Cancel previous tooltip timer.
    _tooltipTimer?.cancel();
    _tooltipTimer = null;

    // Wait until SfCartesianChart has finished rendering.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      // IMPORTANT:
      // Do not touch this tooltip if another request/chart
      // has replaced the current one.
      if (requestId != _chartRequestId || _lastTooltipKey != tooltipKey) {
        return;
      }

      try {
        // --------------------------------------------------------
        // Series order:
        //
        // With SD:
        //     0 = SD Range
        //     1 = Heart Rate
        //
        // Without SD:
        //     0 = Heart Rate
        // --------------------------------------------------------

        final bool hasSdSeries =
            sd_low != null &&
                sd_high != null;

        final int heartRateSeriesIndex =
        hasSdSeries ? 1 : 0;

        tooltipBehavior.showByIndex(
          heartRateSeriesIndex,
          firstValidIndex,
        );

        // Keep tooltip visible for 5 seconds.
        _tooltipTimer = Timer(
          const Duration(seconds: 5),
              () {
            if (!mounted) {
              return;
            }

            // New chart request started while timer was waiting.
            if (requestId != _chartRequestId || _lastTooltipKey != tooltipKey) {
              return;
            }

            try {
              tooltipBehavior.hide();
            } catch (e) {
              debugPrint(
                'Tooltip hide error: $e',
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


  // void simulateLoading(Future<void> Function() chartFunction) async {
  //   if (mounted) setState(() {
  //     isLoading = true;
  //   });
  //
  //   await Future.delayed(Duration(seconds: 2)); // Optional delay
  //   await chartFunction();
  //
  //   if (mounted) setState(() {
  //     isLoading = false;
  //   });
  // }
  @override
  void initState() {
    super.initState();
    loadUsername();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )
      ..repeat(reverse: true);

    _opacityAnimation = Tween<double>(
      begin: 1.0,
      end: 0.7,
    ).animate(_controller);


    selectedDate = DateTime.now();
    mainDate = DateFormat('MMMM dd, yyyy').format(selectedDate!);
    mainDate1 = DateFormat('MMMM dd, yyyy').format(selectedDate!);

    Day_Chart();
  }

  void _toggletextinfo() {
    setState(() {
      is_heart_rate = !is_heart_rate;
    });
  }

  void _resetAutoTooltip() {
    _tooltipTimer?.cancel();

    _lastTooltipKey = null;

    try {
      _heartRateTooltipBehavior?.hide();
    } catch (_) {}
  }

  // @override
  // void dispose() {
  //   _controller.dispose();
  //   super.dispose();
  // }
  @override
  void dispose() {
    _tooltipTimer?.cancel();

    try {
      _heartRateTooltipBehavior?.hide();
    } catch (_) {}

    _controller.dispose();

    super.dispose();
  }

  String formatDateTime(String input) {
    try {
      input = input.trim().replaceAll('--', '-'); // Clean up if necessary
      DateTime dateTime = DateFormat("yyyy-MM-dd hh:mm a").parse(input);
      return DateFormat("MMM dd, yyyy HH:mm").format(
          dateTime); // "May 12, 2025 8.58 AM"
    } catch (e) {
      print("Error formatting date: $e");
      return input; // Fallback to raw input if parsing fails
    }
  }

  Future<void> Day_Chart() async {
    //if (mounted) setState(() => isLoading = true);
    final int requestId = ++_chartRequestId;

    if (!mounted) return;

    setState(() {
      isLoading = true;
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    try {
      final result = await _Heartratecontroller.Day_Chart(
        userId: user_id,
        date: DateFormat('yyyy-MM-dd').format(selectedDate ?? DateTime.now()),
      );

      print('✅ Day Chart API result: $result');
      final String? recentRaw = result['recent_datetime'];
      final String formattedDate = recentRaw != null
          ? formatDateTime(recentRaw)
          : result['mainDate'];

      if (mounted) {
        setState(() {
          mainDate = formattedDate;
          heartrateValue = result['targetHeartRate'];
          weekhearrtrate = result['recent_heart_rate'];

          chartData1 = result['chartData'];
          hasdata = result["has_data"];
          nodatamessage = result["no_data_message"];
          // DESCENDING
          // Latest -> Oldest
          chartData = result['reversetable'];
          sd_low = result['sd_low'];
          sd_high = result['sd_high'];
        });
        _resetAutoTooltip();
      }
      print("sd_low${sd_low.toString()} sd_high ${sd_high.toString()}");
      print('✅ mainDate: $mainDate');
      print('✅ weekhearrtrate: $weekhearrtrate');
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      print('❌ Error fetching HR Day Chart: $e');
    } finally {
      //if (mounted) setState(() => isLoading = false);
      if (!mounted || requestId != _chartRequestId) return;
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> Week_Chart() async {
    final int requestId = ++_chartRequestId;

    if (!mounted) return;


    setState(() => isLoading = true);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    try {
      final result = await _Heartratecontroller.Week_Chart(
          user_id,
          DateFormat('yyyy-MM-dd').format(selectedDate ?? DateTime.now())
      );

      final String? recentRaw = result['recent_datetime'];
      final String formattedDate = recentRaw != null
          ? formatDateTime(recentRaw)
          : 'No recent data';

      //if (!mounted || requestId != _chartRequestId) return;
      if(mounted)
      setState(() {
        chartData1 = result['chartData'];
        chartData = result['reversetable'];
        HeartateValue = result['weekhr'];
        target_HR = result['target_heart_rate'];
        mainDate = formattedDate;
        heartrate_sd_high = result['heartrate_sd_high'];
        heartrate_sd_low = result['heartrate_sd_low'];
        hasdata = result["has_data"];
        nodatamessage = result["no_data_message"];
      });
      _resetAutoTooltip();
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      print('Error loading HR weekly data: $e');
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      setState(() => isLoading = false);
    }
  }

  Future<void> Month_Chart() async {
    final int requestId = ++_chartRequestId;

    if (!mounted) return;
    setState(() => isLoading = true);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    try {
      final result = await _Heartratecontroller.Month_Chart(
          user_id,
          DateFormat('yyyy-MM').format(selectedDate ?? DateTime.now())
      );

      final String? recentRaw = result['recent_datetime'];
      final String formattedDate = recentRaw != null
          ? formatDateTime(recentRaw)
          : 'No recent data';

      setState(() {
        chartData1 = result['chartData'];

        // DESCENDING
        // Latest -> Oldest
        chartData = result['reversetable'];
        //chartData = result['chartData'];
        hasdata = result["has_data"];
        nodatamessage = result["no_data_message"];
        HeartateValue = result['weekhr'];
        target_HR = result['target_heart_rate'];
        mainDate = formattedDate;
        heartrate_sd_high = result['heartrate_sd_high'];
        heartrate_sd_low = result['heartrate_sd_low'];
      });
      _resetAutoTooltip();
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      print('Error loading HR monthly data: $e');
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      setState(() => isLoading = false);
    }
  }

  Future<void> Year_Chart() async {
    final int requestId = ++_chartRequestId;

    if (!mounted) return;
    setState(() => isLoading = true);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    try {
      final result = await _Heartratecontroller.Year_Chart(
          user_id,
          DateFormat('yyyy-MM').format(selectedDate ?? DateTime.now())
      );

      final String? recentRaw = result['recent_datetime'];
      final String formattedDate = recentRaw != null
          ? formatDateTime(recentRaw)
          : 'No recent data';

      setState(() {
        chartData1 = result['chartData'];

        // DESCENDING
        // Latest -> Oldest
        chartData = result['reversetable'];
        //chartData = result['chartData'];
        hasdata = result["has_data"];
        nodatamessage = result["no_data_message"];
        HeartateValue = result['weekhr'];
        target_HR = result['target_heart_rate'];
        mainDate = formattedDate;
        heartrate_sd_high = result['heartrate_sd_high'];
        heartrate_sd_low = result['heartrate_sd_low'];
      });
      _resetAutoTooltip();
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      print('Error loading HR yearly data: $e');
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      setState(() => isLoading = false);
    }
  }

  Future<void> MultiYear_Chart() async {
    final int requestId = ++_chartRequestId;

    if (!mounted) return;


    print('✅ chartData length: ${chartData.length}');
    for (var data in chartData) {
      print('📅 Year: ${data.Years}, HR: ${data.heartrate}');
    }
    setState(() {
      isLoading = true;
      //chartData = [];
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    if (toYear == null) {
      print('toYear is null. Cannot call API.');
      return;
    }

    try {
      final result = await _Heartratecontroller.MultiYear_Chart(
        user_id,
        toYear!, // Only pass toYear
      );

      final String? recentRaw = result['recent_datetime'];
      final String formattedDate = recentRaw != null
          ? formatDateTime(recentRaw)
          : 'No recent data';

      setState(() {
        chartData1 = result['chartData'];

        // DESCENDING
        // Latest -> Oldest
        chartData = result['reversetable'];
        // chartData = result['chartData'];
        hasdata = result["has_data"];
        nodatamessage = result["no_data_message"];
        HeartateValue = result['weekhr'];
        target_HR = result['target_heart_rate'];
        mainDate = formattedDate;
        heartrate_sd_high = result['heartrate_sd_high'];
        heartrate_sd_low = result['heartrate_sd_low'];
      });
      _resetAutoTooltip();
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      print('Error loading HR Multiyear data: $e');
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      setState(() => isLoading = false);
    }
  }


  String makePossessive(String? name) {
    if (name == null || name
        .trim()
        .isEmpty) return '';
    name = name.trim();
    if (name.endsWith('s') || name.endsWith('S')) {
      return "$name'"; // Chris → Chris'
    } else {
      return "$name's"; // Amelia → Amelia's
    }
  }


  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  DateTime _startOfWeek(DateTime date) {
    final d = _dateOnly(date);
    return d.subtract(Duration(days: d.weekday - DateTime.monday));
  }

  bool _isCurrentPeriod() {
    final selected = selectedDate ?? DateTime.now();
    final now = DateTime.now();
    switch (Reports) {
      case 'Day':
        return _dateOnly(selected) == _dateOnly(now);
      case 'Week':
        return _startOfWeek(selected) == _startOfWeek(now);
      case 'Month':
        return selected.year == now.year && selected.month == now.month;
      case 'Year':
      case 'Multi-Year':
        return selected.year == now.year;
      default:
        return true;
    }
  }

  void _updateHeartRateDateLabel() {
    final date = selectedDate ?? DateTime.now();
    if (Reports == 'Multi-Year') {
      yearPickerLabel = DateFormat('yyyy').format(date);
      Upto = date.year.toString();
    } else if (Reports == 'Day' || Reports == 'Week') {
      mainDate = DateFormat('MMMM dd, yyyy').format(date);
    } else {
      mainDate = DateFormat('MMMM-yyyy').format(date);
    }
  }

  Future<void> _loadSelectedHeartRatePeriod() async {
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
        toYear = selectedDate?.year ?? DateTime
            .now()
            .year;
        Upto = toYear.toString();
        yearPickerLabel = Upto!;
        await MultiYear_Chart();
        break;
    }
  }

  Future<void> _goToPreviousHeartRatePeriod() async {
    final current = selectedDate ?? DateTime.now();
    late DateTime newDate;
    switch (Reports) {
      case 'Day':
        newDate = current.subtract(const Duration(days: 1));
        break;
      case 'Week':
        newDate = current.subtract(const Duration(days: 7));
        break;
      case 'Month':
        newDate = DateTime(current.year, current.month - 1, 1);
        break;
      case 'Year':
      case 'Multi-Year':
        newDate = DateTime(current.year - 1, current.month, current.day);
        break;
      default:
        return;
    }
    if (newDate.isBefore(DateTime(1960, 1, 1))) return;
    setState(() {
      selectedDate = newDate;
      _updateHeartRateDateLabel();
    });
    await _loadSelectedHeartRatePeriod();
  }

  Future<void> _goToNextHeartRatePeriod() async {
    if (_isCurrentPeriod()) return;
    final current = selectedDate ?? DateTime.now();
    final now = DateTime.now();
    late DateTime newDate;
    switch (Reports) {
      case 'Day':
        newDate = current.add(const Duration(days: 1));
        if (newDate.isAfter(_dateOnly(now))) newDate = _dateOnly(now);
        break;
      case 'Week':
        newDate = current.add(const Duration(days: 7));
        if (_startOfWeek(newDate).isAfter(_startOfWeek(now)))
          newDate = _dateOnly(now);
        break;
      case 'Month':
        newDate = DateTime(current.year, current.month + 1, 1);
        if (newDate.year > now.year ||
            (newDate.year == now.year && newDate.month > now.month)) {
          newDate = DateTime(now.year, now.month, 1);
        }
        break;
      case 'Year':
      case 'Multi-Year':
        newDate = DateTime(current.year + 1, current.month, current.day);
        if (newDate.year > now.year) newDate = _dateOnly(now);
        break;
      default:
        return;
    }
    setState(() {
      selectedDate = newDate;
      _updateHeartRateDateLabel();
    });
    await _loadSelectedHeartRatePeriod();
  }

  Future<void> _openDatePicker() async {
    if (Reports == 'Multi-Year') {
      final toDatePicked = await DatePicker.showSimpleDatePicker(
        context,
        initialDate: selectedDate ?? DateTime.now(),
        firstDate: DateTime(1960),
        lastDate: DateTime.now(),
        dateFormat: "yyyy",
        locale: DateTimePickerLocale.en_us,
        titleText: 'Select End Year',
        looping: false,
      );

      if (toDatePicked != null) {
        setState(() {
          selectedDate = toDatePicked;
          toYear = toDatePicked.year;
          Upto = toYear.toString();
          yearPickerLabel = Upto!;
        });
        await MultiYear_Chart();
      }
    } else {
      final String dateFormatString =
      (Reports == 'Day' || Reports == 'Week')
          ? "MMMM dd, yyyy"
          : "MMMM-yyyy";

      final datePicked = await DatePicker.showSimpleDatePicker(
        context,
        initialDate: selectedDate ?? DateTime.now(),
        firstDate: DateTime(1960),
        lastDate: DateTime.now(),
        dateFormat: dateFormatString,
        locale: DateTimePickerLocale.en_us,
        looping: false,
      );

      if (datePicked != null) {
        setState(() {
          selectedDate = datePicked;
          _updateHeartRateDateLabel();
        });
        await _loadSelectedHeartRatePeriod();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery
        .of(context)
        .size;
    var tableData = chartData
        .where((data) => data.heartrate > 0)
        .toList();

    // if (Reports == 'Week') {
    //   tableData = tableData.reversed.toList();
    // }

    return WillPopScope(
      // onWillPop: () async {
      //   ExitAppDialog();
      //   return true;
      // },
        onWillPop: () async {
          if (_advancedDrawerController.value.visible) {
            _advancedDrawerController.hideDrawer();
            return false; // stop navigation
          }
          // if drawer is closed, allow normal back
          return true;
        },
        child: AdvancedDrawer(
            controller: _advancedDrawerController,
            backdropColor: Colors.grey.shade100,
            drawer: NavMenu(name: widget.name,
              email: widget.email,
              profile: widget.profile,
              noti_count: widget.noti_count,),
            child: Scaffold(
              backgroundColor: AppColors.updatedcolor,
              appBar: AppBar(
                centerTitle: true,
                title: widget.profile == null ? ShimmerLoadingItem() : Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () {
                        Get.to(() => Profile());
                      },
                      child: CircleAvatar(
                        backgroundImage: NetworkImage(widget.profile),
                        radius: 20,
                      ),
                    ),
                    SizedBox(width: 20),
                    TextTitle1(
                      title: "Hi, ${username
                          .toString()
                          .capitalizeFirst}",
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
                child: SingleChildScrollView(
                  physics: ScrollPhysics(),
                  child: Column(
                    children: [
                      Text(
                        AppText.hr_heading,
                        textAlign: TextAlign.center,
                        style: Apptextstyle.s18wbap.copyWith(
                            color: AppColors.White),
                      ),
                      SizedBox(height: 10,),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Container(
                          width: double.infinity,
                          // height: 50, // give it a fixed height
                          child: Column(
                            children: [
                              Align(
                                alignment: Alignment.center,
                                child: Container(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            Reports = 'Day';
                                            //selectedPeriod = 'Day';
                                            currentTitle =
                                            "Daily Heart Rate Average";
                                          });
                                          //simulateLoading(Day_Chart);
                                          Day_Chart();
                                        },
                                        child: Text(AppText.day,
                                            style: Reports == 'Day'
                                                ? Apptextstyle.s16wncR
                                                : Apptextstyle.s16wncG),
                                      ),
                                      SizedBox(width: 20),
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            Reports = 'Week';
                                            // selectedPeriod = 'Week';
                                            currentTitle =
                                            "Weekly Heart Rate Average";
                                          });
                                          //simulateLoading(Week_Chart);
                                          Week_Chart();
                                        },
                                        child: Text(AppText.week,
                                            style: Reports == 'Week'
                                                ? Apptextstyle.s16wncR
                                                : Apptextstyle.s16wncG),
                                      ),
                                      SizedBox(width: 20,),
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            Reports = 'Month';
                                            currentTitle =
                                            "Monthly Heart Rate Average";
                                            //selectedPeriod = 'Month';
                                          });
                                          //simulateLoading(Month_Chart);
                                          Month_Chart();
                                        },
                                        child: Text(AppText.month,
                                            style: Reports == 'Month'
                                                ? Apptextstyle.s16wncR
                                                : Apptextstyle.s16wncG),
                                      ),
                                      SizedBox(width: 20,),
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            Reports = 'Year';
                                            //selectedPeriod = 'Year';
                                            currentTitle =
                                            "Yearly Heart Rate Average";
                                          });
                                          // simulateLoading(Year_Chart);
                                          Year_Chart();
                                        },
                                        child: Text(AppText.year,
                                            style: Reports == 'Year'
                                                ? Apptextstyle.s16wncR
                                                : Apptextstyle.s16wncG),
                                      ),
                                      SizedBox(width: 20,),
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            Reports = 'Multi-Year';
                                            //selectedPeriod = 'Year';
                                            currentTitle =
                                            "Multi-Year Heart Rate Average";

                                            final now = DateTime.now();
                                            //fromYear = now.year;
                                            toYear = now.year;

                                            yearPickerLabel =
                                            "${DateFormat('yyyy').format(
                                                DateTime(toYear!))}";
                                          });
                                          //simulateLoading(MultiYear_Chart);
                                          MultiYear_Chart();
                                        },
                                        child: Text(AppText.multiyear,
                                            style: Reports == 'Multi-Year'
                                                ? Apptextstyle.s16wncR
                                                : Apptextstyle.s16wncG),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              // Space between filter and date picker
                              // DATE PICKER BELOW THE FILTER ROW
                              Row(mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // LEFT
                                  GestureDetector(
                                    onTap: isLoading ? null :
                                    _goToPreviousHeartRatePeriod,
                                    child: const Icon(
                                      Icons.chevron_left, size: 34,
                                      color: Colors.black,),),
                                  const SizedBox(width: 15),
                                  // DATE PICKER
                                  GestureDetector(
                                    onTap: isLoading ? null : _openDatePicker,
                                    child: Container(decoration: BoxDecoration(
                                      color: AppColors.othersT,
                                      borderRadius: BorderRadius.circular(8),),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 9,),
                                      child: Row(mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                              Reports == 'Multi-Year'
                                                  ? yearPickerLabel
                                                  : selectedDate != null
                                                  ? ((Reports == 'Day' ||
                                                  Reports == 'Week')
                                                  ? DateFormat('MMMM dd, yyyy')
                                                  .format(selectedDate!)
                                                  : DateFormat('MMMM-yyyy')
                                                  .format(selectedDate!))
                                                  : "",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              )),
                                          const SizedBox(width: 4),
                                          const Icon(Icons.arrow_drop_down,
                                            color: Colors.white,),
                                        ],),),),
                                  const SizedBox(width: 15),
                                  // RIGHT//
                                  // if (!_isCurrentPeriod()) GestureDetector(
                                  //   onTap: isLoading ? null : _goToNextHeartRatePeriod,
                                  //   child: const Icon( Icons.chevron_right, size: 34, color: Colors.black, ), ) else const SizedBox( width: 34, ),
                                  GestureDetector(
                                    onTap: (!_isCurrentPeriod() && !isLoading)
                                        ? _goToNextHeartRatePeriod
                                        : null,
                                    child: Icon(
                                      Icons.chevron_right,
                                      size: 34,
                                      color: _isCurrentPeriod()
                                          ? Colors.grey
                                          : Colors.black,
                                    ),
                                  ),

                                ],)

                              // Row(
                              //   mainAxisAlignment: MainAxisAlignment.center,
                              //   children: [
                              //     GestureDetector(
                              //       onTap: () async {
                              //
                              //         if (Reports == 'Multi-Year') {
                              //           final toDatePicked = await DatePicker.showSimpleDatePicker(
                              //             context,
                              //             initialDate: selectedDate ?? DateTime.now(),
                              //             firstDate: DateTime(1960),
                              //             lastDate: DateTime.now(),
                              //             dateFormat: "yyyy",
                              //             locale: DateTimePickerLocale.en_us,
                              //             titleText: 'Select End Year',
                              //             looping: false,
                              //           );
                              //
                              //           if (toDatePicked != null) {
                              //             setState(() {
                              //               selectedDate = toDatePicked;
                              //               toYear = toDatePicked.year;
                              //               Upto = toYear.toString();
                              //               yearPickerLabel = Upto!;
                              //             });
                              //             await MultiYear_Chart();
                              //           }
                              //         } else {
                              //           final String dateFormatString =
                              //           (Reports == 'Day' || Reports == 'Week')
                              //               ? "MMMM dd, yyyy"
                              //               : "MMMM-yyyy";
                              //
                              //           final datePicked = await DatePicker.showSimpleDatePicker(
                              //             context,
                              //             initialDate: selectedDate ?? DateTime.now(),
                              //             firstDate: DateTime(1960),
                              //             lastDate: DateTime.now(),
                              //             dateFormat: dateFormatString,
                              //             locale: DateTimePickerLocale.en_us,
                              //             looping: false,
                              //           );
                              //
                              //           if (datePicked != null) {
                              //             setState(() {
                              //               selectedDate = datePicked;
                              //               _updateHeartRateDateLabel();
                              //             });
                              //             await _loadSelectedHeartRatePeriod();
                              //           }
                              //         }
                              //       },
                              //       child: Container(
                              //         decoration: BoxDecoration(
                              //           color: AppColors.othersT,
                              //           borderRadius: BorderRadius.all(Radius.circular(8)),
                              //         ),
                              //         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              //         child: Row(
                              //           mainAxisSize: MainAxisSize.min,
                              //           children: [
                              //             Text(
                              //               Reports == 'Multi-Year'
                              //                   ? yearPickerLabel
                              //                   : selectedDate != null
                              //                   ? ((Reports == 'Day' || Reports == 'Week')
                              //                   ? DateFormat('MMMM dd, yyyy').format(selectedDate!)
                              //                   : DateFormat('MMMM-yyyy').format(selectedDate!))
                              //                   : "",
                              //               style: TextStyle(
                              //                 color: Colors.white,
                              //                 fontWeight: FontWeight.bold,
                              //               ),
                              //             ),
                              //             const SizedBox(width: 4),
                              //             Icon(Icons.arrow_drop_down, color: Colors.white),
                              //           ],
                              //         ),
                              //       ),
                              //     ),
                              //
                              //   ],
                              // ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 25,),
                      Stack(
                        children: [
                          if (Reports == "Day")
                            buildHeartRateChart(
                              context: context,
                              chartData: chartData1,
                              xValueMapper: (HeartRateData data, _) => data.day,
                              // xValueMapper: (HeartRateData data, _) =>
                              //     data.date.hour.toString(),
                              targetHR: heartrateValue ?? 75,
                              sd_low: sd_low,
                              sd_high: sd_high,
                              title: 'Heart Rate for this Day',
                              Xaxistitle: 'Time of Day',
                              isMonth: false,
                              minY: 40,
                              maxY: 170,
                              interval: 20,
                              isDay: true,
                              // hasdata: hasdata!,
                              hasdata: hasdata ?? "false",
                              nodatamessage: nodatamessage,
                              //onPrevious: _goToPreviousHeartRatePeriod,
                              // onNext: _goToNextHeartRatePeriod,
                              //showNextArrow: !_isCurrentPeriod(),
                            )
                          else
                            if (Reports == "Week")
                              buildHeartRateChart(
                                context: context,
                                chartData: chartData1,
                                xValueMapper: (HeartRateData data, _) =>
                                data.day,
                                sd_low: sd_low,
                                sd_high: sd_high,
                                targetHR: target_HR ?? 75,
                                title: 'Avg Daily Heart Rate',
                                Xaxistitle: 'Days',
                                isMonth: false,
                                minY: 40,
                                maxY: 170,
                                interval: 20,
                                isDay: false,
                                hasdata: hasdata!,
                                nodatamessage: nodatamessage,
                                //onPrevious: _goToPreviousHeartRatePeriod,
                                //onNext: _goToNextHeartRatePeriod,
                                // showNextArrow: !_isCurrentPeriod(),
                              )

                            else
                              if (Reports == "Month")
                                buildHeartRateChart(
                                  context: context,
                                  chartData: chartData1,
                                  xValueMapper: (HeartRateData data, _) =>
                                  data.months,
                                  sd_low: sd_low,
                                  sd_high: sd_high,
                                  targetHR: target_HR ?? 75,
                                  title: 'Avg Weekly Heart Rate',
                                  Xaxistitle: 'Weeks',
                                  isMonth: false,
                                  minY: 40,
                                  maxY: 170,
                                  interval: 20,
                                  isDay: false,
                                  hasdata: hasdata!,
                                  nodatamessage: nodatamessage,
                                  //onPrevious: _goToPreviousHeartRatePeriod,
                                  //onNext: _goToNextHeartRatePeriod,
                                  //showNextArrow: !_isCurrentPeriod(),
                                )
                              else
                                if (Reports == "Year")
                                  buildHeartRateChart(
                                    context: context,
                                    chartData: chartData1,
                                    xValueMapper: (HeartRateData data,
                                        _) => data.months,
                                    sd_low: sd_low,
                                    sd_high: sd_high,
                                    targetHR: target_HR ?? 75,
                                    title: 'Avg Monthly Heart Rate',
                                    Xaxistitle: 'Months',
                                    isMonth: true,
                                    minY: 40,
                                    maxY: 170,
                                    interval: 20,
                                    isDay: false,
                                    hasdata: hasdata!,
                                    nodatamessage: nodatamessage,
                                    //onPrevious: _goToPreviousHeartRatePeriod,
                                    //onNext: _goToNextHeartRatePeriod,
                                    //showNextArrow: !_isCurrentPeriod(),
                                  )
                                else
                                  if (Reports == "Multi-Year")
                                    buildHeartRateChart(
                                      context: context,
                                      chartData: chartData1,
                                      targetHR: target_HR?.toInt() ?? 120,
                                      sd_low: sd_low,
                                      sd_high: sd_high,
                                      // targetDiastolic: target_dys?.toInt() ?? 80,
                                      xValueMapper: (data, _) => data.Years,
                                      // Or custom format like "08:00"
                                      minY: 40,
                                      maxY: 170,
                                      interval: 20,
                                      Xaxistitle: 'Years',
                                      title: 'Avg Yearly Heart Rate',
                                      isMonth: false,
                                      isDay: false,
                                      hasdata: hasdata ?? "",
                                      nodatamessage: nodatamessage,
                                      //onPrevious: _goToPreviousHeartRatePeriod,
                                      //onNext: _goToNextHeartRatePeriod,
                                      //showNextArrow: !_isCurrentPeriod(),
                                    ),
                          // Loading overlay
                          if (isLoading)
                            Positioned.fill(
                              child: Shimmer.fromColors(
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                                child: Container(
                                  width: double.infinity,
                                  height: MediaQuery
                                      .of(context)
                                      .size
                                      .height * 0.40,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                      // if (isLoading)
                      //   Shimmer.fromColors(
                      //     baseColor: Colors.grey[300]!,
                      //     highlightColor: Colors.grey[100]!,
                      //     child: Container(
                      //       width: double.infinity,
                      //       height: MediaQuery.of(context).size.height * 0.40,
                      //       color: Colors.white,
                      //     ),
                      //   )
                      // else
                      //   if (Reports == "Day")
                      //     buildHeartRateChart(
                      //       context: context,
                      //       chartData: chartData1,
                      //       xValueMapper: (HeartRateData data, _) => data.day,
                      //       // xValueMapper: (HeartRateData data, _) =>
                      //       //     data.date.hour.toString(),
                      //       targetHR: heartrateValue ?? 75,
                      //       sd_low: sd_low,
                      //       sd_high: sd_high,
                      //       title: 'Heart Rate for this Day',
                      //       Xaxistitle: 'Time of Day',
                      //       isMonth: false,
                      //       minY: 40,
                      //       maxY: 170,
                      //       interval: 20,
                      //       isDay: true,
                      //       hasdata: hasdata!,
                      //       nodatamessage: nodatamessage,
                      //       //onPrevious: _goToPreviousHeartRatePeriod,
                      //      // onNext: _goToNextHeartRatePeriod,
                      //       //showNextArrow: !_isCurrentPeriod(),
                      //     )
                      //   else
                      //     if (Reports == "Week")
                      //       buildHeartRateChart(
                      //         context: context,
                      //         chartData: chartData1,
                      //         xValueMapper: (HeartRateData data, _) => data.day,
                      //         sd_low: sd_low,
                      //         sd_high: sd_high,
                      //         targetHR: target_HR ?? 75,
                      //         title: 'Avg Daily Heart Rate',
                      //         Xaxistitle: 'Days',
                      //         isMonth: false,
                      //         minY: 40,
                      //         maxY: 170,
                      //         interval: 20,
                      //         isDay: false,
                      //         hasdata: hasdata!,
                      //         nodatamessage: nodatamessage,
                      //         //onPrevious: _goToPreviousHeartRatePeriod,
                      //         //onNext: _goToNextHeartRatePeriod,
                      //        // showNextArrow: !_isCurrentPeriod(),
                      //       )
                      //
                      //     else if (Reports == "Month")
                      //       buildHeartRateChart(
                      //         context: context,
                      //         chartData: chartData1,
                      //         xValueMapper: (HeartRateData data, _) => data.months,
                      //         sd_low: sd_low,
                      //         sd_high: sd_high,
                      //         targetHR: target_HR ?? 75,
                      //         title: 'Avg Weekly Heart Rate',
                      //         Xaxistitle: 'Weeks',
                      //         isMonth: false,
                      //         minY: 40,
                      //         maxY: 170,
                      //         interval: 20,
                      //         isDay: false,
                      //         hasdata: hasdata!,
                      //         nodatamessage: nodatamessage,
                      //         //onPrevious: _goToPreviousHeartRatePeriod,
                      //         //onNext: _goToNextHeartRatePeriod,
                      //         //showNextArrow: !_isCurrentPeriod(),
                      //       )
                      //     else
                      //       if (Reports == "Year")
                      //         buildHeartRateChart(
                      //           context: context,
                      //           chartData: chartData1,
                      //           xValueMapper: (HeartRateData data, _) => data.months,
                      //           sd_low: sd_low,
                      //           sd_high: sd_high,
                      //           targetHR: target_HR ?? 75,
                      //           title: 'Avg Monthly Heart Rate',
                      //           Xaxistitle: 'Months',
                      //           isMonth: true,
                      //           minY: 40,
                      //           maxY: 170,
                      //           interval: 20,
                      //           isDay: false,
                      //           hasdata: hasdata!,
                      //           nodatamessage: nodatamessage,
                      //           //onPrevious: _goToPreviousHeartRatePeriod,
                      //           //onNext: _goToNextHeartRatePeriod,
                      //           //showNextArrow: !_isCurrentPeriod(),
                      //         )
                      //       else
                      //         if (Reports == "Multi-Year")
                      //           buildHeartRateChart(
                      //             context: context,
                      //             chartData: chartData1,
                      //             targetHR: target_HR?.toInt() ?? 120,
                      //             sd_low: sd_low,
                      //             sd_high: sd_high,
                      //             // targetDiastolic: target_dys?.toInt() ?? 80,
                      //             xValueMapper: (data, _) => data.Years, // Or custom format like "08:00"
                      //             minY: 40,
                      //             maxY: 170,
                      //             interval: 20,
                      //             Xaxistitle: 'Years',
                      //             title: 'Avg Yearly Heart Rate',
                      //             isMonth: false,
                      //             isDay: false,
                      //             hasdata: hasdata??"",
                      //             nodatamessage: nodatamessage,
                      //             //onPrevious: _goToPreviousHeartRatePeriod,
                      //             //onNext: _goToNextHeartRatePeriod,
                      //             //showNextArrow: !_isCurrentPeriod(),
                      //           ),
                      // buildHeartRateChart(
                      //   context: context,
                      //   chartData: chartData,
                      //   xValueMapper: (HeartRateData data, _) => data.Years,
                      //   sd_low: sd_low,
                      //   sd_high: sd_high,
                      //   targetHR: target_HR ?? 75,
                      //   title: 'Avg Yearly Heart Rate',
                      //     Xaxistitle: 'Years',
                      //     isweek: false,
                      // ),
                      SizedBox(height: 30),
                      Padding(
                        padding: EdgeInsets.only(left: 20, right: 10),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white, // Card background color
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: Colors.grey.shade500,
                              width: 1.0,
                            ),
                          ),
                          width: double.infinity, // Full width of parent
                          padding: EdgeInsets.all(8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            // Center row contents
                            mainAxisSize: MainAxisSize.max,
                            // Use full width but center contents
                            children: [
                              Container(
                                width: size.width * 0.1, // Responsive box width
                                height: 10,
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.2),
                                  border: Border.all(
                                      color: Colors.red, width: 1),
                                ),
                              ),
                              SizedBox(width: 6), // spacing
                              Text(
                                AppText.std,
                                style: Apptextstyle.s11wbcB,
                              ),
                              SizedBox(width: 20),
                              Container(
                                width: size.width * 0.1, // Responsive box width
                                height: 10,
                                color: AppColors.target_color,
                              ),
                              SizedBox(width: 6),
                              Text(
                                AppText.target,
                                style: Apptextstyle.s11wbcB,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 20,),
                      weekhearrtrate == null ?
                      Padding(
                        padding: const EdgeInsets.fromLTRB(30, 10, 20, 10),
                        child: Shimmer.fromColors(
                          baseColor: Colors.grey[300]!,
                          highlightColor: Colors.grey[100]!,
                          child: Container(
                            width: double.infinity,
                            height: 75,
                            color: Colors.white,
                          ),
                        ),
                      ) :
                      Padding(
                        padding: EdgeInsets.only(right: 10, left: 20),
                        child: Stack(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(0, 20, 0, 25),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white, // Card background color
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: Colors.grey.shade500,
                                    width: 1.0,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    // Top section with image and text
                                    SizedBox(height: 10,),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 5),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment
                                            .spaceBetween,
                                        children: [
                                          SizedBox(width: 5),
                                          Row(
                                            children: [
                                              Text(
                                                AppText.mostrecent,
                                                style: Apptextstyle.s13wbcB,
                                              ),
                                              SizedBox(width: 5),
                                              Text(
                                                mainDate1 ?? ' ',
                                                // Default value if no data is available
                                                style: Apptextstyle.s14wbcB,

                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                    // Systolic Row
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment
                                          .spaceBetween,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.only(left: 17),
                                          child: Text(
                                            AppText.HEART,
                                            style: Apptextstyle.s12wncB,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              right: 10.0),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment
                                                .center,
                                            children: [
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 8),
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                    color: AppColors
                                                        .Heartrate_color,
                                                    // Border color for Systolic
                                                    width: 1.0,
                                                  ),
                                                  borderRadius: BorderRadius
                                                      .circular(
                                                      5), // Optional: Rounded corners
                                                ),
                                                child: Text(
                                                    weekhearrtrate != null
                                                        ? '$weekhearrtrate BPM'
                                                        : ' ',
                                                    style: Apptextstyle.s12wbcR
                                                ),
                                              ),
                                              SizedBox(width: 15),
                                              // Space between value and info icon
                                              Column(
                                                mainAxisAlignment: MainAxisAlignment
                                                    .center,
                                                children: [
                                                  GestureDetector(
                                                    onTap: () =>
                                                        _toggletextinfo(),
                                                    // Toggle text on icon click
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
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 10),
                                    AnimatedSize(
                                      duration: Duration(milliseconds: 300),
                                      curve: Curves.easeInCubic,
                                      child: AnimatedOpacity(
                                        opacity: is_heart_rate ? 1.0 : 0.0,
                                        duration: Duration(milliseconds: 300),
                                        child: is_heart_rate
                                            ? Padding(
                                          padding: const EdgeInsets.all(10),
                                          child: Text(
                                            AppText.heart_info,
                                            style: TextStyle(fontSize: 12.0),
                                            textAlign: TextAlign.left,
                                          ),
                                        )
                                            : SizedBox.shrink(),
                                      ),
                                    ),
                                    // Info text
                                    SizedBox(height: 15,)
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 18),
                              child: AnimatedBuilder(
                                animation: _controller,
                                builder: (context, child) {
                                  return Stack(
                                    alignment: Alignment.center,
                                    // Align children to center
                                    children: [
                                      Opacity(
                                        opacity: _opacityAnimation.value,
                                        // Apply the opacity to the container
                                        child: Container(
                                          width: 45,
                                          height: 45,
                                          decoration: BoxDecoration(
                                            color: AppColors.Heartrate_color,
                                            // Background color remains constant
                                            shape: BoxShape
                                                .rectangle, // Optional: make it circular
                                          ),
                                        ),
                                      ),
                                      Container(
                                        width: 45,
                                        height: 45,
                                        decoration: BoxDecoration(
                                          image: DecorationImage(
                                            image: AssetImage(
                                                Appimages.Hr_logo),
                                            fit: BoxFit
                                                .cover, // Image remains static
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
                      SizedBox(height: 20,),
                      isLoading ?
                      Center(child: Image.asset(
                        Appimages.applogo,
                        height: size.height * 0.07,
                        fit: BoxFit.contain,
                      ),) :
                      Padding(
                        padding: EdgeInsets.only(
                            left: 20, right: 10, bottom: 10),
                        child: Container(
                          //height: MediaQuery.of(context).size.height,
                          decoration: BoxDecoration(
                            color: Colors.white, // Card background color
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: Colors.grey.shade500, // Border color
                              width: 1.0, // Border width
                            ),
                          ),
                          child: Card(
                            color: Colors.white,
                            elevation: 0, // Remove default elevation
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SizedBox(height: 15,),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      currentTitle,
                                      style: TextStyle(
                                          color: AppColors.othersT,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 30),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                      8, 8, 8, 0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment
                                        .spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          Reports,
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.othersT),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          AppText.hr_bpm,
                                          style: Apptextstyle.s13wbcothers,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.end,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 5),
                                SizedBox(height: 10),
                                SizedBox(
                                  // height: 250,
                                  child: ListView.builder(
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    //physics: BouncingScrollPhysics(),
                                    // itemCount: chartData.length,
                                    // itemBuilder: (context, index) {
                                    //   return Padding(
                                    //     padding: const EdgeInsets.all(8.0),
                                    //     child: Column(
                                    //       children: [
                                    //         Row(
                                    //           mainAxisAlignment: MainAxisAlignment
                                    //               .spaceBetween,
                                    //           crossAxisAlignment: CrossAxisAlignment
                                    //               .center,
                                    //           children: [
                                    //             Expanded(
                                    //               child: Text(
                                    //                 Reports == 'Month'
                                    //                     ? chartData[index].months
                                    //                     : Reports == 'Year'
                                    //                     ? DateFormat("MMM").format(
                                    //                     chartData[index].date)
                                    //                     : Reports == 'Multi-Year'
                                    //                     ? DateFormat("yyyy").format(
                                    //                     chartData[index].date)
                                    //                 // Format for month
                                    //                     :Reports == 'Day' ? DateFormat(
                                    //                     'MMM dd, yyyy HH:mm')
                                    //                     .format(chartData[index]
                                    //                     .date) :
                                    //                 chartData[index].day,
                                    //                 // Format for other reports
                                    //                 overflow: TextOverflow.ellipsis,
                                    //                 style: TextStyle(
                                    //                     fontSize: 12
                                    //                 ),
                                    //               ),
                                    //             ),
                                    //             Expanded(
                                    //               child: Padding(
                                    //                 padding: const EdgeInsets.only(
                                    //                     right: 20),
                                    //                 child: Text(
                                    //                   '${chartData[index].heartrate}',
                                    //                   overflow: TextOverflow.ellipsis,
                                    //                   textAlign: TextAlign.right,
                                    //                   style: TextStyle(
                                    //                       fontSize: 12
                                    //                   ),
                                    //                 ),
                                    //               ),
                                    //             ),
                                    //           ],
                                    //         ),
                                    //         Divider()
                                    //       ],
                                    //     ),
                                    //   );
                                    // },
                                    itemCount: tableData.length,
                                    itemBuilder: (context, index) {
                                      final data = tableData[index];

                                      return Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Column(
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment
                                                  .spaceBetween,
                                              crossAxisAlignment: CrossAxisAlignment
                                                  .center,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    Reports == 'Month'
                                                        ? data.months
                                                        : Reports == 'Year'
                                                        ? DateFormat("MMM")
                                                        .format(data.date)
                                                        : Reports ==
                                                        'Multi-Year'
                                                        ? DateFormat("yyyy")
                                                        .format(data.date)
                                                        : Reports == 'Day'
                                                        ? '${DateFormat(
                                                        'MMM dd, yyyy').format(
                                                        data.date)} ${data.day}'
                                                        : data.day,
                                                    overflow: TextOverflow
                                                        .ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),

                                                Expanded(
                                                  child: Padding(
                                                    padding: const EdgeInsets
                                                        .only(right: 20),
                                                    child: Text(
                                                      '${data.heartrate}',
                                                      overflow: TextOverflow
                                                          .ellipsis,
                                                      textAlign: TextAlign
                                                          .right,
                                                      style: const TextStyle(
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
                                ),
                                DisclaimerFooter2(),
                              ],
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            )
        )
    );
  }

  Widget buildHeartRateChart({
    required BuildContext context,
    required String title,
    required String Xaxistitle,
    required List<HeartRateData> chartData,
    required String Function(HeartRateData, int) xValueMapper,
    required int targetHR,
    double minY = 40,
    double maxY = 170,
    double interval = 20,
    required bool isMonth,
    required bool isDay,
    required double? sd_low,
    required double? sd_high,
    required String hasdata,
    String? nodatamessage,
  }) {
    final screenSize = MediaQuery
        .of(context)
        .size;

    final portraitHeight = screenSize.height > screenSize.width
        ? screenSize.height
        : screenSize.width;

    final chartHeight = portraitHeight * 0.4;

    // ============================================================
    // CREATE TOOLTIP BEHAVIOR
    // ============================================================

    final TooltipBehavior tooltipBehavior = TooltipBehavior(
      enable: true,
      activationMode: ActivationMode.singleTap,
      shouldAlwaysShow: false,
      duration: 3000,
      animationDuration: 0,
      textStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );

    _heartRateTooltipBehavior = tooltipBehavior;

    // ============================================================
    // ============================================================
    // BUILD DAY DATA
    // ============================================================

    final List<HeartRateData> dayChartData = isDay
        ? (chartData.where((data) => data.heartrate != 0).toList()
      ..sort((a, b) => _getDayHour(a).compareTo(_getDayHour(b))))
        : chartData;

    // ============================================================
    // FIND FIRST VALID DATA
    // ============================================================

    final int firstValidIndex = dayChartData.indexWhere(
          (data) => data.heartrate > 0,
    );

    // ============================================================
    // SD DATA
    // ============================================================

    final int? latestHeartRateHour = isDay && dayChartData.isNotEmpty
        ? dayChartData
        .map((data) => _getDayHour(data))
        .fold<int?>(
      null,
          (maxHour, hour) {
        if (maxHour == null || hour > maxHour) {
          return hour;
        }
        return maxHour;
      },
    )
        : null;

    final List<HeartRateData> sdChartData = latestHeartRateHour != null
        ? (chartData
        .where((data) => _getDayHour(data) <= latestHeartRateHour)
        .toList()
      ..sort((a, b) => _getDayHour(a).compareTo(_getDayHour(b))))
        : [];

    // ============================================================
    // SHOW FIRST TOOLTIP
    // ============================================================

    if (firstValidIndex != -1) {
      _showFirstHeartRateTooltip(
          data: dayChartData,
          isDay: isDay,
          tooltipBehavior: tooltipBehavior,
          requestId: _chartRequestId
      );
    }

    // ============================================================
    // CHART
    // ============================================================

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
      ),
      height: chartHeight,
      child: SfCartesianChart(
        //key: ValueKey(Reports),
        enableAxisAnimation: false,
        title: ChartTitle(
          text: title,
        ),

        // ========================================================
        // TOOLTIP
        // ========================================================

        tooltipBehavior: tooltipBehavior,

        plotAreaBorderWidth: 0.0,

        plotAreaBorderColor:
        AppColors.greyshaded100,

        backgroundColor:
        AppColors.White,

        // ========================================================
        // NO DATA
        // ========================================================

        annotations: hasdata == "false"
            ? <CartesianChartAnnotation>[
          CartesianChartAnnotation(
            widget: SizedBox(
              width: 210,
              child: Center(
                child: Text(
                  nodatamessage ?? '',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ),
            coordinateUnit:
            CoordinateUnit.percentage,
            x: '60%',
            y: '30%',
            horizontalAlignment:
            ChartAlignment.center,
            verticalAlignment:
            ChartAlignment.center,
          ),
        ]
            : <CartesianChartAnnotation>[],

        // ========================================================
        // X AXIS
        // ========================================================

        primaryXAxis: isMonth
            ? CategoryAxis(
          title: AxisTitle(
            text: Xaxistitle,
          ),
          labelStyle: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          maximumLabels: 12,
          labelIntersectAction:
          AxisLabelIntersectAction.none,
          labelPlacement:
          LabelPlacement.onTicks,
          majorTickLines:
          const MajorTickLines(
            width: 0,
          ),
          majorGridLines:
          const MajorGridLines(
            width: 0,
          ),
        )
            : isDay
            ? NumericAxis(
          minimum: 0,
          maximum: 24,
          interval: 2,
          title: AxisTitle(
            text: Xaxistitle,
          ),
          labelStyle:
          const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          majorTickLines:
          const MajorTickLines(
            width: 0,
          ),
          majorGridLines:
          const MajorGridLines(
            width: 0,
          ),
          edgeLabelPlacement:
          EdgeLabelPlacement.shift,
        )
            : CategoryAxis(
          title: AxisTitle(
            text: Xaxistitle,
          ),
          labelStyle:
          const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          majorTickLines:
          const MajorTickLines(
            width: 0,
          ),
          majorGridLines:
          const MajorGridLines(
            width: 0,
          ),
          labelPlacement:
          LabelPlacement.onTicks,
          edgeLabelPlacement:
          EdgeLabelPlacement.shift,
        ),

        // ========================================================
        // Y AXIS
        // ========================================================

        primaryYAxis: NumericAxis(
          minimum: minY,
          maximum: maxY,
          interval: interval,
          title: AxisTitle(
            text: AppText.BPM,
          ),
          axisLine: const AxisLine(
            width: 1,
            color: AppColors.Grey,
          ),
          majorGridLines:
          const MajorGridLines(
            width: 0,
          ),
          minorGridLines:
          const MinorGridLines(
            width: 0,
          ),
          majorTickLines:
          const MajorTickLines(
            width: 0,
          ),
          labelStyle:
          const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),

          plotBands: [
            PlotBand(
              isVisible: true,
              start: targetHR.toDouble(),
              end: targetHR.toDouble(),
              borderWidth: 2,
              borderColor: Colors.green,
              text: '',
            ),
          ],
        ),

        // ========================================================
        // SERIES
        // ========================================================

        series: <CartesianSeries>[

          // ------------------------------------------------------
          // DAY SD
          // ------------------------------------------------------

          if (isDay &&
              sd_low != null &&
              sd_high != null &&
              sdChartData.isNotEmpty)
            SplineRangeAreaSeries<
                HeartRateData,
                num>(
              dataSource: sdChartData,
             // animationDuration: 0,

              xValueMapper:
                  (data, index) =>
                  _getDayHour(data),

              highValueMapper:
                  (data, index) =>
              sd_high,

              lowValueMapper:
                  (data, index) =>
              sd_low,

              color:
              Colors.red.withOpacity(0.2),

              enableTooltip: false,
            ),

          // ------------------------------------------------------
          // WEEK / MONTH / YEAR / MULTI-YEAR SD
          // ------------------------------------------------------

          if (!isDay &&
              sd_low != null &&
              sd_high != null &&
              chartData.length > 1)
            SplineRangeAreaSeries<
                HeartRateData,
                String>(
              dataSource: chartData,
             // animationDuration: 0,
              xValueMapper:
              xValueMapper,

              highValueMapper:
                  (data, index) =>
              sd_high,

              lowValueMapper:
                  (data, index) =>
              sd_low,

              color:
              Colors.red.withOpacity(0.2),

              enableTooltip: false,
            ),

          // ------------------------------------------------------
          // DAY HEART RATE
          // ------------------------------------------------------

          if (isDay)
            SplineSeries<
                HeartRateData,
                num>(
              name: AppText.HEART,

              dataSource: dayChartData,
              //animationDuration: 0,

              xValueMapper:
                  (data, index) =>
                  _getDayHour(data),

              yValueMapper:
                  (data, index) {
                if (data.heartrate == 0) {
                  return null;
                }

                return data.heartrate.toDouble();
              },

              emptyPointSettings:
              const EmptyPointSettings(
                mode: EmptyPointMode.gap,
              ),

              color:
              AppColors.Heartrate_color,

              markerSettings:
              const MarkerSettings(
                isVisible: true,
                height: 12,
                width: 12,
              ),
            ),

          // ------------------------------------------------------
          // WEEK / MONTH / YEAR / MULTI-YEAR
          // ------------------------------------------------------

          if (!isDay)
            SplineSeries<
                HeartRateData,
                String>(
              name: AppText.HEART,

              dataSource: chartData,
              //animationDuration: 0,

              xValueMapper:
              xValueMapper,

              yValueMapper:
                  (data, index) {
                if (data.heartrate == 0) {
                  return null;
                }

                return data.heartrate.toDouble();
              },

              emptyPointSettings:
              const EmptyPointSettings(
                mode: EmptyPointMode.gap,
              ),

              color:
              AppColors.Heartrate_color,

              markerSettings:
              const MarkerSettings(
                isVisible: true,
                height: 12,
                width: 12,
              ),
            ),
        ],
      ),
    );
  }



}
