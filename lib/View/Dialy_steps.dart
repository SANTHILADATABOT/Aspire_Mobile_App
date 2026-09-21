
import 'dart:async';
import 'dart:ui';
import 'package:azpire_new/Controller/steps_controller.dart';
import 'package:azpire_new/Model/steps_model.dart';
import 'package:azpire_new/View/Dashboard_screen.dart';
import 'package:azpire_new/View/profile.dart';
import 'package:azpire_new/menu/NavMneu.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/utils/appimages.dart';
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
import 'package:http/http.dart' as http;
import '../root/root.dart';
import '../utils/apptext.dart';
import '../utils/apptextstyle.dart';
import 'package:azpire_new/widgets/disclaimers.dart';
import '../widgets/shimmer_effects.dart';



class StepsChartPage extends StatefulWidget {
  var name;

  var email, profile, noti_count;

  StepsChartPage({Key? key, required this.name, required this.email, required this.profile, required this.noti_count,}) : super(key: key);
  @override
  State<StepsChartPage> createState() => _StepsChartPageState();
}
class _StepsChartPageState extends State<StepsChartPage>
    with SingleTickerProviderStateMixin {

  late Animation<double> _opacityAnimation;
  late AnimationController _controller;
  var datetime;
  String currentTitle = 'Average Daily Data';
  String Reports = 'Day';
  // String selectedPeriod = 'Day';
  bool ismmHg220 = false;
  bool ismmhg80 = false;
  bool isLoading = false;
  bool _isLoading = false;
  bool is_steps = false;
  List<StepsData> _stepsData = [];
  List<StepsData> _stepsData1 = [];

  final List<String> daysOfWeek = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];
  // New variables to track the tapped bar index and steps count
  int? _tappedIndex;
  int? _tappeddayIndex;
  int? _tappedSteps;
  String? mainDate;
  String? _tappedday;
  double? milesValue; // Variable to store the systolic value
  double? calValue;
  int? dailyAvgSteps;
  String? stespsvalue;
  int? target_steps,max_steps, day_target_steps;
  bool target_visible = false;
  final StepsController _stepscontroller = Get.put(StepsController());
  final _advancedDrawerController = AdvancedDrawerController();
  DateTime? selectedDate;
  int? fromYear;
  int? toYear;
  String yearPickerLabel = "Pick Years";
  String? Upto;
  final numberFormatter = NumberFormat.decimalPattern('en_US');
  String _formattedTappedSteps = '';
  String? username;
  var name;
  var email;
  var pofileimage;
  var noti_count;
  String? hasdata; // Variable to store the fetched date
  String? nodatamessage;
  late TooltipBehavior _stepsTooltipBehavior;
  int _chartRequestId = 0;

  Timer? _tooltipTimer;
  void simulateLoading(Future<void> Function() chartFunction) async {
    if (mounted) setState(() {
      _isLoading = true;
    });

    await Future.delayed(Duration(seconds: 2)); // Optional delay
    await chartFunction();

    if (mounted) setState(() {
      _isLoading = false;
    });
  }


  // @override
  // void initState() {
  //   super.initState();
  //   loadUsername();
  //   _controller = AnimationController(
  //     vsync: this,
  //     duration: const Duration(milliseconds: 500), // Speed of blinking
  //   )..repeat(reverse: true); // Repeats the animation in reverse
  //   _opacityAnimation = Tween<double>(
  //     begin: 1.0, // Fully visible
  //     end: 0.7,   // Semi-transparent
  //   ).animate(_controller);
  //   selectedDate = DateTime.now(); // To show today's date initially
  //   mainDate = DateFormat('MMMM dd, yyyy').format(selectedDate!);
  //   Day_Chart();
  //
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
      end: 0.7,
    ).animate(_controller);

    _stepsTooltipBehavior = TooltipBehavior(
      enable: true,
      shouldAlwaysShow: false,
      duration: 5000,
      textStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );

    selectedDate = DateTime.now();
    mainDate = DateFormat(
      'MMMM dd, yyyy',
    ).format(selectedDate!);

    Day_Chart();
  }
  void _showTooltipAutomatically(int requestId) {
    // Cancel previous tooltip timer
    _tooltipTimer?.cancel();
    _tooltipTimer = null;

    // Current request is no longer valid
    if (!mounted || requestId != _chartRequestId) {
      return;
    }

    if (_stepsData1.isEmpty || hasdata == "false") {
      return;
    }

    // Find the first point that actually has a value.
    int validIndex = -1;

    for (int i = 0; i < _stepsData1.length; i++) {
      final steps = _stepsData1[i].dailySteps;

      if (steps > 0) {
        validIndex = i;
        break;
      }
    }

    // No valid data found.
    if (validIndex == -1) {
      return;
    }

    // Wait until the chart is rendered.
    Future.delayed(
      const Duration(milliseconds: 500),
          () {
        // IMPORTANT:
        // State disposed OR a newer chart request started.
        if (!mounted || requestId != _chartRequestId) {
          return;
        }

        if (_stepsData1.isEmpty) {
          return;
        }

        try {
          // Show tooltip for the first available value.
          _stepsTooltipBehavior.showByIndex(
            0,
            validIndex,
          );

          // Keep tooltip visible for 3 seconds.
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
                _stepsTooltipBehavior.hide();
              } catch (e) {
                debugPrint(
                  'Steps tooltip hide error: $e',
                );
              }
            },
          );
        } catch (e) {
          debugPrint(
            'Steps tooltip show error: $e',
          );
        }
      },
    );
  }
  // void _showTooltipAutomatically() {
  //   _tooltipTimer?.cancel();
  //
  //   if (_stepsData1.isEmpty || hasdata == "false") {
  //     return;
  //   }
  //
  //   // Find the first point that actually has a value.
  //   int validIndex = -1;
  //
  //   for (int i = 0; i < _stepsData1.length; i++) {
  //     final steps = _stepsData1[i].dailySteps;
  //
  //     if (steps > 0) {
  //       validIndex = i;
  //       break;
  //     }
  //   }
  //
  //   // No valid data found.
  //   if (validIndex == -1) {
  //     return;
  //   }
  //
  //   // Wait until the chart is completely rendered.
  //   Future.delayed(const Duration(milliseconds: 500), () {
  //     if (!mounted || _stepsData1.isEmpty) {
  //       return;
  //     }
  //
  //     try {
  //       // Show tooltip for the first available value.
  //       _stepsTooltipBehavior.showByIndex(
  //         0,
  //         validIndex,
  //       );
  //
  //       // Keep tooltip visible for 5 seconds.
  //       _tooltipTimer = Timer(
  //         const Duration(seconds: 3),
  //             () {
  //           if (!mounted) return;
  //
  //           try {
  //             _stepsTooltipBehavior.hide();
  //           } catch (e) {
  //             debugPrint('Tooltip hide error: $e');
  //           }
  //         },
  //       );
  //     } catch (e) {
  //       debugPrint('Tooltip show error: $e');
  //     }
  //   });
  // }
  @override
  void dispose() {
    _tooltipTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _toggletextinfo( ) {

    setState(() {
      is_steps = !is_steps;
    });
  }



  String formatDateTime(String input) {
    try {
      input = input.trim().replaceAll('--', '-'); // Clean up if necessary
      DateTime dateTime = DateFormat("yyyy-MM-dd HH:mm:ss").parse(input);
      return DateFormat("MMM dd yyyy HH:mm").format(dateTime); // "May 16 2025 12:08"
    } catch (e) {
      print("Error formatting date: $e");
      return input; // Fallback to raw input if parsing fails
    }
  }

  DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

  DateTime _startOfWeek(DateTime date) {
    final d = _dateOnly(date);
    return d.subtract(Duration(days: d.weekday - DateTime.monday));
  }

  bool _isCurrentPeriod() {
    final selected = selectedDate ?? DateTime.now();
    final now = DateTime.now();
    switch (Reports) {
      case 'Day': return _dateOnly(selected) == _dateOnly(now);
      case 'Week': return _startOfWeek(selected) == _startOfWeek(now);
      case 'Month': return selected.year == now.year && selected.month == now.month;
      case 'Year':
      case 'Multi-Year': return selected.year == now.year;
      default: return true;
    }
  }

  Future<void> _loadSelectedPeriod() async {
    switch (Reports) {
      case 'Day': await Day_Chart(); break;
      case 'Week': await Week_Chart(); break;
      case 'Month': await Month_Chart(); break;
      case 'Year': await Year_Chart(); break;
      case 'Multi-Year':
        toYear = selectedDate?.year ?? DateTime.now().year;
        Upto = toYear.toString();
        yearPickerLabel = Upto!;
        await MultiYear_Chart();
        break;
    }
  }

  Future<void> _goToPreviousPeriod() async {
    final current = selectedDate ?? DateTime.now();
    late DateTime newDate;
    switch (Reports) {
      case 'Day': newDate = current.subtract(const Duration(days: 1)); break;
      case 'Week': newDate = current.subtract(const Duration(days: 7)); break;
      case 'Month': newDate = DateTime(current.year, current.month - 1, 1); break;
      case 'Year':
      case 'Multi-Year': newDate = DateTime(current.year - 1, current.month, current.day); break;
      default: return;
    }
    if (newDate.isBefore(DateTime(1960, 1, 1))) return;
    setState(() {
      selectedDate = newDate;
      if (Reports == 'Multi-Year') {
        toYear = newDate.year;
        Upto = newDate.year.toString();
        yearPickerLabel = Upto!;
      }
    });
    await _loadSelectedPeriod();
  }

  Future<void> _goToNextPeriod() async {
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
        if (_startOfWeek(newDate).isAfter(_startOfWeek(now))) newDate = _dateOnly(now);
        break;
      case 'Month':
        newDate = DateTime(current.year, current.month + 1, 1);
        if (newDate.year > now.year || (newDate.year == now.year && newDate.month > now.month)) newDate = DateTime(now.year, now.month, 1);
        break;
      case 'Year':
      case 'Multi-Year':
        newDate = DateTime(current.year + 1, current.month, current.day);
        if (newDate.year > now.year) newDate = _dateOnly(now);
        break;
      default: return;
    }
    setState(() {
      selectedDate = newDate;
      if (Reports == 'Multi-Year') {
        toYear = newDate.year;
        Upto = newDate.year.toString();
        yearPickerLabel = Upto!;
      }
    });
    await _loadSelectedPeriod();
  }

  Future<void> Day_Chart() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    //if (mounted) setState(() => _isLoading = true);
    final int requestId = ++_chartRequestId;

    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });
    try {
      //final service = StepsService();
      final result = await _stepscontroller.Day_Chart(
        userId: user_id,
        date: DateFormat('yyyy-MM-dd').format(selectedDate ?? DateTime.now()),
      );

      // final String? recentRaw = result['recent_datetime'];
      // final String formattedDate = recentRaw != null ? formatDateTime(recentRaw) : result['mainDate'];


      // print("Day Chart Fetched Successfully:");
      // print("Formatted Date: ${result['mainDate']}");
      // print("Chart Data Count: ${result['chartData'].length}");
      // print("Step Intervals:");
      for (var entry in result['step_intervals']) {
        print("Interval: ${entry['interval']}, Total Steps: ${entry['total_steps']}");
      }



      if (mounted) {
        setState(() {
          mainDate = result['mainDate'];
          stespsvalue = result['recentSteps'];
          milesValue = result['miles'];
          calValue = result['calories'];
          _stepsData1 = result['chartData'];
          _stepsData = result['reversetable'];
          target_steps = result['targetsteps'];
          day_target_steps = result['targetsteps'];
          max_steps = result['maxSteps'];
          target_visible = false;
          hasdata=result["has_data"];
          nodatamessage=result["no_data_message"];
        });
        _showTooltipAutomatically(requestId);
      }
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      print('Error loading Daily steps: $e');
    } finally {
      //if (mounted) setState(() => _isLoading = false);
      if (!mounted || requestId != _chartRequestId) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> Week_Chart() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    final int requestId = ++_chartRequestId;

    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      //final service = StepsService();
      final result = await _stepscontroller.Week_Chart(
        userId: user_id,
        date: DateFormat('yyyy-MM-dd').format(selectedDate ?? DateTime.now()),
      );

      // final String? recentRaw = result['recent_datetime'];
      // final String formattedDate = recentRaw != null ? formatDateTime(recentRaw) : result['mainDate'];

      setState(() {
        mainDate = result['mainDate'];
        stespsvalue = result['recent_step'];
        milesValue = result['miles'];
        calValue = result['calories'];
        _stepsData1 = result['chartData'];
        _stepsData = result['reversetable'];
       // _stepsData = result['chartData'];
        target_steps = result['targetsteps'];
        max_steps = result['maxSteps'];
        dailyAvgSteps = result['daily_avg_steps'];
        target_visible = true;
        hasdata=result["has_data"];
        nodatamessage=result["no_data_message"];
      });
      _showTooltipAutomatically(requestId);
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      print('Error loading weekly steps: $e');
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> Month_Chart() async {
    final int requestId = ++_chartRequestId;

    if (!mounted) return;
    setState(() => _isLoading = true);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    try {
      // final service = StepsService();
      final result = await _stepscontroller.Month_Chart(
        userId: user_id,
        date: DateFormat('yyyy-MM').format(selectedDate ?? DateTime.now()),
      );


      // final String? recentRaw = result['recent_datetime'];
      // final String formattedDate = recentRaw != null ? formatDateTime(recentRaw) : result['mainDate'];


      setState(() {
        mainDate = result['mainDate'];
        stespsvalue = result['recent_step'];
        milesValue = result['miles'];
        calValue = result['calories'];
        //_stepsData = result['chartData'];
        _stepsData1 = result['chartData'];
        _stepsData = result['reversetable'];
        target_steps = result['targetsteps'];
        max_steps = result['maxSteps'];
        dailyAvgSteps = result['daily_avg_steps'];
        target_visible = true;
        hasdata=result["has_data"];
        nodatamessage=result["no_data_message"];
      });
      _showTooltipAutomatically(requestId);
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      print('Error loading monthly steps: $e');
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> Year_Chart() async {
    final int requestId = ++_chartRequestId;

    if (!mounted) return;
    setState(() => _isLoading = true);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    try {
      // final service = StepsService();
      final result = await _stepscontroller.Year_Chart(
        userId: user_id,
        date: DateFormat('yyyy-MM').format(selectedDate ?? DateTime.now()),
      );


      // final String? recentRaw = result['recent_datetime'];
      // final String formattedDate = recentRaw != null ? formatDateTime(recentRaw) : result['mainDate'];


      setState(() {
        mainDate = result['mainDate'];
        stespsvalue = result['recent_step'];
        milesValue = result['miles'];
        calValue = result['calories'];
        _stepsData1 = result['chartData'];
        _stepsData = result['reversetable'];
       // _stepsData = result['chartData'];
        target_steps = result['targetsteps'];
        max_steps = result['maxSteps'];
        dailyAvgSteps = result['daily_avg_steps'];
        target_visible = true;
        hasdata=result["has_data"];
        nodatamessage=result["no_data_message"];
      });
      _showTooltipAutomatically(requestId);
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      print('Error loading yearly steps: $e');
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> MultiYear_Chart() async {
    final int requestId = ++_chartRequestId;

    if (!mounted) return;
    setState(() => _isLoading = true);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    try {
      // final service = StepsService();
      final result = await _stepscontroller.MultiYear_Chart(
          userId: user_id,
          //fromYear: fromYear!,
          toYear: toYear!
      );

      // final String? recentRaw = result['recent_datetime'];
      // final String formattedDate = recentRaw != null ? formatDateTime(recentRaw) : result['mainDate'];

      setState(() {
        mainDate = result['mainDate'];
        stespsvalue = result['recent_step'];
        milesValue = result['miles'];
        calValue = result['calories'];
        _stepsData1 = result['chartData'];
        _stepsData = result['reversetable'];
       // _stepsData = result['chartData'];
        target_steps = result['targetsteps'];
        max_steps = result['maxSteps'];
        dailyAvgSteps = result['daily_avg_steps'];
        target_visible = true;
        hasdata=result["has_data"];
        nodatamessage=result["no_data_message"];
      });
      _showTooltipAutomatically(requestId);
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      print('Error loading multiyear steps: $e');
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      setState(() => _isLoading = false);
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
  Future<void> _openDatePicker() async {
    // ==========================================================
    // MULTI YEAR
    // ==========================================================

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

        Upto = picked.year.toString();

        yearPickerLabel =
            picked.year.toString();

        mainDate =
            yearPickerLabel;
      });

      await MultiYear_Chart();

      return;
    }

    // ==========================================================
    // DATE FORMAT
    // ==========================================================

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

    // ==========================================================
    // DAY
    // ==========================================================

    if (Reports == 'Day') {
      setState(() {
        selectedDate = picked;

        mainDate = DateFormat(
          'MMMM dd, yyyy',
        ).format(picked);
      });

      await Day_Chart();
    }

    // ==========================================================
    // WEEK
    // ==========================================================

    else if (Reports == 'Week') {
      setState(() {
        selectedDate = picked;

        mainDate = DateFormat(
          'MMMM dd, yyyy',
        ).format(picked);
      });

      await Week_Chart();
    }

    // ==========================================================
    // MONTH
    // ==========================================================

    else if (Reports == 'Month') {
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

      await Month_Chart();
    }

    // ==========================================================
    // YEAR
    // ==========================================================

    // else if (Reports == 'Year') {
    //   setState(() {
    //     selectedDate = DateTime(
    //       picked.year,
    //       1,
    //       1,
    //     );
    //
    //     mainDate = DateFormat(
    //       'yyyy',
    //     ).format(selectedDate!);
    //   });
    //
    //   await Year_Chart();
    // }

    else if (Reports == 'Year') {
      setState(() {
        selectedDate = DateTime(
          picked.year,
          picked.month,
          1,
          1,
        );

        mainDate = DateFormat(
          'MMMM-yyyy',
        ).format(selectedDate!);
      });

      await Year_Chart();
    }

  }
  String _selectedPeriodLabel() {
    final date =
        selectedDate ?? DateTime.now();

    switch (Reports) {
      case 'Day':
        return DateFormat(
          'MMMM dd, yyyy',
        ).format(date);

      case 'Week':
        return DateFormat(
          'MMMM dd, yyyy',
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
  Future<void> loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString("name"); // or "username"
    });
  }


  @override
  Widget build(BuildContext context) {
    int maxSteps = _stepsData.isNotEmpty
        ? _stepsData.map((data) => data.dailySteps).reduce((a, b) => a > b ? a : b)
        : 0;
    var tableData = _stepsData
        .where((data) => data.dailySteps > 0)
        .toList();

    // if (Reports == 'Week') {
    //   tableData = tableData.reversed.toList();
    // }

    double maxinterval = ((maxSteps + 50 ) ~/ 50) * 50;

    Size size = MediaQuery.of(context).size;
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
                body: SingleChildScrollView(
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Avg Daily Steps',
                            textAlign: TextAlign.center,
                            style: Apptextstyle.s18wbap.copyWith(color: AppColors.White),
                          ),
                          SizedBox(height: 10,),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Container(
                              width: double.infinity,
                              // height: 50, // give it a fixed height
                              child: Column(
                                children: [
                                  SizedBox(
                                    height: 10,
                                  ),
                                  Align(
                                    alignment: Alignment.center,
                                    child: Container(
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
                                            onTap: ()  {
                                              setState(() {
                                                //selectedPeriod = 'Day';
                                                currentTitle = 'Average Daily Data';
                                                Reports = 'Day';
                                                _tappedSteps = null;
                                              });
                                              //simulateLoading(Day_Chart);
                                              Day_Chart();
                                            },
                                          ),
                                          SizedBox(width: 20),
                                          GestureDetector(
                                            child: Text(
                                                AppText.week,
                                                style: Reports == 'Week' ? Apptextstyle.s16wncR: Apptextstyle.s16wncG
                                            ),
                                            onTap: () {
                                              setState(() {
                                                //selectedPeriod = 'Week';
                                                currentTitle = ' Weekly Daily Data';
                                                Reports = 'Week';
                                                _tappedSteps = null;
                                                //Week_Chart();
                                              });
                                              //simulateLoading(Week_Chart);
                                              Week_Chart();
                                            },
                                          ),
                                          SizedBox(width: 20,),
                                          GestureDetector(
                                            child: Text(
                                                AppText.month,
                                                style: Reports == 'Month' ? Apptextstyle.s16wncR: Apptextstyle.s16wncG
                                            ),
                                            onTap: () {
                                              setState(() {
                                                // selectedPeriod = 'Month';
                                                currentTitle = 'Average Monthly Data';
                                                Reports = 'Month';
                                                _tappedSteps = null;
                                                //month_Chart();
                                              });
                                              //simulateLoading(Month_Chart);
                                              Month_Chart();
                                            },
                                          ),
                                          SizedBox(width: 20,),
                                          GestureDetector(
                                            child: Text(
                                                AppText.year,
                                                style: Reports == 'Year' ? Apptextstyle.s16wncR: Apptextstyle.s16wncG
                                            ),
                                            onTap: () {
                                              setState(() {
                                                // selectedPeriod = 'Year';
                                                currentTitle = ' Average Yearly Data';
                                                Reports = 'Year';
                                                _tappedSteps = null;
                                                //Year_Chart();
                                              });
                                              //simulateLoading(Year_Chart);
                                              Year_Chart();
                                            },
                                          ),
                                          SizedBox(width: 20,),
                                          GestureDetector(
                                            child: Text(
                                                AppText.multiyear,
                                                style: Reports == 'Multi-Year' ? Apptextstyle.s16wncR: Apptextstyle.s16wncG
                                            ),
                                            onTap: () {
                                              setState(() {
                                                // selectedPeriod = 'Year';
                                                currentTitle = ' Multi-Year Yearly Data';
                                                Reports = 'Multi-Year';
                                                _tappedSteps = null;

                                                final now = DateTime.now();
                                                //fromYear = now.year;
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
                                  ),
                                  const SizedBox(height: 10),
                                  // Space between filter and date picker
                                  // DATE PICKER BELOW THE FILTER ROW
                                  // Row(
                                  //   mainAxisAlignment: MainAxisAlignment.center,
                                  //   children: [
                                  //     GestureDetector(
                                  //       onTap: () async {
                                  //         if (Reports == 'Multi-Year') {
                                  //           final picked = await DatePicker.showSimpleDatePicker(
                                  //             context,
                                  //             initialDate: Upto != null ? DateTime(int.parse(Upto!)) : DateTime.now(),
                                  //             firstDate: DateTime(1960),
                                  //             lastDate: DateTime.now(),
                                  //             dateFormat: "yyyy",
                                  //             locale: DateTimePickerLocale.en_us,
                                  //             looping: false,
                                  //             titleText: 'Select End Year',
                                  //           );
                                  //           if (picked != null) {
                                  //             setState(() {
                                  //               selectedDate = picked;
                                  //               toYear = picked.year;
                                  //               Upto = picked.year.toString();
                                  //               yearPickerLabel = Upto!;
                                  //             });
                                  //             await MultiYear_Chart();
                                  //           }
                                  //         } else {
                                  //           final dateFormatString = (Reports == 'Day' || Reports == 'Week') ? "MMMM dd, yyyy" : "MMMM-yyyy";
                                  //           final picked = await DatePicker.showSimpleDatePicker(
                                  //             context,
                                  //             initialDate: selectedDate ?? DateTime.now(),
                                  //             firstDate: DateTime(1960),
                                  //             lastDate: DateTime.now(),
                                  //             dateFormat: dateFormatString,
                                  //             locale: DateTimePickerLocale.en_us,
                                  //             looping: false,
                                  //           );
                                  //           if (picked != null) {
                                  //             setState(() => selectedDate = picked);
                                  //             await _loadSelectedPeriod();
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
                                  //   ],
                                  // ),
                              Row( mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [ // LEFT
                                   GestureDetector(
                                     onTap: _isLoading ? null :
                                     _goToPreviousPeriod,
                                     child: const Icon( Icons.chevron_left, size: 34,
                                       color: Colors.black, ), ), const SizedBox(width: 15),
                                  // DATE PICKER
                                  GestureDetector( onTap: _isLoading ? null : _openDatePicker, child: Container( decoration: BoxDecoration( color: AppColors.othersT, borderRadius: BorderRadius.circular(8), ), padding: const EdgeInsets.symmetric( horizontal: 14, vertical: 9, ), child: Row( mainAxisSize: MainAxisSize.min, children: [ Text( _selectedPeriodLabel(), style: const TextStyle( color: Colors.white, fontWeight: FontWeight.bold, ), ), const SizedBox(width: 4), const Icon( Icons.arrow_drop_down, color: Colors.white, ), ], ), ), ), const SizedBox(width: 15), // RIGHT//
                                  GestureDetector(
                                    onTap: (!_isCurrentPeriod() && !_isLoading)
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
                                ], )
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 25,),
                          // if (_tappedSteps != null)
                          //   Card(
                          //         color: Colors.white,
                          //         child: Padding(
                          //           padding: const EdgeInsets.all(8.0),
                          //           child:
                          //               Text(
                          //                 '${NumberFormat.decimalPattern('en_US').format(_tappedSteps)} Steps',
                          //                 style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xff775DD0)),
                          //               ),
                          //         ),
                          //       ),
                          // if (_isLoading)
                          //   Shimmer.fromColors(
                          //     baseColor: Colors.grey[300]!,
                          //     highlightColor: Colors.grey[100]!,
                          //     child: Padding(
                          //       padding: const EdgeInsets.only(left: 15),
                          //       child: Container(
                          //         width: double.infinity,
                          //         height: size.height * 0.5,
                          //         color: Colors.white,
                          //       ),
                          //     ),
                          //   )
                          // else if (Reports == "Day")
                          //   buildStepsChartWidget(
                          //       context: context,
                          //       size: size,
                          //       title: " Hourly Steps for this Day",
                          //       data: _stepsData1,
                          //       xValueMapper: (d, _) => d.labelHour,
                          //       maxInterval: maxinterval,
                          //       hasdata: hasdata!,
                          //       nodatamessage: nodatamessage,
                          //       onPointTap: (details) {
                          //         setState(() {
                          //           // print("_tappedSteps${details.dataPoints}");
                          //           _tappedIndex = details.pointIndex;
                          //           _tappedSteps = details.dataPoints![details.pointIndex!].y as int;
                          //           // print("_tappedSteps$_tappedSteps");
                          //         });
                          //       },
                          //       targetSteps: target_steps ?? 10000,
                          //       isweek: true,
                          //       Daysteps: true,
                          //       Xaxistitle: 'Time of Day',
                          //       //onPrevious: _goToPreviousPeriod,
                          //       //onNext: _goToNextPeriod,
                          //       //showNextArrow: !_isCurrentPeriod(),
                          //       isyears: false
                          //   )
                          // else if (Reports == "Week")
                          //     buildStepsChartWidget(
                          //       context: context,
                          //       size: size,
                          //       title: "Avg Daily Steps per Day",
                          //       data: _stepsData1,
                          //       xValueMapper: (d, _) => d.day,
                          //       maxInterval: maxinterval,
                          //       hasdata: hasdata!,
                          //       nodatamessage: nodatamessage,
                          //       onPointTap: (details) {
                          //         setState(() {
                          //           // print("_tappedSteps${details.dataPoints}");
                          //           _tappedIndex = details.pointIndex;
                          //           _tappedSteps = details.dataPoints![details.pointIndex!].y as int;
                          //           // print("_tappedSteps$_tappedSteps");
                          //         });
                          //       },
                          //       targetSteps: target_steps ?? 10000,
                          //       isweek: false,
                          //       Daysteps: false,
                          //       isyears: false,
                          //       Xaxistitle: 'Days',
                          //       //onPrevious: _goToPreviousPeriod,
                          //       //onNext: _goToNextPeriod,
                          //       //showNextArrow: !_isCurrentPeriod(),
                          //     )
                          //   else if (Reports == "Month")
                          //       buildStepsChartWidget(
                          //           context: context,
                          //           size: size,
                          //           title: "Avg Weekly Steps",
                          //           data: _stepsData1,
                          //           xValueMapper: (d, _) => d.monthName,
                          //           maxInterval: maxinterval,
                          //           hasdata: hasdata!,
                          //           nodatamessage: nodatamessage,
                          //           onPointTap: (details) {
                          //             setState(() {
                          //               // print("_tappedSteps${details.dataPoints}");
                          //               _tappedIndex = details.pointIndex;
                          //               _tappedSteps = details.dataPoints![details.pointIndex!].y as int;
                          //               // print("_tappedSteps$_tappedSteps");
                          //             });
                          //           },
                          //           targetSteps: target_steps ?? 10000,
                          //           isweek: false,
                          //           Daysteps: false,
                          //           Xaxistitle: 'Weeks',
                          //           //onPrevious: _goToPreviousPeriod,
                          //           //onNext: _goToNextPeriod,
                          //           //showNextArrow: !_isCurrentPeriod(),
                          //           isyears: false
                          //
                          //       )
                          //     else if (Reports == "Year")
                          //         buildStepsChartWidget(
                          //             context: context,
                          //             size: size,
                          //             title: "Avg Monthly Steps",
                          //             data: _stepsData1,
                          //             xValueMapper: (d, _) => d.monthName,
                          //             maxInterval: maxinterval,
                          //             hasdata: hasdata!,
                          //             nodatamessage: nodatamessage,
                          //             onPointTap: (details) {
                          //               setState(() {
                          //                 // print("_tappedSteps${details.dataPoints}");
                          //                 _tappedIndex = details.pointIndex;
                          //                 _tappedSteps = details.dataPoints![details.pointIndex!].y as int;
                          //                 // print("_tappedSteps$_tappedSteps");
                          //               });
                          //             },
                          //             targetSteps: target_steps ?? 10000,
                          //             isweek: false,
                          //             Daysteps: false,
                          //             Xaxistitle: 'Months',
                          //             //onPrevious: _goToPreviousPeriod,
                          //             //onNext: _goToNextPeriod,
                          //             //showNextArrow: !_isCurrentPeriod(),
                          //             isyears: false
                          //         )
                          //       else if (Reports == "Multi-Year")
                          //           buildStepsChartWidget(
                          //               context: context,
                          //               size: size,
                          //               title: "Avg Yearly Steps",
                          //               data: _stepsData1,
                          //               xValueMapper: (d, _) => d.year,
                          //               maxInterval: maxinterval,
                          //               hasdata: hasdata!,
                          //               nodatamessage: nodatamessage,
                          //               onPointTap: (details) {
                          //                 setState(() {
                          //                   // print("_tappedSteps${details.dataPoints}");
                          //                   _tappedIndex = details.pointIndex;
                          //                   _tappedSteps = details.dataPoints![details.pointIndex!].y as int;
                          //                   // print("_tappedSteps$_tappedSteps");
                          //                 });
                          //               },
                          //               targetSteps: target_steps ?? 10000,
                          //               isweek: false,
                          //               Daysteps: false,
                          //               Xaxistitle: 'Years',
                          //               //onPrevious: _goToPreviousPeriod,
                          //               //onNext: _goToNextPeriod,
                          //               //showNextArrow: !_isCurrentPeriod(),
                          //               isyears: true
                          //
                          //           ),
                          Stack(
                            children: [
                               if (Reports == "Day")
                                buildStepsChartWidget(
                                    context: context,
                                    size: size,
                                    title: " Hourly Steps for this Day",
                                    data: _stepsData1,
                                    xValueMapper: (d, _) => d.labelHour,
                                    maxInterval: maxinterval,
                                    //hasdata: hasdata!,
                                    hasdata: hasdata ?? "false",
                                    nodatamessage: nodatamessage,
                                    onPointTap: (details) {
                                      setState(() {
                                        // print("_tappedSteps${details.dataPoints}");
                                        _tappedIndex = details.pointIndex;
                                        _tappedSteps = details.dataPoints![details.pointIndex!].y as int;
                                        // print("_tappedSteps$_tappedSteps");
                                      });
                                    },
                                    targetSteps: target_steps ?? 10000,
                                    isweek: true,
                                    Daysteps: true,
                                    Xaxistitle: 'Time of Day',
                                    //onPrevious: _goToPreviousPeriod,
                                    //onNext: _goToNextPeriod,
                                    //showNextArrow: !_isCurrentPeriod(),
                                    isyears: false
                                )
                              else if (Reports == "Week")
                                  buildStepsChartWidget(
                                    context: context,
                                    size: size,
                                    title: "Avg Daily Steps per Day",
                                    data: _stepsData1,
                                    xValueMapper: (d, _) => d.day,
                                    maxInterval: maxinterval,
                                    hasdata: hasdata!,
                                    nodatamessage: nodatamessage,
                                    onPointTap: (details) {
                                      setState(() {
                                        // print("_tappedSteps${details.dataPoints}");
                                        _tappedIndex = details.pointIndex;
                                        _tappedSteps = details.dataPoints![details.pointIndex!].y as int;
                                        // print("_tappedSteps$_tappedSteps");
                                      });
                                    },
                                    targetSteps: target_steps ?? 10000,
                                    isweek: false,
                                    Daysteps: false,
                                    isyears: false,
                                    Xaxistitle: 'Days',
                                    //onPrevious: _goToPreviousPeriod,
                                    //onNext: _goToNextPeriod,
                                    //showNextArrow: !_isCurrentPeriod(),
                                  )
                                else if (Reports == "Month")
                                    buildStepsChartWidget(
                                        context: context,
                                        size: size,
                                        title: "Avg Weekly Steps",
                                        data: _stepsData1,
                                        xValueMapper: (d, _) => d.monthName,
                                        maxInterval: maxinterval,
                                        hasdata: hasdata!,
                                        nodatamessage: nodatamessage,
                                        onPointTap: (details) {
                                          setState(() {
                                            // print("_tappedSteps${details.dataPoints}");
                                            _tappedIndex = details.pointIndex;
                                            _tappedSteps = details.dataPoints![details.pointIndex!].y as int;
                                            // print("_tappedSteps$_tappedSteps");
                                          });
                                        },
                                        targetSteps: target_steps ?? 10000,
                                        isweek: false,
                                        Daysteps: false,
                                        Xaxistitle: 'Weeks',
                                        //onPrevious: _goToPreviousPeriod,
                                        //onNext: _goToNextPeriod,
                                        //showNextArrow: !_isCurrentPeriod(),
                                        isyears: false

                                    )
                                  else if (Reports == "Year")
                                      buildStepsChartWidget(
                                          context: context,
                                          size: size,
                                          title: "Avg Monthly Steps",
                                          data: _stepsData1,
                                          xValueMapper: (d, _) => d.monthName,
                                          maxInterval: maxinterval,
                                          hasdata: hasdata!,
                                          nodatamessage: nodatamessage,
                                          onPointTap: (details) {
                                            setState(() {
                                              // print("_tappedSteps${details.dataPoints}");
                                              _tappedIndex = details.pointIndex;
                                              _tappedSteps = details.dataPoints![details.pointIndex!].y as int;
                                              // print("_tappedSteps$_tappedSteps");
                                            });
                                          },
                                          targetSteps: target_steps ?? 10000,
                                          isweek: false,
                                          Daysteps: false,
                                          Xaxistitle: 'Months',
                                          //onPrevious: _goToPreviousPeriod,
                                          //onNext: _goToNextPeriod,
                                          //showNextArrow: !_isCurrentPeriod(),
                                          isyears: false
                                      )
                                    else if (Reports == "Multi-Year")
                                        buildStepsChartWidget(
                                            context: context,
                                            size: size,
                                            title: "Avg Yearly Steps",
                                            data: _stepsData1,
                                            xValueMapper: (d, _) => d.year,
                                            maxInterval: maxinterval,
                                            hasdata: hasdata!,
                                            nodatamessage: nodatamessage,
                                            onPointTap: (details) {
                                              setState(() {
                                                // print("_tappedSteps${details.dataPoints}");
                                                _tappedIndex = details.pointIndex;
                                                _tappedSteps = details.dataPoints![details.pointIndex!].y as int;
                                                // print("_tappedSteps$_tappedSteps");
                                              });
                                            },
                                            targetSteps: target_steps ?? 10000,
                                            isweek: false,
                                            Daysteps: false,
                                            Xaxistitle: 'Years',
                                            //onPrevious: _goToPreviousPeriod,
                                            //onNext: _goToNextPeriod,
                                            //showNextArrow: !_isCurrentPeriod(),
                                            isyears: true

                                        ),
                              // Loading overlay
                              if (_isLoading)
                                Positioned.fill(
                                  child: Shimmer.fromColors(
                                    baseColor: Colors.grey[300]!,
                                    highlightColor: Colors.grey[100]!,
                                    child: Container(
                                      width: double.infinity,
                                      //height: MediaQuery.of(context).size.height * 0.40,
                                      height: size.height * 0.5,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: 20,),
                          stespsvalue == null ?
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
                                      color: Color(0xFFffffff), // Card background color
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(
                                        color: Colors.grey.shade500,
                                        width: 1.0,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        // Top section with image and text
                                        SizedBox(height: 25),
                                        // row1
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.center,
                                              children: [
                                                Text(
                                                    AppText.steps_count,
                                                    style: Apptextstyle.s12wcb
                                                ),
                                                SizedBox(height: 10,),
                                                Container(
                                                  padding: EdgeInsets.zero,
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                      color: AppColors.Steps_color, // Border color for Systolic
                                                      width: 1.0,
                                                    ),
                                                    borderRadius: BorderRadius.circular(5), // Optional: Rounded corners
                                                  ),
                                                  child: Padding(
                                                    padding: EdgeInsets.symmetric(horizontal: 4),
                                                    child: Text(
                                                        stespsvalue != null ? '$stespsvalue steps' : '',
                                                        style: Apptextstyle.s12wbcv
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.center,
                                              children: [
                                                Text(
                                                  AppText.distance,
                                                  style: Apptextstyle.s12wcb ,
                                                ),
                                                SizedBox(height: 10,),
                                                Container(
                                                  padding: EdgeInsets.zero,
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                      color: AppColors.Steps_color, // Border color for Systolic
                                                      width: 1.0,
                                                    ),
                                                    borderRadius: BorderRadius.circular(5), // Optional: Rounded corners
                                                  ),
                                                  child: Padding(
                                                    padding: EdgeInsets.symmetric(horizontal: 4),
                                                    child: Text(
                                                        milesValue != null ? '${numberFormatter.format(milesValue)} mi' : '0 mi',
                                                        style: Apptextstyle.s12wbcv
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.center,
                                              children: [
                                                Text(
                                                    AppText.cal_burnt,
                                                    style: Apptextstyle.s12wcb
                                                ),
                                                SizedBox(height: 10,),
                                                Row(
                                                  children: [
                                                    Container(
                                                      padding: EdgeInsets.zero,
                                                      decoration: BoxDecoration(
                                                        border: Border.all(
                                                          color: AppColors.Steps_color, // Border color for Systolic
                                                          width: 1.0,
                                                        ),
                                                        borderRadius: BorderRadius.circular(5), // Optional: Rounded corners
                                                      ),
                                                      child: Padding(
                                                        padding: EdgeInsets.symmetric(horizontal: 4),
                                                        child: Text(
                                                            calValue != null ? '${numberFormatter.format(calValue)} kcal' : '0 kcal',
                                                            style: Apptextstyle.s12wbcv
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 4,),
                                                    GestureDetector(
                                                      onTap: () => _toggletextinfo(), // Toggle text on icon click
                                                      child: Icon(
                                                        Icons.info_outline_rounded,
                                                        color:is_steps?Colors.indigo : Color(0xFF997f7f),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            )

                                          ],
                                        ),
                                        SizedBox(height: 10),
                                        Column(
                                          children: [
                                            AnimatedSize(
                                              duration: Duration(milliseconds: 300),
                                              curve: Curves.easeInCubic,
                                              child: AnimatedOpacity(
                                                opacity: is_steps? 1.0 : 0.0,
                                                duration: Duration(milliseconds: 300),
                                                child: is_steps
                                                    ?  Center(
                                                  child: Padding(padding: const EdgeInsets.all(10),
                                                    child: Text(
                                                      AppText.steps_info,
                                                      style: TextStyle(fontSize: 12.0),
                                                      textAlign: TextAlign.center,
                                                    ),
                                                  ),
                                                )
                                                    : SizedBox.shrink(),
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text('Target Daily Steps are ${NumberFormat.decimalPattern('en_US').format(day_target_steps)}',
                                                style: Apptextstyle.s12wbcG
                                            )
                                          ],
                                        ),
                                        SizedBox(height: 10,),
                                        if(target_visible)
                                          Row(
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                Reports == 'Month'
                                                    ? 'Current Actual Weekly Average Steps is '
                                                    '${NumberFormat.decimalPattern('en_US').format(dailyAvgSteps)}'
                                                    : 'Current Actual Daily Average Steps is '
                                                    '${NumberFormat.decimalPattern('en_US').format(dailyAvgSteps)}',
                                                style: Apptextstyle.s12wbcp,
                                              )
                                            ],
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
                                        alignment: Alignment.center, // Align children to center
                                        children: [
                                          Opacity(
                                            opacity: _opacityAnimation.value, // Apply the opacity to the container
                                            child: Container(
                                              width: 45,
                                              height: 45,
                                              decoration: BoxDecoration(
                                                color: AppColors.Steps_color, // Background color remains constant
                                                shape: BoxShape.rectangle, // Optional: make it circular
                                              ),
                                            ),
                                          ),
                                          Container(
                                            width: 45,
                                            height: 45,
                                            decoration: BoxDecoration(
                                              image: DecorationImage(
                                                image: AssetImage(Appimages.Steps_logo),
                                                fit: BoxFit.cover, // Image remains static
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                                // if(target_visible)
                              ],
                            ),
                          ),
                          //SizedBox(height: 10,),

                          SizedBox(height: 10,),
                          _isLoading ?
                          Center(child: Image.asset(
                            Appimages.applogo,
                            height: size.height * 0.07,
                            fit: BoxFit.contain,
                          ),) :
                          Padding(
                            padding:  EdgeInsets.only(left: 30,right: 15, bottom: 10),
                            child: Container(
                              decoration: BoxDecoration(
                                // color:  Colors.white,// Card background color
                                borderRadius: BorderRadius.circular(5),
                                /*boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.5), // Shadow color
                            spreadRadius: 2,
                            blurRadius: 5,
                            offset: Offset(0, 3), // Shadow position
                          ),
                        ],*/
                                // border: Border.all(
                                //   color: Colors.grey, // Border color
                                //   width: 1.0, // Border width
                                // ),
                              ),
                              child:  Card(
                                color: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5)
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
                                              color:AppColors.othersT, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 30),
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(20, 8, 0, 0),
                                      child: Row(
                                        //mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment: CrossAxisAlignment.center,// Spreads children evenly
                                        children: [
                                          Expanded(
                                            child: Text(
                                              Reports,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.othersT,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.left, // Centers the text within its space
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              AppText.avgstesp,
                                              style: Apptextstyle.swbothers,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              AppText.dmil,
                                              style: Apptextstyle.swbothers,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              AppText.kcal,
                                              style: Apptextstyle.swbothers,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                    SizedBox(
                                      child: ListView.builder(
                                        padding: const EdgeInsets.symmetric(horizontal: 10),
                                        shrinkWrap: true,
                                        physics: NeverScrollableScrollPhysics(),
                                          itemCount: tableData.length,
                                          itemBuilder: (context, index) {
                                            final data = tableData[index];

                                            return Padding(
                                              padding: const EdgeInsets.all(8.0),
                                              child: Column(
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          Reports == 'Day'
                                                              ? DateFormat('MMM dd, yyyy HH:mm').format(data.date)
                                                              : Reports == 'Month'
                                                              ? data.monthName
                                                              : Reports == 'Year'
                                                              ? DateFormat("MMM").format(data.date)
                                                              : Reports == 'Multi-Year'
                                                              ? DateFormat("yyyy").format(data.date)
                                                              : data.day,
                                                          style: const TextStyle(fontSize: 12),
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: Center(
                                                          child: Text(
                                                            NumberFormat.decimalPattern('en_US')
                                                                .format(data.dailySteps),
                                                            style: const TextStyle(fontSize: 12),
                                                          ),
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: Center(
                                                          child: Text(
                                                            numberFormatter.format(data.miles),
                                                            style: const TextStyle(fontSize: 12),
                                                          ),
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: Center(
                                                          child: Text(
                                                            numberFormatter.format(data.caloriesBurned),
                                                            style: const TextStyle(fontSize: 12),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const Divider(),
                                                ],
                                              ),
                                            );
                                          }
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
                )

            )
        )
    );
  }

  Widget buildStepsChartWidget({
    required BuildContext context,
    required Size size,
    required String title,
    required List<StepsData> data,
    required double maxInterval,
    required Function(ChartPointDetails) onPointTap,
    required String Function(StepsData, int) xValueMapper,
    required int targetSteps,
    required bool isweek,
    required bool Daysteps,
    required bool isyears,
    required String Xaxistitle,
    required String hasdata,
    String? nodatamessage,
    //required VoidCallback onPrevious,
   // required VoidCallback onNext,
    //required bool showNextArrow,
  }) {
    // ✅ Use MediaQuery to get screen dimensions
    final screenSize = MediaQuery.of(context).size;
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    // ✅ Always use portrait height (the larger of height or width)
    final portraitHeight = screenSize.height > screenSize.width
        ? screenSize.height
        : screenSize.width;
    final chartHeight = portraitHeight * 0.5;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
      ),
      height: chartHeight,
      child: Stack(
        children: [
          SfCartesianChart(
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
            // tooltipBehavior: TooltipBehavior(
            //     enable: true,
            //     textStyle: TextStyle(
            //         color: Colors.white,
            //         fontWeight: FontWeight.bold
            //     )
            //   // ✅ Custom formatter for tooltip text
            // ),
            tooltipBehavior: _stepsTooltipBehavior,
            //margin: const EdgeInsets.only(left: 10),
            plotAreaBorderWidth: 0,
            backgroundColor: AppColors.White,
            title: ChartTitle(text: title),
            /// ✅ Use CategoryAxis for String-based x-axis
            primaryXAxis: Daysteps
                ? NumericAxis(
              minimum: 0,
              maximum: 24,
              interval: 2,
              title: AxisTitle(text: Xaxistitle),
              majorTickLines: const MajorTickLines(size: 0),
              majorGridLines: const MajorGridLines(width: 0),
              axisLine: const AxisLine(
                width: 1,
                color: Colors.grey,
              ),
              labelStyle: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
              edgeLabelPlacement: EdgeLabelPlacement.shift,
            )
                : isyears
                ? CategoryAxis(
              title: AxisTitle(text: Xaxistitle),
              labelStyle: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
              majorTickLines: const MajorTickLines(width: 0),
              majorGridLines: const MajorGridLines(width: 0),
            )
                : CategoryAxis(
              title: AxisTitle(text: Xaxistitle),
              labelStyle: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
              majorTickLines: const MajorTickLines(size: 0),
              majorGridLines: const MajorGridLines(width: 0),
              axisLine: const AxisLine(
                width: 1,
                color: Colors.grey,
              ),
              //labelPlacement: LabelPlacement.onTicks,
              edgeLabelPlacement: EdgeLabelPlacement.shift,
            ),
            /// ✅ Numeric Y-Axis for step count
            primaryYAxis: NumericAxis(
              title: const AxisTitle(
                text: 'Steps',
                // textStyle: TextStyle(color: AppColors.contentColorBlack),
              ),
              minimum: 0,
              maximum: maxInterval,
              interval: maxInterval / 10,
              labelStyle: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: Colors.black
              ),
              majorTickLines: const MajorTickLines(width: 0),
              majorGridLines: const MajorGridLines(width: 0),
              numberFormat: NumberFormat.decimalPattern('en_US'),
              plotBands: [
                /// 🎯 Target Line
                isweek == false ?PlotBand(
                  isVisible: true,
                  start: targetSteps.toDouble(),
                  end: targetSteps.toDouble(),
                  borderWidth: 2,
                  borderColor: AppColors.target_color,
                  textStyle: const TextStyle(color: Colors.green, fontSize: 12,),
                  horizontalTextAlignment: TextAnchor.middle,
                  verticalTextAlignment: TextAnchor.start,
                ):
                PlotBand(
                  isVisible: true,
                  start: targetSteps.toDouble(),
                  end: targetSteps.toDouble(),
                  borderWidth: 0,
                  borderColor: AppColors.target_color,
                  textStyle: const TextStyle(color: Colors.green, fontSize: 12,),
                  horizontalTextAlignment: TextAnchor.middle,
                  verticalTextAlignment: TextAnchor.start,
                )
              ],
            ),
            series: <CartesianSeries>[
              // Daysteps == true ?ColumnSeries<StepsData, String>(
              //   name: AppText.steps,
              //   dataSource: data,
              //   xValueMapper: xValueMapper, // ✅ shows "08:00" in tooltip
              //   yValueMapper: (StepsData d, _) => d.dailySteps,
              //   //dataLabelMapper: (StepsData d, _) => '${d.labelHour} : ${d.dailySteps}',
              //   dataLabelSettings: const DataLabelSettings(isVisible: false),
              //   //emptyPointSettings: EmptyPointSettings(mode: EmptyPointMode.zero),
              //   color: AppColors.steps_graph,
              //   onPointTap: onPointTap,
              //   width: 0.8,      // Bar width (0 to 1). 0.6 is typically good.
              //   spacing: 0.1,
              // ):
              // ColumnSeries<StepsData, String>(
              //   name: AppText.steps,
              //   dataSource: data,
              //   xValueMapper: xValueMapper,  // ✅ shows "08:00" in tooltip
              //   yValueMapper: (StepsData d, _) => d.dailySteps,
              //   //dataLabelMapper: (StepsData d, _) => '${d.labelHour} : ${d.dailySteps}',
              //   dataLabelSettings: const DataLabelSettings(isVisible: false),
              //   //emptyPointSettings: EmptyPointSettings(mode: EmptyPointMode.zero),
              //   color: AppColors.steps_graph,
              //   onPointTap: onPointTap,
              //   width: 0.8,      // Bar width (0 to 1). 0.6 is typically good.
              //   spacing: 0.1,
              // )
              Daysteps == true
                  ? ColumnSeries<StepsData, double>(
                name: AppText.steps,
                animationDuration: 0,
                dataSource: data,
                xValueMapper: (StepsData d, _) {
                  return double.parse(d.labelHour.split(':')[0]);
                },
                yValueMapper: (StepsData d, _) => d.dailySteps,
                dataLabelSettings: const DataLabelSettings(
                  isVisible: false,
                ),
                color: AppColors.steps_graph,
                onPointTap: onPointTap,
                width: 0.8,
                spacing: 0.1,
              )
                  : ColumnSeries<StepsData, String>(
                name: AppText.steps,
                animationDuration: 0,
                dataSource: data,
                xValueMapper: xValueMapper,
                yValueMapper: (StepsData d, _) => d.dailySteps,
                dataLabelSettings: const DataLabelSettings(
                  isVisible: false,
                ),
                color: AppColors.steps_graph,
                onPointTap: onPointTap,
                width: 0.8,
                spacing: 0.1,
              ),
            ],
          ),

        ],
      ),
    );
  }




}









