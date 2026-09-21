import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:ui';
import 'package:azpire_new/Controller/bloodpressure_controller.dart';
import 'package:azpire_new/Model/bloodpressure_model.dart';
import 'package:azpire_new/View/profile.dart';
import 'package:azpire_new/menu/NavMneu.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/utils/appimages.dart';
import 'package:azpire_new/widgets/Appexithelper.dart';
import 'package:azpire_new/widgets/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_holo_date_picker/date_picker.dart';
import 'package:flutter_holo_date_picker/i18n/date_picker_i18n.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../utils/apptext.dart';
import '../utils/apptextstyle.dart';
import '../widgets/shimmer_effects.dart';
import 'package:azpire_new/widgets/disclaimers.dart';
import 'Dashboard_screen.dart';




class BloodPressureChartPage extends StatefulWidget {
  var name;

  var email, profile, noti_count;

  BloodPressureChartPage({Key? key, required this.name, required this.email, required this.profile, required this.noti_count,}) : super(key: key);
  @override
  State<BloodPressureChartPage> createState() => _BloodPressureChartPageState();
}
class _BloodPressureChartPageState extends State<BloodPressureChartPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;
  late Animation<double> _opacityAnimation;
  late TooltipBehavior _tooltipBehavior;

  double? diastolic_sd_low;
  double? systolic_sd_high;
  double? systolic_sd_low;
  double? diastolic_sd_high;
  var datetime;
  String currentTitle = 'Daily Blood Pressure Average';
  String Reports = 'Day';
  List<BloodPressureData> chartData = [];
  List<BloodPressureData> chartData1 = [];
  String selectedPeriod = 'Day';
  bool _isTextVisibleblue = false;
  bool _isTextVisibleorange = false;
  bool _isTextVisiblegreen = false;
  bool ismmHg220 = false;
  bool ismmhg80 = false;
  bool isLoading = false;
  int? target_sys, target_dys;
  String? mainDate; // Variable to store the fetched date
  String? mainDate1; // Variable to store the fetched date

  int? systolicValue; // Variable to store the systolic value
  int? diastolicValue;
  final BloodPressureController _bloodpressurecontroller = Get.put(BloodPressureController());
  DateTime? selectedDate;
  TextEditingController syscontroller = TextEditingController();
  TextEditingController diacontroller = TextEditingController();
  final _advancedDrawerController = AdvancedDrawerController();
  int? fromYear;
  int? toYear;
  int? fromMonth;
  int? toMonth;
  String yearPickerLabel = "Pick Years";
  String? Upto;
  String? username;
  var name;
  var email;
  var pofileimage;
  var noti_count;
  var user_id;
  String? hasdata; // Variable to store the fetched date
  String? nodatamessage;
  int _chartRequestId = 0;

  Future<void> loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString("name"); // or "username"
    });
  }



  // void simulateLoading(Future<void> Function() chartFunction) async {
  //   setState(() {
  //     isLoading = true;
  //   });
  //
  //   await Future.delayed(Duration(seconds: 2)); // Optional delay
  //   await chartFunction();
  //
  //   setState(() {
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
    )..repeat(reverse: true);

    _opacityAnimation = Tween<double>(
      begin: 1.0,
      end: 0.5,
    ).animate(_controller);

    selectedDate = DateTime.now();

    mainDate = DateFormat(
      'MMMM dd, yyyy',
    ).format(selectedDate!);

    mainDate1 = DateFormat(
      'MMMM dd, yyyy',
    ).format(selectedDate!);

    _tooltipBehavior = TooltipBehavior(
      enable: true,
      activationMode: ActivationMode.singleTap,
      shared: false,
      duration: 5000,
      textStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );

    Day_Chart();
  }
  double calculateStandardDeviation(List<double> values) {
    if (values.isEmpty) return 0.0;
    double mean = values.reduce((a, b) => a + b) / values.length;
    double sumSquaredDiffs = values
        .map((value) => (value - mean) * (value - mean))
        .reduce((a, b) => a + b);
    return sqrt(sumSquaredDiffs / values.length); // Standard deviation
  }


  void _toggleTextVisibility(String type) {
    setState(() {
      if (type == 'blue') {
        _isTextVisibleblue = !_isTextVisibleblue;
        _isTextVisibleorange = false;
        _isTextVisiblegreen = false;
      } else if (type == 'orange') {
        _isTextVisibleorange = !_isTextVisibleorange;
        _isTextVisibleblue = false;
        _isTextVisiblegreen = false;
      } else if (type == 'green') {
        _isTextVisiblegreen = !_isTextVisiblegreen;
        _isTextVisibleblue = false;
        _isTextVisibleorange = false;
      }
    });
  }


  void _toggletextinfo(bool is220Hmmg) {
    setState(() {
      if (is220Hmmg) {
        ismmHg220 = !ismmHg220;
        ismmhg80 = false;
      } else {
        ismmhg80 = !ismmhg80;
        ismmHg220 = false;
      }
    });
  }

  void _showInitialTooltip(int requestId) {
    if (!mounted || chartData1.isEmpty) {
      return;
    }

    // Find the FIRST point that contains actual BP data.
    int firstValidIndex = -1;

    for (int i = 0; i < chartData1.length; i++) {
      final data = chartData1[i];

      if (data.systolic != 0 || data.diastolic != 0) {
        firstValidIndex = i;
        break;
      }
    }

    if (firstValidIndex == -1) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || requestId != _chartRequestId) {
        return;
      }

      // ------------------------------------------------
      // SYSTOLIC TOOLTIP
      //
      // 0 = Systolic SD
      // 1 = Diastolic SD
      // 2 = Systolic
      // 3 = Diastolic
      // ------------------------------------------------

      _tooltipBehavior.showByIndex(
        2,
        firstValidIndex,
      );

      // Wait 3 seconds before showing Diastolic.
      Future.delayed(
        const Duration(seconds: 3),
            () {
          // State disposed OR another chart request started.
          if (!mounted || requestId != _chartRequestId) {
            return;
          }

          // ------------------------------------------------
          // DIASTOLIC TOOLTIP
          // ------------------------------------------------

          _tooltipBehavior.showByIndex(
            3,
            firstValidIndex,
          );
        },
      );
    });
  }

  // void _showInitialTooltip() {
  //   if (!mounted || chartData1.isEmpty) {
  //     return;
  //   }
  //
  //   // Find the FIRST point that contains actual BP data.
  //   int firstValidIndex = -1;
  //
  //   for (int i = 0; i < chartData1.length; i++) {
  //     final data = chartData1[i];
  //
  //     if (data.systolic != 0 || data.diastolic != 0) {
  //       firstValidIndex = i;
  //       break;
  //     }
  //   }
  //
  //   if (firstValidIndex == -1) {
  //     return;
  //   }
  //
  //   WidgetsBinding.instance.addPostFrameCallback((_) async {
  //     if (!mounted) return;
  //
  //     // ------------------------------------------------
  //     // SYSTOLIC TOOLTIP
  //     // Series index:
  //     // 0 = Systolic SD
  //     // 1 = Diastolic SD
  //     // 2 = Systolic
  //     // 3 = Diastolic
  //     // ------------------------------------------------
  //
  //     _tooltipBehavior.showByIndex(
  //       2,
  //       firstValidIndex,
  //     );
  //
  //     // Small delay so Syncfusion creates the second tooltip
  //     await Future.delayed(
  //       const Duration(seconds: 3),
  //     );
  //
  //     if (!mounted) return;
  //
  //     // ------------------------------------------------
  //     // DIASTOLIC TOOLTIP
  //     // ------------------------------------------------
  //
  //     _tooltipBehavior.showByIndex(
  //       3,
  //       firstValidIndex,
  //     );
  //   });
  // }



  @override
  void dispose() {
    _controller.dispose(); // Dispose the AnimationController
    super.dispose();
  }

  // String formatDateTime(String input) {
  //   try {
  //     input = input.trim().replaceAll('--', '-'); // Clean up if necessary
  //     DateTime dateTime = DateFormat("yyyy-MM-dd hh:mm a").parse(input);
  //     return DateFormat("MMM dd, yyyy HH:mm").format(
  //         dateTime); // "May 12, 2025 8.58 AM"
  //   } catch (e) {
  //     print("Error formatting date: $e");
  //     return input; // Fallback to raw input if parsing fails
  //   }
  // }

  String formatDateTime(String? input) {
    if (input == null || input.trim().isEmpty) {
      return '';
    }

    try {
      input = input.trim().replaceAll('--', '-');

      final dateTime =
      DateFormat("yyyy-MM-dd hh:mm a").parse(input);

      return DateFormat("MMM dd, yyyy HH:mm").format(dateTime);
    } catch (e) {
      print("Error formatting date: $e");
      return '';
    }
  }


  Future<void> Day_Chart() async {

    final int requestId = ++_chartRequestId;

    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    //if (mounted) setState(() => isLoading = true);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    try {
      final result = await _bloodpressurecontroller.Day_Chart(
          userId: user_id,
          date: DateFormat('yyyy-MM-dd').format(selectedDate ?? DateTime.now()),
          type: 'daily'
      );

      final String? recentRaw = result['recent_datetime'];
      final String formattedDate = recentRaw != null ? formatDateTime(recentRaw) : result['mainDate'];

      if (mounted) {
        setState(() {
          chartData1 = result['chartData'];
          hasdata=result["has_data"];
          nodatamessage=result["no_data_message"];
          // DESCENDING
          // Latest -> Oldest
          chartData = result['reversetable'];
          mainDate = formattedDate;
          systolicValue = result['dayBpSystolic'];
          diastolicValue = result['dayBpDiastolic'];
          target_sys = result['targetSystolic'];
          target_dys = result['targetDiastolic'];
          //chartData = result['chartData'];
          diastolic_sd_low = (result['diastolic_sd_low'] as num?)?.toDouble();
          systolic_sd_high = (result['systolic_sd_high'] as num?)?.toDouble();
          systolic_sd_low = (result['systolic_sd_low'] as num?)?.toDouble();
          diastolic_sd_high = (result['diastolic_sd_high'] as num?)?.toDouble();
        });
        //_showInitialTooltip();
        _showInitialTooltip(requestId);
      }
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      print('Error fetching BP Day Chart: $e');
    }finally {
      // if (mounted) setState(() => isLoading = false);
      if (!mounted || requestId != _chartRequestId) return;
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> Week_Chart() async {

    final int requestId = ++_chartRequestId;

    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    //if (mounted) setState(() => isLoading = true);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    try {
      final result = await _bloodpressurecontroller.Week_Chart(
          user_id,
          DateFormat('yyyy-MM-dd').format(selectedDate ?? DateTime.now())
      );

      final String? recentRaw = result['recent_datetime'];
      final String formattedDate = recentRaw != null
          ? formatDateTime(recentRaw)
          : 'No recent data';


      setState(() {
        chartData1 = result['chartData'];
        chartData = result['reversetable'];
        // chartData = result['chartData'];
        hasdata=result["has_data"];
        nodatamessage=result["no_data_message"];
        systolicValue = result['weekBpSystolic'];
        diastolicValue = result['weekBpDiastolic'];
        target_sys = result['targetSystolic'];
        target_dys = result['targetDiastolic'];
        mainDate = formattedDate;
        diastolic_sd_low = result['diastolic_sd_low'];
        systolic_sd_high = result['systolic_sd_high'];
        systolic_sd_low = result['systolic_sd_low'];
        diastolic_sd_high = result['diastolic_sd_high'];
      });
     // _showInitialTooltip();
      _showInitialTooltip(requestId);
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      print('Error loading BP weekly data: $e');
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
      final result = await _bloodpressurecontroller.Month_Chart(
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
        hasdata=result["has_data"];
        nodatamessage=result["no_data_message"];
        // chartData = result['chartData'];
        systolicValue = result['weekBpSystolic'];
        diastolicValue = result['weekBpDiastolic'];
        target_sys = result['targetSystolic'];
        target_dys = result['targetDiastolic'];
        mainDate = formattedDate;
        diastolic_sd_low = result['diastolic_sd_low'];
        systolic_sd_high = result['systolic_sd_high'];
        systolic_sd_low = result['systolic_sd_low'];
        diastolic_sd_high = result['diastolic_sd_high'];
      });
      //_showInitialTooltip();
      _showInitialTooltip(requestId);
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      print('Error loading BP Monthly data: $e');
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
      final result = await _bloodpressurecontroller.Year_Chart(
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
        hasdata=result["has_data"];
        nodatamessage=result["no_data_message"];
        systolicValue = result['weekBpSystolic'];
        diastolicValue = result['weekBpDiastolic'];
        target_sys = result['targetSystolic'];
        target_dys = result['targetDiastolic'];
        mainDate = formattedDate;
        diastolic_sd_low = result['diastolic_sd_low'];
        systolic_sd_high = result['systolic_sd_high'];
        systolic_sd_low = result['systolic_sd_low'];
        diastolic_sd_high = result['diastolic_sd_high'];
      });
     // _showInitialTooltip();
      _showInitialTooltip(requestId);
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      print('Error loading BP Yearly data: $e');
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      setState(() => isLoading = false);
    }
  }

  Future<void> MultiYear_Chart() async {

    final int requestId = ++_chartRequestId;

    if (!mounted) return;

    setState(() => isLoading = true);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    if (toYear == null) {
      print('toYear is null. Cannot call API.');
      return;
    }

    try {
      final result = await _bloodpressurecontroller.MultiYear_Chart(
        user_id,
        toYear!,  // Only pass toYear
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
        hasdata=result["has_data"];
        nodatamessage=result["no_data_message"];
        systolicValue = result['weekBpSystolic'];
        diastolicValue = result['weekBpDiastolic'];
        target_sys = result['targetSystolic'];
        target_dys = result['targetDiastolic'];
        systolic_sd_high = (result['systolic_sd_high'] as num?)?.toDouble();
        systolic_sd_low = (result['systolic_sd_low'] as num?)?.toDouble();
        diastolic_sd_high = (result['diastolic_sd_high'] as num?)?.toDouble();
        diastolic_sd_low = (result['diastolic_sd_low'] as num?)?.toDouble();
        mainDate = formattedDate;
      });
      //_showInitialTooltip();
      _showInitialTooltip(requestId);
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      print('Error loading BP Multi Yearly data: $e');
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      setState(() => isLoading = false);
    }
  }

  String makePossessive(String? name) {
    if (name == null || name.trim().isEmpty) return '';
    name = name.trim();
    if (name.endsWith('s') || name.endsWith('S')) {
      return "$name'";  // Chris → Chris'
    } else {
      return "$name's"; // Amelia → Amelia's
    }
  }


  // ============================================================
  // PERIOD NAVIGATION
  // ============================================================

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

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
        return selected.year == now.year;
      case 'Multi-Year':
        return selected.year == now.year;
      default:
        return true;
    }
  }

  Future<void> _goToPreviousPeriod() async {
    final current = selectedDate ?? DateTime.now();
    DateTime newDate;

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
      _updateDateLabel();
    });

    await _loadSelectedPeriod();
  }

  Future<void> _goToNextPeriod() async {
    if (_isCurrentPeriod()) return;

    final current = selectedDate ?? DateTime.now();
    final now = DateTime.now();
    DateTime newDate;

    switch (Reports) {
      case 'Day':
        newDate = current.add(const Duration(days: 1));
        if (newDate.isAfter(_dateOnly(now))) {
          newDate = _dateOnly(now);
        }
        break;
      case 'Week':
        newDate = current.add(const Duration(days: 7));
        if (_startOfWeek(newDate).isAfter(_startOfWeek(now))) {
          newDate = now;
        }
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
        if (newDate.year > now.year) {
          newDate = DateTime(now.year, now.month, now.day);
        }
        break;
      default:
        return;
    }

    setState(() {
      selectedDate = newDate;
      _updateDateLabel();
    });

    await _loadSelectedPeriod();
  }

  void _updateDateLabel() {
    final date = selectedDate ?? DateTime.now();

    if (Reports == 'Multi-Year') {
      yearPickerLabel = DateFormat('yyyy').format(date);
    } else if (Reports == 'Day' || Reports == 'Week') {
      mainDate = DateFormat('MMMM dd, yyyy').format(date);
    } else {
      mainDate = DateFormat('MMMM-yyyy').format(date);
    }
  }

  Future<void> _loadSelectedPeriod() async {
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
        toYear = selectedDate?.year ?? DateTime.now().year;
        Upto = toYear.toString();
        yearPickerLabel = toYear.toString();
        await MultiYear_Chart();
        break;
    }
  }
  Future<void> _openDatePicker() async {
    if (Reports == 'Multi-Year') {
      final pickedYear =
      await DatePicker.showSimpleDatePicker(
        context,
        initialDate: selectedDate ?? DateTime.now(),
        firstDate: DateTime(1960),
        lastDate: DateTime.now(),
        dateFormat: "yyyy",
        locale: DateTimePickerLocale.en_us,
        looping: false,
        titleText: 'Select End Year',
      );

      if (pickedYear != null) {
        setState(() {
          selectedDate = pickedYear;
          toYear = pickedYear.year;
          Upto = pickedYear.year.toString();
          yearPickerLabel = Upto!;
        });
        await MultiYear_Chart();
      }
    } else {
      final dateFormatString =
      (Reports == 'Day' || Reports == 'Week')
          ? "MMMM dd, yyyy"
          : "MMMM-yyyy";

      final datePicked =
      await DatePicker.showSimpleDatePicker(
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
          _updateDateLabel();
        });
        // Keep Reports unchanged: Week stays Week,
        // Year stays Year, etc.
        await _loadSelectedPeriod();
      }
    }








  }
  @override
  Widget build(BuildContext context) {
    // final tableData = chartData.where((data) {
    //   return data.systolic != 0 || data.diastolic != 0;
    // }).toList();
    var tableData = chartData.where((data) {
      return data.systolic != 0 || data.diastolic != 0;
    }).toList();

// Week table: Latest day → Oldest day
//     if (Reports == 'Week') {
//       tableData = tableData.reversed.toList();
//     }
    Size size = MediaQuery
        .of(context)
        .size;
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
        child:AdvancedDrawer(
          controller: _advancedDrawerController,
          backdropColor: Colors.grey.shade100,
          drawer: NavMenu(name: widget.name, email : widget.email, profile:widget.profile, noti_count: widget.noti_count, ),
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
                child: SingleChildScrollView(
                    child:
                    Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Container(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              AppText.BP_heading,
                              textAlign: TextAlign.center,
                              style: Apptextstyle.s18wbap.copyWith(color: AppColors.White),
                            )
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Container(
                          width: double.infinity,
                          // height: 50, // give it a fixed height
                          child: Column(
                            children: [
                              Align(
                                alignment: Alignment.center,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // DAY, WEEK, MONTH, YEAR ROW
                                    Container(
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          GestureDetector(
                                            child: Text(
                                              AppText.day,
                                              style: Reports == 'Day'
                                                  ? Apptextstyle.s16wncR
                                                  : Apptextstyle.s16wncG,
                                            ),
                                            onTap: () {
                                              setState(() {
                                                //selectedPeriod = 'Day';
                                                currentTitle =
                                                'Daily Blood Pressure Average';
                                                Reports = 'Day';
                                              });
                                              //simulateLoading(Day_Chart);
                                               Day_Chart();
                                            },
                                          ),
                                          SizedBox(width: 20),
                                          GestureDetector(
                                            child: Text(
                                              AppText.week,
                                              style: Reports == 'Week'
                                                  ? Apptextstyle.s16wncR
                                                  : Apptextstyle.s16wncG,
                                            ),
                                            onTap: () {
                                              setState(() {
                                                // selectedPeriod = 'Week';
                                                currentTitle =
                                                'Weekly Blood Pressure Average';
                                                Reports = 'Week';
                                              });
                                              //simulateLoading(Week_Chart);
                                              Week_Chart();
                                            },
                                          ),
                                          SizedBox(width: 20),
                                          GestureDetector(
                                            child: Text(
                                              AppText.month,
                                              style: Reports == 'Month'
                                                  ? Apptextstyle.s16wncR
                                                  : Apptextstyle.s16wncG,
                                            ),
                                            onTap: () {
                                              setState(() {
                                                //selectedPeriod = 'Month';
                                                currentTitle =
                                                'Monthly Blood Pressure Average';
                                                Reports = 'Month';
                                              });
                                              //simulateLoading(Month_Chart);
                                              Month_Chart();
                                            },
                                          ),
                                          SizedBox(width: 20),
                                          GestureDetector(
                                            child: Text(
                                              AppText.year,
                                              style: Reports == 'Year'
                                                  ? Apptextstyle.s16wncR
                                                  : Apptextstyle.s16wncG,
                                            ),
                                            onTap: () {
                                              setState(() {
                                                // selectedPeriod = 'Year';
                                                currentTitle =
                                                'Yearly Blood Pressure Average';
                                                Reports = 'Year';
                                              });
                                              //simulateLoading(Year_Chart);
                                              Year_Chart();
                                            },
                                          ),
                                          SizedBox(width: 20),
                                          GestureDetector(
                                            child: Text(
                                              AppText.multiyear,
                                              style: Reports == 'Multi-Year'
                                                  ? Apptextstyle.s16wncR
                                                  : Apptextstyle.s16wncG,
                                            ),
                                            onTap: () {
                                              setState(() {
                                                currentTitle = 'Multi-Year Blood Pressure Average';
                                                Reports = 'Multi-Year';
                                                // 👉 INITIALIZE DEFAULT YEAR PICKER LABEL
                                                final now = DateTime.now();
                                                // fromYear = now.year;
                                                toYear = now.year;
                                                yearPickerLabel =
                                                "${DateFormat('yyyy').format(DateTime(toYear!))}";
                                              });

                                              //simulateLoading(MultiYear_Chart);
                                              MultiYear_Chart();
                                            },
                                          ),

                                        ],
                                      ),
                                    ),

                                    const SizedBox(height: 10),
                                    // Space between filter and date picker
                                    // DATE PICKER BELOW THE FILTER ROW
                                    Row( mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [ // LEFT
                                        GestureDetector(
                                          onTap: isLoading ? null :
                                          _goToPreviousPeriod,
                                          child: const Icon( Icons.chevron_left, size: 34,
                                            color: Colors.black, ), ), const SizedBox(width: 15),
                                        // DATE PICKER
                                        GestureDetector( onTap: isLoading ? null : _openDatePicker, child: Container( decoration: BoxDecoration( color: AppColors.othersT, borderRadius: BorderRadius.circular(8), ), padding: const EdgeInsets.symmetric( horizontal: 14, vertical: 9, ), child: Row( mainAxisSize: MainAxisSize.min, children: [
                                          Text(
                                            Reports == 'Multi-Year'
                                                ? yearPickerLabel
                                                : selectedDate != null
                                                ? ((Reports == 'Day' || Reports == 'Week')
                                                ? DateFormat('MMMM dd, yyyy').format(selectedDate!)
                                                : DateFormat('MMMM-yyyy').format(selectedDate!))
                                                : "",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(width: 4), const Icon( Icons.arrow_drop_down, color: Colors.white, ), ], ), ), ), const SizedBox(width: 15), // RIGHT//
                                        // if (!_isCurrentPeriod())
                                        //   GestureDetector(
                                        //   onTap: isLoading ? null : _goToNextPeriod,
                                        //   child: const
                                        //   Icon( Icons.chevron_right, size: 34, color: Colors.black, ),
                                        //   )
                                        // else const SizedBox( width: 34, ),
                                        GestureDetector(
                                          onTap: (!_isCurrentPeriod() && !isLoading)
                                              ? _goToNextPeriod
                                              : null,
                                          child: Icon(
                                            Icons.chevron_right,
                                            size: 34,
                                            color: _isCurrentPeriod()
                                                ? Colors.grey
                                                : Colors.black,
                                          ),
                                        ),



                                      ], ),
                                    // const SizedBox(height: 10),
                                    //hasdata=="false"?Text(nodatamessage!):SizedBox()
                                  ],
                                ),
                              ),

                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 25,
                      ),

                      // if (isLoading)
                      //   Shimmer.fromColors(
                      //     baseColor: Colors.grey[300]!,
                      //     highlightColor: Colors.grey[100]!,
                      //     child: Container(
                      //       width: double.infinity,
                      //       height: MediaQuery
                      //           .of(context)
                      //           .size
                      //           .height * 0.40,
                      //       color: Colors.white,
                      //     ),
                      //   )
                      // else if (Reports == "Day")
                      //   buildBloodPressureChart(
                      //     context: context,
                      //     title: 'Blood Pressure for this Day',
                      //     chartData: chartData1,
                      //     targetSystolic: target_sys?.toInt() ?? 120,
                      //     targetDiastolic: target_dys?.toInt() ?? 80,
                      //     xValueMapper: (data, _) => data.day,
                      //     minY: 60,
                      //     maxY: 200,
                      //     interval: 20,
                      //     Xaxistitle: 'Time of Day',
                      //     isMonth: false,
                      //     hasdata: hasdata!,
                      //     nodatamessage: nodatamessage,
                      //     // onPrevious: _goToPreviousPeriod,
                      //     //onNext: _goToNextPeriod,
                      //     // showNextArrow: !_isCurrentPeriod(),
                      //   )
                      // else if (Reports == "Week")
                      //     buildBloodPressureChart(
                      //       context: context,
                      //       title: 'Avg Daily Blood Pressure',
                      //       chartData: chartData1,
                      //       targetSystolic: target_sys?.toInt() ?? 120,
                      //       targetDiastolic: target_dys?.toInt() ?? 80,
                      //       xValueMapper: (data, _) => data.day,
                      //       minY: 60,
                      //       maxY: 200,
                      //       interval: 20,
                      //       Xaxistitle: 'Days',
                      //       isMonth: false,
                      //       hasdata: hasdata!,
                      //       nodatamessage: nodatamessage,
                      //       //onPrevious: _goToPreviousPeriod,
                      //       // onNext: _goToNextPeriod,
                      //       //showNextArrow: !_isCurrentPeriod(),
                      //     )
                      //   else if (Reports == "Month")
                      //       buildBloodPressureChart(
                      //         context: context,
                      //         title: 'Avg Weekly Blood Pressure',
                      //         chartData: chartData1,
                      //         targetSystolic: target_sys?.toInt() ?? 120,
                      //         targetDiastolic: target_dys?.toInt() ?? 80,
                      //         xValueMapper: (data, _) => data.months,
                      //         minY: 60,
                      //         maxY: 200,
                      //         interval: 20,
                      //         Xaxistitle: 'Weeks',
                      //         isMonth: false,
                      //         hasdata: hasdata!,
                      //         nodatamessage: nodatamessage,
                      //         // onPrevious: _goToPreviousPeriod,
                      //         // onNext: _goToNextPeriod,
                      //         //showNextArrow: !_isCurrentPeriod(),
                      //       )
                      //     else if (Reports == "Year")
                      //         buildBloodPressureChart(
                      //           context: context,
                      //           chartData: chartData1,
                      //           targetSystolic: target_sys?.toInt() ?? 120,
                      //           targetDiastolic: target_dys?.toInt() ?? 80,
                      //           xValueMapper: (data, _) => data.months,
                      //           minY: 60,
                      //           maxY: 200,
                      //           interval: 20,
                      //           Xaxistitle: 'Months',
                      //           title: 'Avg Monthly Blood Pressure',
                      //           isMonth: true,
                      //           hasdata: hasdata!,
                      //           nodatamessage: nodatamessage,
                      //           //onPrevious: _goToPreviousPeriod,
                      //           // onNext: _goToNextPeriod,
                      //           //showNextArrow: !_isCurrentPeriod(),
                      //         )
                      //       else if (Reports == "Multi-Year")
                      //           buildBloodPressureChart(
                      //             context: context,
                      //             chartData: chartData1,
                      //             targetSystolic: target_sys?.toInt() ?? 120,
                      //             targetDiastolic: target_dys?.toInt() ?? 80,
                      //             xValueMapper: (data, _) => data.Year,
                      //             minY: 60,
                      //             maxY: 200,
                      //             interval: 20,
                      //             Xaxistitle: 'Years',
                      //             title: 'Avg Yearly Blood Pressure',
                      //             isMonth: false,
                      //            // hasdata: hasdata!,
                      //             hasdata: hasdata ?? "false",
                      //             nodatamessage: nodatamessage,
                      //             //onPrevious: _goToPreviousPeriod,
                      //             //onNext: _goToNextPeriod,
                      //             //showNextArrow: !_isCurrentPeriod(),
                      //           ),
                      Stack(
                        children: [
                           if (Reports == "Day")
                            buildBloodPressureChart(
                              context: context,
                              title: 'Blood Pressure for this Day',
                              chartData: chartData1,
                              targetSystolic: target_sys?.toInt() ?? 120,
                              targetDiastolic: target_dys?.toInt() ?? 80,
                              xValueMapper: (data, _) => data.day,
                              minY: 60,
                              maxY: 200,
                              interval: 20,
                              Xaxistitle: 'Time of Day',
                              isMonth: false,
                              hasdata: hasdata ?? "false",
                              //hasdata: hasdata!,
                              nodatamessage: nodatamessage,
                              // onPrevious: _goToPreviousPeriod,
                              //onNext: _goToNextPeriod,
                              // showNextArrow: !_isCurrentPeriod(),
                            )
                          else if (Reports == "Week")
                              buildBloodPressureChart(
                                context: context,
                                title: 'Avg Daily Blood Pressure',
                                chartData: chartData1,
                                targetSystolic: target_sys?.toInt() ?? 120,
                                targetDiastolic: target_dys?.toInt() ?? 80,
                                xValueMapper: (data, _) => data.day,
                                minY: 60,
                                maxY: 200,
                                interval: 20,
                                Xaxistitle: 'Days',
                                isMonth: false,
                                hasdata: hasdata!,
                                nodatamessage: nodatamessage,
                                //onPrevious: _goToPreviousPeriod,
                                // onNext: _goToNextPeriod,
                                //showNextArrow: !_isCurrentPeriod(),
                              )
                            else if (Reports == "Month")
                                buildBloodPressureChart(
                                  context: context,
                                  title: 'Avg Weekly Blood Pressure',
                                  chartData: chartData1,
                                  targetSystolic: target_sys?.toInt() ?? 120,
                                  targetDiastolic: target_dys?.toInt() ?? 80,
                                  xValueMapper: (data, _) => data.months,
                                  minY: 60,
                                  maxY: 200,
                                  interval: 20,
                                  Xaxistitle: 'Weeks',
                                  isMonth: false,
                                  hasdata: hasdata!,
                                  nodatamessage: nodatamessage,
                                  // onPrevious: _goToPreviousPeriod,
                                  // onNext: _goToNextPeriod,
                                  //showNextArrow: !_isCurrentPeriod(),
                                )
                              else if (Reports == "Year")
                                  buildBloodPressureChart(
                                    context: context,
                                    chartData: chartData1,
                                    targetSystolic: target_sys?.toInt() ?? 120,
                                    targetDiastolic: target_dys?.toInt() ?? 80,
                                    xValueMapper: (data, _) => data.months,
                                    minY: 60,
                                    maxY: 200,
                                    interval: 20,
                                    Xaxistitle: 'Months',
                                    title: 'Avg Monthly Blood Pressure',
                                    isMonth: true,
                                    hasdata: hasdata!,
                                    nodatamessage: nodatamessage,
                                    //onPrevious: _goToPreviousPeriod,
                                    // onNext: _goToNextPeriod,
                                    //showNextArrow: !_isCurrentPeriod(),
                                  )
                                else if (Reports == "Multi-Year")
                                    buildBloodPressureChart(
                                      context: context,
                                      chartData: chartData1,
                                      targetSystolic: target_sys?.toInt() ?? 120,
                                      targetDiastolic: target_dys?.toInt() ?? 80,
                                      xValueMapper: (data, _) => data.Year,
                                      minY: 60,
                                      maxY: 200,
                                      interval: 20,
                                      Xaxistitle: 'Years',
                                      title: 'Avg Yearly Blood Pressure',
                                      isMonth: false,
                                      // hasdata: hasdata!,
                                      hasdata: hasdata ?? "false",
                                      nodatamessage: nodatamessage,
                                      //onPrevious: _goToPreviousPeriod,
                                      //onNext: _goToNextPeriod,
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
                                  height: MediaQuery.of(context).size.height * 0.40,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(
                        height: 30,
                      ),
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(height: 10),

                              // ─────────── Row 1: SYSTOLIC ───────────
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: size.width * 0.4,
                                    child: Row(
                                      children: [
                                        Container(
                                          width: size.width * 0.1,
                                          height: 10,
                                          color: AppColors.systolic_color,
                                        ),
                                        SizedBox(width: 5),
                                        Expanded(
                                          child: Text(
                                            AppText.SYSTOLIC,
                                            style: Apptextstyle.s11wbcB,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  SizedBox(
                                    width: size.width * 0.4,
                                    child: Row(
                                      children: [
                                        Container(
                                          width: size.width * 0.1,
                                          height: 10,
                                          decoration: BoxDecoration(
                                            color: Color(0xFFd9d9ff),
                                            border: Border.all(color: AppColors.systolic_color, width: 1),
                                          ),
                                        ),
                                        SizedBox(width: 5),
                                        Expanded(
                                          child: Text(
                                            AppText.std,
                                            style: Apptextstyle.s11wbcB,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: 10),

                              // ─────────── Row 2: DIASTOLIC ───────────
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: size.width * 0.4,
                                    child: Row(
                                      children: [
                                        Container(
                                          width: size.width * 0.1,
                                          height: 10,
                                          color: AppColors.diastolic_color,
                                        ),
                                        SizedBox(width: 5),
                                        Expanded(
                                          child: Text(
                                            AppText.DIASTOLIC,
                                            style: Apptextstyle.s11wbcB,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  SizedBox(
                                    width: size.width * 0.4,
                                    child: Row(
                                      children: [
                                        Container(
                                          width: size.width * 0.1,
                                          height: 10,
                                          decoration: BoxDecoration(
                                            color: Color(0xFFfddcc9),
                                            border: Border.all(color: AppColors.diastolic_color, width: 1),
                                          ),
                                        ),
                                        SizedBox(width: 5),
                                        Expanded(
                                          child: Text(
                                            AppText.std,
                                            style: Apptextstyle.s11wbcB,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 10),
                              // ─────────── Row 3: TARGET + INFO ───────────
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: size.width * 0.4,
                                    child: Row(
                                      children: [
                                        Container(
                                          width: size.width * 0.1,
                                          height: 10,
                                          color: AppColors.target_color,
                                        ),
                                        SizedBox(width: 5),
                                        Expanded(
                                          child: Text(
                                            AppText.target,
                                            style: Apptextstyle.s11wbcB,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  SizedBox(
                                    width: size.width * 0.4,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        AnimatedSize(
                                          duration: Duration(milliseconds: 300),
                                          curve: Curves.easeInOut,
                                          child: AnimatedOpacity(
                                            opacity: _isTextVisibleblue ? 1.0 : 0.0,
                                            duration: Duration(milliseconds: 300),
                                            child: _isTextVisibleblue
                                                ? Padding(
                                              padding: const EdgeInsets.only(bottom: 5),
                                              child: Text(
                                                AppText.bp_blue_info1,
                                                style: Apptextstyle.s12wncB,
                                                textAlign: TextAlign.left,
                                              ),
                                            )
                                                : SizedBox.shrink(),
                                          ),
                                        ),
                                        AnimatedSize(
                                          duration: Duration(milliseconds: 300),
                                          curve: Curves.easeInOut,
                                          child: AnimatedOpacity(
                                            opacity: _isTextVisibleorange ? 1.0 : 0.0,
                                            duration: Duration(milliseconds: 300),
                                            child: _isTextVisibleorange
                                                ? Text(
                                              AppText.bp_orange_info2,
                                              style: Apptextstyle.s12wncB,
                                              textAlign: TextAlign.left,
                                            )
                                                : SizedBox.shrink(),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              // ✅ Bottom Spacing
                              SizedBox(height: 10),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 30),
                      systolicValue == null
                          ? Padding(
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
                      )
                          : Padding(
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
                                    SizedBox(
                                      height: 10,
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 5),
                                      child: Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          SizedBox(
                                            width: 5,
                                          ),
                                          Row(
                                            children: [
                                              Text(
                                                AppText.mostrecent,
                                                style: Apptextstyle.s13wbcB,
                                              ),
                                              SizedBox(
                                                width: 5,
                                              ),
                                              Text(
                                                  mainDate1 ??
                                                      ' ',
                                                  // Default value if no data is available
                                                  style: Apptextstyle.s14wbcB
                                              ),
                                            ],
                                          )
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: 15,
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        // Systolic Row
                                        Padding(
                                            padding: EdgeInsets.only(left: 17),
                                            child: Text(
                                                AppText.SYSTOLIC,
                                                style: Apptextstyle.s12wncB
                                            )
                                        ),
                                        // SizedBox(width: 125), // Space between label and value
                                        Padding(
                                          padding: const EdgeInsets.only(right: 15),
                                          child: Row(
                                            children: [
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 8),
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                    color:AppColors.systolic_color,
                                                    // Border color for Systolic
                                                    width: 1.0,
                                                  ),
                                                  borderRadius: BorderRadius.circular(
                                                      5), // Optional: Rounded corners
                                                ),
                                                child: Text(
                                                    systolicValue != null
                                                        ? '$systolicValue mmHg'
                                                        : ' ',
                                                    // Default value if no data is available
                                                    style: Apptextstyle.s13wbcO
                                                ),
                                              ),
                                              SizedBox(
                                                  width:
                                                  15),
                                              // Space between value and info icon
                                              Column(
                                                mainAxisAlignment:
                                                MainAxisAlignment.center,
                                                children: [
                                                  GestureDetector(
                                                      onTap: () =>
                                                          _toggletextinfo(true),
                                                      // Toggle text on icon click
                                                      child: Icon(
                                                        Icons.info_outline_rounded,
                                                        color: ismmHg220
                                                            ? AppColors.systolic_color
                                                            : AppColors.info_changing,
                                                      )
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    // SizedBox(height: 18),
                                    AnimatedSize(
                                      duration: Duration(milliseconds: 300),
                                      curve: Curves.easeInOut,
                                      child: AnimatedOpacity(
                                        opacity: ismmHg220 ? 1.0 : 0.0,
                                        duration: Duration(milliseconds: 300),
                                        child: ismmHg220
                                            ? Padding(
                                          padding: const EdgeInsets.all(10),
                                          child: Text(
                                            AppText.bpinfo3,
                                            style: TextStyle(fontSize: 12.0),
                                            textAlign: TextAlign.left,
                                          ),
                                        )
                                            : SizedBox.shrink(),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 18,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 17),
                                      child: Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            AppText.DIASTOLIC,
                                            style: TextStyle(fontSize: 12.0),
                                          ),
                                          // SizedBox(width: 125), // Space between label and value
                                          Padding(
                                            padding: const EdgeInsets.only(right: 15),
                                            child: Row(
                                              children: [
                                                Container(
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 8),
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                      color: AppColors.diastolic_color,
                                                      //orange, // Border color for Systolic
                                                      width: 1.0,
                                                    ),
                                                    borderRadius: BorderRadius.circular(
                                                        5), // Optional: Rounded corners
                                                  ),
                                                  child: Text(
                                                      diastolicValue != null
                                                          ? '$diastolicValue mmHg'
                                                          : '80 mmHg',
                                                      // Default value if no data is available
                                                      style: Apptextstyle.s13wbcOr
                                                  ),
                                                ),
                                                SizedBox(width: 15),
                                                Column(
                                                  mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                                  children: [
                                                    GestureDetector(
                                                      onTap: () =>
                                                          _toggletextinfo(false),
                                                      // Toggle text on icon click
                                                      child: Icon(
                                                          Icons.info_outline_rounded,
                                                          color: ismmhg80
                                                              ? AppColors.diastolic_color
                                                              : AppColors.info_changing),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                    AnimatedSize(
                                      duration: Duration(milliseconds: 300),
                                      curve: Curves.easeInOut,
                                      child: AnimatedOpacity(
                                        opacity: ismmhg80 ? 1.0 : 0.0,
                                        duration: Duration(milliseconds: 300),
                                        child: ismmhg80
                                            ? Padding(
                                          padding: const EdgeInsets.all(10),
                                          child: Text(
                                            AppText.bpinfo4,
                                            style: Apptextstyle.s12wncB,
                                            textAlign: TextAlign.left,
                                          ),
                                        )
                                            : SizedBox.shrink(),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 10,
                                    )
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
                                    children: [
                                      Opacity(
                                        opacity: _opacityAnimation.value,
                                        child: Container(
                                          width: 45,
                                          height: 45,
                                          decoration: BoxDecoration(
                                            color:AppColors.systolic_color,
                                            shape: BoxShape
                                                .rectangle, // Apply the opacity to the container
                                            // Background color remains constant
                                          ),
                                        ),
                                      ),
                                      Container(
                                        width: 45,
                                        height: 45,
                                        decoration: BoxDecoration(
                                          image: DecorationImage(
                                            image: AssetImage(
                                                Appimages.bp_logo),
                                            fit: BoxFit.cover, // Image remains static
                                          ),
                                        ),
                                      )
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20),
                      isLoading
                          ? Center(
                        child: Image.asset(
                          Appimages.applogo,
                          height: size.height * 0.07,
                          fit: BoxFit.contain,
                        ),
                      )
                          : Padding(
                        padding: EdgeInsets.only(left: 20, right: 10, bottom: 10),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white, // Card background color
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: Colors.grey.shade500,
                              width: 1.0,
                            ),
                          ),
                          child: Card(
                            color: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5)),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Padding(
                                      padding:
                                      const EdgeInsets.only(top: 20, bottom: 15),
                                      child: Text(
                                        currentTitle,
                                        style: TextStyle(
                                            color:  AppColors.othersT,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          Reports,
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.othersT),
                                          overflow: TextOverflow
                                              .ellipsis, // Add this line to handle overflow
                                        ),
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              AppText.DIFF,
                                              style: Apptextstyle.s13wbcothers,
                                              overflow: TextOverflow
                                                  .ellipsis, // Add this line to handle overflow
                                            ),
                                            Text(AppText.MMHG,
                                                style: Apptextstyle.s13wbcothers)
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  // child: ListView.builder(
                                  //   shrinkWrap: true,
                                  //   physics: NeverScrollableScrollPhysics(),
                                  //   //itemCount: chartData.length,
                                  //   itemCount: tableData.length,
                                  //   itemBuilder: (context, index) {
                                  //     final item = tableData[index];
                                  //     return Padding(
                                  //       padding: const EdgeInsets.all(8.0),
                                  //       child: Column(
                                  //         children: [
                                  //           Row(
                                  //             mainAxisAlignment:
                                  //             MainAxisAlignment.spaceBetween,
                                  //             crossAxisAlignment:
                                  //             CrossAxisAlignment.center,
                                  //             children: [
                                  //               Text(
                                  //                 Reports == 'Month'
                                  //                     ?
                                  //                 chartData[index].months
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
                                  //               Padding(
                                  //                 padding: const EdgeInsets.only(
                                  //                     right: 10),
                                  //                 child: Text(
                                  //                   '${chartData[index]
                                  //                       .systolic}/${chartData[index]
                                  //                       .diastolic}',
                                  //                   overflow: TextOverflow.ellipsis,
                                  //                   style: TextStyle(
                                  //                       fontSize: 12
                                  //                   ),
                                  //                 ),
                                  //               ),
                                  //             ],
                                  //           ),
                                  //           Divider()
                                  //         ],
                                  //       ),
                                  //     );
                                  //   },
                                  // ),
                                  child:ListView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: tableData.length,
                                    itemBuilder: (context, index) {
                                      final item = tableData[index];

                                      return Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Column(
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              crossAxisAlignment: CrossAxisAlignment.center,
                                              children: [
                                                Text(
                                                  Reports == 'Month'
                                                      ? item.months
                                                      : Reports == 'Year'
                                                      ? DateFormat("MMM").format(item.date)
                                                      : Reports == 'Multi-Year'
                                                      ? DateFormat("yyyy").format(item.date)
                                                      : Reports == 'Day'
                                                      ? DateFormat('MMM dd, yyyy HH:mm')
                                                      .format(item.date)
                                                      : item.day,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                  ),
                                                ),

                                                Padding(
                                                  padding: const EdgeInsets.only(right: 10),
                                                  child: Text(
                                                    '${item.systolic}/${item.diastolic}',
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 12,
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
                      ),
                    ]
                    )
                ),
              )
          ),
        )
    );


  }


  Widget buildBloodPressureChart({
    required BuildContext context,
    required String title,
    required String Xaxistitle,
    required List<BloodPressureData> chartData,
    required int targetSystolic,
    required int targetDiastolic,
    required String Function(BloodPressureData, int) xValueMapper,
    required bool isMonth,
    required String hasdata,
    String? nodatamessage,
    double maxY = 200,
    double minY = 60,
    double interval = 20,
  }) {




    final screenSize = MediaQuery.of(context).size;

    final portraitHeight = screenSize.height > screenSize.width
        ? screenSize.height
        : screenSize.width;

    final chartHeight = portraitHeight * 0.4;

    final xStart = chartData.isNotEmpty
        ? xValueMapper(chartData.first, 0)
        : '';

    final xEnd = chartData.isNotEmpty
        ? xValueMapper(
      chartData.last,
      chartData.length - 1,
    )
        : '';

    final targetSystolicPoints = [
      TargetLinePoint(
        xStart,
        targetSystolic.toDouble(),
      ),
      TargetLinePoint(
        xEnd,
        targetSystolic.toDouble(),
      ),
    ];

    final targetDiastolicPoints = [
      TargetLinePoint(
        xStart,
        targetDiastolic.toDouble(),
      ),
      TargetLinePoint(
        xEnd,
        targetDiastolic.toDouble(),
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
      ),
      width: double.infinity,
      height: chartHeight,
      child: SfCartesianChart(
        title: ChartTitle(
          text: title,
        ),

        // ----------------------------------------------------------
        // NO DATA MESSAGE INSIDE SfCartesianChart
        // ----------------------------------------------------------
        annotations: hasdata == "false"
            ? <CartesianChartAnnotation>[
          CartesianChartAnnotation(
            widget: SizedBox(
              width: 210,
              child:
              Center(
                child: Text(
                  nodatamessage ?? '',
                  //textAlign: TextAlign.center,
                  style:  TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade700,
                    //color: Colors.grey,
                  ),
                ),
              ),
            ),
            coordinateUnit: CoordinateUnit.percentage,
            x: '60%',
            y: '30%',
            horizontalAlignment: ChartAlignment.center,
            verticalAlignment: ChartAlignment.center,
          ),
        ]
            : <CartesianChartAnnotation>[],
        // annotations: hasdata == "false"
        //     ? <CartesianChartAnnotation>[
        //   CartesianChartAnnotation(
        //     widget: Padding(
        //       padding: const EdgeInsets.all(49.0),
        //       child: Container(
        //         child: Text(
        //           nodatamessage ?? '',
        //           textAlign: TextAlign.center,
        //           style: const TextStyle(
        //             fontSize: 12,
        //             fontWeight: FontWeight.bold,
        //             color: Colors.grey,
        //           ),
        //         ),
        //       ),
        //     ),
        //     coordinateUnit: CoordinateUnit.percentage,
        //     x: '50%',
        //     y: '50%',
        //   ),
        // ]
        //     : <CartesianChartAnnotation>[],
        tooltipBehavior: _tooltipBehavior,


        plotAreaBorderWidth: 0.0,
        plotAreaBorderColor: Colors.grey.shade100,
        backgroundColor: Colors.white,

        // ----------------------------------------------------------
        // X AXIS
        // ----------------------------------------------------------
        primaryXAxis: isMonth == true ?
        CategoryAxis(
          title: AxisTitle(text: Xaxistitle),
          labelStyle: TextStyle(fontSize: 9,
              fontWeight: FontWeight.bold,
              color: Colors.black
          ),
          maximumLabels: 12,
          labelIntersectAction: AxisLabelIntersectAction.none,
          labelPlacement: LabelPlacement.onTicks,
          majorTickLines: MajorTickLines(width: 0),
          majorGridLines: MajorGridLines(width: 0),
        )
            : CategoryAxis(
          title: AxisTitle(text: Xaxistitle),
          labelStyle: TextStyle(fontSize: 9,
              fontWeight: FontWeight.bold,
              color: Colors.black
          ),
          majorTickLines: MajorTickLines(width: 0),
          majorGridLines: MajorGridLines(width: 0),
          labelPlacement: LabelPlacement.onTicks,
          edgeLabelPlacement: EdgeLabelPlacement.shift,
        ),
        // primaryXAxis: isMonth
        //     ? CategoryAxis(
        //   title: AxisTitle(
        //     text: Xaxistitle,
        //   ),
        //   labelStyle: const TextStyle(
        //     fontSize: 9,
        //     fontWeight: FontWeight.bold,
        //     color: Colors.black,
        //   ),
        //   maximumLabels: 12,
        //   labelIntersectAction:
        //   AxisLabelIntersectAction.none,
        //   labelPlacement: LabelPlacement.onTicks,
        //   majorTickLines: const MajorTickLines(
        //     width: 0,
        //   ),
        //   majorGridLines: const MajorGridLines(
        //     width: 0,
        //   ),
        // )
        //     : CategoryAxis(
        //   title: AxisTitle(
        //     text: Xaxistitle,
        //   ),
        //   labelStyle: const TextStyle(
        //     fontSize: 9,
        //     fontWeight: FontWeight.bold,
        //     color: Colors.black,
        //   ),
        //   majorTickLines: const MajorTickLines(
        //     width: 0,
        //   ),
        //   majorGridLines: const MajorGridLines(
        //     width: 0,
        //   ),
        //   labelPlacement: LabelPlacement.onTicks,
        //   edgeLabelPlacement:
        //   EdgeLabelPlacement.shift,
        // ),

        // ----------------------------------------------------------
        // Y AXIS
        // ----------------------------------------------------------
        primaryYAxis: NumericAxis(
          minimum: minY,
          maximum: maxY,
          interval: interval,
          title: AxisTitle(
            text: AppText.bp_unit,
          ),
          labelStyle: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          majorGridLines: const MajorGridLines(
            width: 0,
          ),
          minorGridLines: const MinorGridLines(
            width: 0,
          ),
          majorTickLines: const MajorTickLines(
            width: 0,
          ),
          plotBands: [
            PlotBand(
              isVisible: true,
              start: targetSystolic.toDouble(),
              end: targetSystolic.toDouble(),
              borderColor: Colors.green,
              borderWidth: 2,
              text: '',
            ),

            PlotBand(
              isVisible: true,
              start: targetDiastolic.toDouble(),
              end: targetDiastolic.toDouble(),
              borderColor: Colors.green,
              borderWidth: 2,
              text: '',
            ),
          ],
        ),

        // ----------------------------------------------------------
        // SERIES
        // ----------------------------------------------------------
        series: <CartesianSeries>[
          // SYSTOLIC SD RANGE
          SplineRangeAreaSeries<BloodPressureData, String>(
            dataSource: chartData,
            xValueMapper: xValueMapper,
            highValueMapper: (data, _) =>
            systolic_sd_high,
            lowValueMapper: (data, _) =>
            systolic_sd_low,
            color: const Color(0xFFd9d9ff),
            opacity: 0.6,
            name: '',
            enableTooltip: false,
          ),

          // DIASTOLIC SD RANGE
          SplineRangeAreaSeries<BloodPressureData, String>(
            dataSource: chartData,
            xValueMapper: xValueMapper,
            highValueMapper: (data, _) =>
            diastolic_sd_high,
            lowValueMapper: (data, _) =>
            diastolic_sd_low,
            color: const Color(0xFFfddcc9),
            opacity: 0.6,
            name: '',
            enableTooltip: false,
          ),

          // // TARGET SYSTOLIC LINE
          // LineSeries<TargetLinePoint, String>(
          //   name: '',
          //   dataSource: targetSystolicPoints,
          //   xValueMapper: (point, _) =>
          //   point.xLabel,
          //   yValueMapper: (point, _) =>
          //   point.yValue,
          //   color: AppColors.target_color,
          //   width: 2,
          //   enableTooltip: false,
          //   markerSettings: const MarkerSettings(
          //     isVisible: false,
          //   ),
          // ),
          //
          // // TARGET DIASTOLIC LINE
          // LineSeries<TargetLinePoint, String>(
          //   name: '',
          //   dataSource: targetDiastolicPoints,
          //   xValueMapper: (point, _) =>
          //   point.xLabel,
          //   yValueMapper: (point, _) =>
          //   point.yValue,
          //   color: AppColors.target_color,
          //   width: 2,
          //   enableTooltip: false,
          //   markerSettings: const MarkerSettings(
          //     isVisible: false,
          //   ),
          // ),

          // SYSTOLIC
          SplineSeries<BloodPressureData, String>(
            name: AppText.SYSTOLIC,
            dataSource: chartData,
            xValueMapper: xValueMapper,
            yValueMapper: (data, _) =>
            data.systolic == 0
                ? null
                : data.systolic,
            color: AppColors.systolic_color,
            markerSettings: const MarkerSettings(
              isVisible: true,
              height: 12,
              width: 12,
            ),
          ),

          // DIASTOLIC
          SplineSeries<BloodPressureData, String>(
            name: AppText.DIASTOLIC,
            dataSource: chartData,
            xValueMapper: xValueMapper,
            yValueMapper: (data, _) =>
            data.diastolic == 0
                ? null
                : data.diastolic,
            color: AppColors.diastolic_color,
            markerSettings: const MarkerSettings(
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




class TargetLinePoint {
  final String xLabel;
  final double yValue;
  TargetLinePoint(this.xLabel, this.yValue);
}



