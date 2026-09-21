



import 'dart:async';

import 'package:azpire_new/Controller/weight_controller.dart';
import 'package:azpire_new/Model/weight_model.dart';
import 'package:azpire_new/View/add_weight.dart';
import 'package:azpire_new/View/profile.dart';
import 'package:azpire_new/menu/NavMneu.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/utils/appimages.dart';
import 'package:azpire_new/widgets/Appexithelper.dart';
import 'package:azpire_new/widgets/shimmer_effects.dart';
import 'package:azpire_new/widgets/text_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_holo_date_picker/date_picker.dart';
import 'package:flutter_holo_date_picker/i18n/date_picker_i18n.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../Controller/addweight_controller.dart';
import '../email_screen/verification_otp.dart';
import '../utils/apptext.dart';
import '../utils/apptextstyle.dart';
import 'package:azpire_new/widgets/disclaimers.dart';
import 'Dashboard_screen.dart';


class WeightChart extends StatefulWidget {
  var name;
  var email, profile, noti_count;

  WeightChart({
    Key? key,
    required this.name,
    required this.email,
    required this.profile,
    required this.noti_count,
  }) : super(key: key);

  @override
  State<WeightChart> createState() => _WeightChartState();
}

class _WeightChartState extends State<WeightChart>
    with SingleTickerProviderStateMixin {
  // ============================================================
  // STATE VARIABLES
  // ============================================================

  bool _isDisposed = false;
  bool _isDialogShown = false;

  List<WeightChartData> chartData = [];
  List<WeightChartData> chartData1 = [];
  List<WeightChart> chartData2 = [];
  bool _tooltipsShownForCurrentChart = false;
  String Reports = 'Day';
  String currentTitle = 'Daily Weight Average';

  bool selectColor = false;
  bool isLoading = false;
  bool is_weight = false;

  String? mainDate;
  DateTime? selectedDate;
  double? weightrate;
  var bmi1;
  String? mainDate1;

  late Animation<double> _opacityAnimation;
  late AnimationController _controller;

  final WeightController weightcontroller =
  Get.put(WeightController());

  final AddWeightController addweightcontroller =
  Get.put(AddWeightController());

  final _advancedDrawerController =
  AdvancedDrawerController();

  List<WeightChartData> weekChart = [];
  List<WeightChartData> monthChart = [];
  List<WeightChartData> yearChart = [];

  int? fromYear;
  int? toYear;
  int? fromMonth;
  int? toMonth;

  String yearPickerLabel = "Pick Years";
  String? Upto;

  int? target_weight;
  int? target_bmi;

  String? username;
  var name;
  var email;
  var pofileimage;
  var noti_count;

  String? hasdata;
  String? nodatamessage;

  final TextEditingController _dateController =
  TextEditingController();

  final TextEditingController weight =
  TextEditingController();

  final TextEditingController height =
  TextEditingController();

  final DateFormat _dateFormat =
  DateFormat('MM-dd-yyyy');

  int? heightFeet;
  int? heightInches;

  // ============================================================
  // TOOLTIP
  // ============================================================

  late TooltipBehavior _weightTooltipBehavior;
  late TooltipBehavior _bmiTooltipBehavior;

  Timer? _weightTooltipTimer;
  Timer? _bmiTooltipTimer;
  int _chartRequestId = 0;

  // ============================================================
  // INITIALIZATION
  // ============================================================

  @override
  void initState() {
    super.initState();

    _weightTooltipBehavior = TooltipBehavior(
      enable: true,
      shouldAlwaysShow: true,
      duration: 5000,
      textStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );

    _bmiTooltipBehavior = TooltipBehavior(
      enable: true,
      shouldAlwaysShow: true,
      duration: 5000,
      textStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );

    loadUsername();
    Day_Chart();

    mainDate =
        DateFormat('MMMM dd, yyyy').format(DateTime.now());

    mainDate1 =
        DateFormat('MMMM dd, yyyy').format(DateTime.now());

    selectedDate = DateTime.now();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);

    _opacityAnimation = Tween<double>(
      begin: 1.0,
      end: 0.7,
    ).animate(_controller);
  }

  @override
  void dispose() {
    _isDisposed = true;

    _controller.dispose();

    _dateController.dispose();
    weight.dispose();
    height.dispose();

    _weightTooltipTimer?.cancel();
    _bmiTooltipTimer?.cancel();

    super.dispose();
  }

  // ============================================================
  // TOOLTIP METHODS
  // ============================================================

  void _cancelTooltipTimers() {
    _weightTooltipTimer?.cancel();
    _bmiTooltipTimer?.cancel();

    _weightTooltipTimer = null;
    _bmiTooltipTimer = null;
    // Reset the flag when cancelling
    _tooltipsShownForCurrentChart = false;
  }

  void _showWeightTooltip() {
    if (_isDisposed || !mounted) return;

    _weightTooltipTimer?.cancel();

    if (chartData.isEmpty) return;

    final int index = chartData.indexWhere(
          (data) => data.weightrate > 0,
    );

    if (index == -1) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isDisposed || !mounted) return;

      Future.delayed(
        const Duration(milliseconds: 500),
            () {
          if (_isDisposed || !mounted) return;

          if (chartData.isEmpty) return;

          final int currentIndex = chartData.indexWhere(
                (data) => data.weightrate > 0,
          );

          if (currentIndex == -1) return;

          try {
            _weightTooltipBehavior.showByIndex(
              0,
              currentIndex,
            );

            _weightTooltipTimer = Timer(
              const Duration(seconds: 5),
                  () {
                if (_isDisposed || !mounted) return;

                try {
                  _weightTooltipBehavior.hide();
                } catch (e) {
                  debugPrint(
                    'Error hiding weight tooltip: $e',
                  );
                }
              },
            );
          } catch (e) {
            debugPrint(
              'Error showing weight tooltip: $e',
            );
          }
        },
      );
    });
  }

  void _showBmiTooltip() {
    if (_isDisposed || !mounted) return;

    _bmiTooltipTimer?.cancel();

    if (chartData.isEmpty) return;

    final int index = chartData.indexWhere(
          (data) => data.bmidata > 0,
    );

    if (index == -1) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isDisposed || !mounted) return;

      Future.delayed(
        const Duration(milliseconds: 500),
            () {
          if (_isDisposed || !mounted) return;

          if (chartData.isEmpty) return;

          final int currentIndex = chartData.indexWhere(
                (data) => data.bmidata > 0,
          );

          if (currentIndex == -1) return;

          try {
            _bmiTooltipBehavior.showByIndex(
              0,
              currentIndex,
            );

            _bmiTooltipTimer = Timer(
              const Duration(seconds: 5),
                  () {
                if (_isDisposed || !mounted) return;

                try {
                  _bmiTooltipBehavior.hide();
                } catch (e) {
                  debugPrint(
                    'Error hiding BMI tooltip: $e',
                  );
                }
              },
            );
          } catch (e) {
            debugPrint(
              'Error showing BMI tooltip: $e',
            );
          }
        },
      );
    });
  }

  // void _showTooltipsAfterChartLoad() {
  //   if (_isDisposed || !mounted) return;
  //
  //   _cancelTooltipTimers();
  //
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     if (_isDisposed || !mounted) return;
  //
  //     Future.delayed(
  //       const Duration(milliseconds: 500),
  //           () {
  //         if (_isDisposed || !mounted) return;
  //
  //         if (chartData.isEmpty) return;
  //
  //         _showWeightTooltip();
  //         _showBmiTooltip();
  //       },
  //     );
  //   });
  // }
  // FIXED: Central method to show tooltips for any chart
  void _showTooltipsAfterChartLoad() {
    if (_isDisposed || !mounted) return;

    // Prevent duplicate tooltip shows
    if (_tooltipsShownForCurrentChart) {
      debugPrint('Tooltips already shown for this chart');
      return;
    }

    // Only show if we have data
    if (hasdata != "true") {
      debugPrint('No data to show tooltips for');
      return;
    }

    _cancelTooltipTimers();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isDisposed || !mounted) return;

      // Wait for chart to render completely
      Future.delayed(
        const Duration(milliseconds: 600),
            () {
          if (_isDisposed || !mounted) return;

          if (chartData.isEmpty) {
            debugPrint('Chart data is empty');
            return;
          }

          // Mark as shown to prevent duplicates
          _tooltipsShownForCurrentChart = true;

          // Show both tooltips
          _showWeightTooltip();
          _showBmiTooltip();

          debugPrint('Tooltips shown for ${Reports} chart');
        },
      );
    });
  }

  // NEW: Reset tooltip flag when changing periods
  void _resetTooltipState() {
    _tooltipsShownForCurrentChart = false;
    _cancelTooltipTimers();
  }
  void _toggletextinfo() {
    if (mounted && !_isDisposed) {
      setState(() {
        is_weight = !is_weight;
      });
    }
  }

  // ============================================================
  // PERIOD HELPERS
  // ============================================================

  bool get _isAtCurrentPeriod {
    final selected = selectedDate ?? _today;

    if (Reports == 'Day') {
      return DateUtils.isSameDay(selected, _today);
    }

    if (Reports == 'Week') {
      return DateUtils.isSameDay(selected, _today);
    }

    if (Reports == 'Month') {
      return selected.year == _today.year &&
          selected.month == _today.month;
    }

    if (Reports == 'Year') {
      return selected.year == _today.year;
    }

    if (Reports == 'Multi-Year') {
      return (toYear ?? _today.year) >= _today.year;
    }

    return true;
  }

  DateTime get _today {
    final now = DateTime.now();

    return DateTime(
      now.year,
      now.month,
      now.day,
    );
  }

  // ============================================================
  // USERNAME
  // ============================================================

  Future<void> loadUsername() async {
    if (_isDisposed || !mounted) return;

    final prefs =
    await SharedPreferences.getInstance();

    if (mounted && !_isDisposed) {
      setState(() {
        username = prefs.getString("name");
      });
    }
  }

  // ============================================================
  // LOADING
  // ============================================================

  void simulateLoading(Function chartFunction) async {
    if (_isDisposed || !mounted) return;
    _resetTooltipState();

    setState(() {
      isLoading = true;
    });

    await Future.delayed(
      const Duration(seconds: 2),
    );

    if (_isDisposed || !mounted) return;

    chartFunction();

    loadUsername();
  }

  // ============================================================
  // POSSESSIVE
  // ============================================================

  String makePossessive(String? name) {
    if (name == null || name.trim().isEmpty) {
      return '';
    }

    name = name.trim();

    if (name.endsWith('s') ||
        name.endsWith('S')) {
      return "$name'";
    }

    return "$name's";
  }

  // ============================================================
  // DAY CHART
  // ============================================================

  Future<void> Day_Chart() async {
    final int requestId = ++_chartRequestId;

    if (_isDisposed || !mounted) return;

    _resetTooltipState();

    setState(() {
      isLoading = true;
      _isDialogShown = false;
    });

    final SharedPreferences prefs =
    await SharedPreferences.getInstance();

    final userId =
        prefs.getString('user_id') ?? "";

    try {
      final result =
      await weightcontroller.Day_Chart(
        userId,
        DateFormat('yyyy-MM-dd').format(
          selectedDate ?? DateTime.now(),
        ),
      );

      if (_isDisposed || !mounted) return;

      final List<WeightChartData> data =
          result['chartData'] ?? [];

      final double dayWeight =
          double.tryParse(
            result['weight']?.toString() ?? '',
          ) ??
              0.0;

      final String bmi =
          result['bmi']?.toString() ?? '0';

      final String currentHasData =
          result['has_data']?.toString() ?? 'false';

      setState(() {
        chartData = data;
        chartData1 = data;

        weightrate = dayWeight;
        bmi1 = bmi;

        target_weight =
        result['weight_target'];

        target_bmi =
        result['bmi_target'];

        hasdata = currentHasData;

        nodatamessage =
        result['no_data_message'];
      });
      if (currentHasData == "true") {
        // Use a longer delay to ensure chart is rendered
        Future.delayed(const Duration(milliseconds: 500), () {
          if (!_isDisposed && mounted) {
            _showTooltipsAfterChartLoad();
          }
        });
      }

      // Only call this ONCE
      // if (currentHasData == "true") {
      //   _showTooltipsAfterChartLoad();
      // }

      // ========================================================
      // ADD WEIGHT DIALOG
      // ========================================================

      final DateTime today =
      DateTime.now();

      final DateTime selected =
          selectedDate ?? today;

      final bool isCurrentDate =
          selected.year == today.year &&
              selected.month == today.month &&
              selected.day == today.day;

      if (currentHasData == "false" &&
          isCurrentDate &&
          !_isDialogShown &&
          mounted &&
          !_isDisposed) {
        _isDialogShown = true;

        WidgetsBinding.instance
            .addPostFrameCallback((_) {
          if (mounted && !_isDisposed) {
            showAddWeightDialog();
          }
        });
      }
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      debugPrint(
        'Error fetching day weight chart: $e',
      );
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      if (mounted && !_isDisposed) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // WEEK CHART
  // ============================================================

  Future<void> Week_Chart() async {

    final int requestId = ++_chartRequestId;

    if (_isDisposed || !mounted) return;
    _resetTooltipState();

    setState(() {
      isLoading = true;
    });

    final SharedPreferences prefs =
    await SharedPreferences.getInstance();

    final user_id =
        prefs.getString('user_id') ?? "";

    try {
      final result =
      await weightcontroller.Week_Chart(
        user_id,
        DateFormat('yyyy-MM-dd').format(
          selectedDate ?? DateTime.now(),
        ),
      );

      if (_isDisposed || !mounted) return;

      final List<WeightChartData> data =
          result['chartData'] ?? [];

      final String mainDateString =
          result['mainDate']?.toString() ?? '';

      final double weekWeight =
          double.tryParse(
            result['weight']?.toString() ?? '',
          ) ??
              0.0;

      final String bmi =
          result['bmi']?.toString() ?? '0';

      String formattedDate = '';

      try {
        final DateTime parsedMainDateTime =
        DateTime.parse(mainDateString);

        formattedDate =
            DateFormat('MMM dd, yyyy')
                .format(parsedMainDateTime);
      } catch (e) {
        debugPrint(
          'Error parsing main date: $e',
        );

        formattedDate = mainDateString;
      }

      if (mounted && !_isDisposed) {
        setState(() {
          chartData =
              result['chartData'] ?? [];

          chartData1 =
              result['tableData'] ?? [];

          mainDate = formattedDate;

          weightrate = weekWeight;
          bmi1 = bmi;

          target_weight =
          result['weight_target'];

          target_bmi =
          result['bmi_target'];

          hasdata =
          result["has_data"];

          nodatamessage =
          result["no_data_message"];
        });
      }
      if (hasdata == "true") {
        // Use a longer delay to ensure chart is rendered
        Future.delayed(const Duration(milliseconds: 500), () {
          if (!_isDisposed && mounted) {
            _showTooltipsAfterChartLoad();
          }
        });
      }

    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      debugPrint(
        'Error fetching weight chart: $e',
      );
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      if (mounted && !_isDisposed) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // MONTH CHART
  // ============================================================

  Future<void> Month_Chart() async {

    final int requestId = ++_chartRequestId;

    if (_isDisposed || !mounted) return;
    _resetTooltipState();

    setState(() {
      isLoading = true;
    });

    final SharedPreferences prefs =
    await SharedPreferences.getInstance();

    final user_id =
        prefs.getString('user_id') ?? "";

    try {
      final result =
      await weightcontroller.Month_Chart(
        user_id,
        DateFormat('yyyy-MM').format(
          selectedDate ?? DateTime.now(),
        ),
      );

      if (_isDisposed || !mounted) return;

      final List<WeightChartData> data =
          result['chartData'] ?? [];

      final List<WeightChartData> data1 =
          result['reversetable'] ?? [];

      final String mainDateString =
          result['mainDate']?.toString() ?? '';

      final double monthWeight =
          double.tryParse(
            result['weight']?.toString() ?? '',
          ) ??
              0.0;

      final String bmi =
          result['bmi']?.toString() ?? '0';

      String formattedDate = '';

      try {
        final DateTime parsedMainDateTime =
        DateTime.parse(mainDateString);

        formattedDate =
            DateFormat('MMM dd, yyyy')
                .format(parsedMainDateTime);
      } catch (e) {
        debugPrint(
          'Error parsing main date: $e',
        );

        formattedDate = mainDateString;
      }

      if (mounted && !_isDisposed) {
        setState(() {
          chartData = data;
          chartData1 = data1;

          mainDate = formattedDate;

          weightrate = monthWeight;
          bmi1 = bmi;

          target_weight =
          result['weight_target'];

          target_bmi =
          result['bmi_target'];

          hasdata =
          result["has_data"];

          nodatamessage =
          result["no_data_message"];
        });
      }
      if (result["has_data"] == "true") {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (!_isDisposed && mounted) {
            _showTooltipsAfterChartLoad();
          }
        });
      }
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      debugPrint(
        'Error fetching weight Month chart: $e',
      );
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      if (mounted && !_isDisposed) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // YEAR CHART
  // ============================================================

  Future<void> Year_Chart() async {

    final int requestId = ++_chartRequestId;

    if (_isDisposed || !mounted) return;
    _resetTooltipState();

    setState(() {
      isLoading = true;
    });

    final SharedPreferences prefs =
    await SharedPreferences.getInstance();

    final user_id =
        prefs.getString('user_id') ?? "";

    try {
      final result =
      await weightcontroller.Year_Chart(
        user_id,
        DateFormat('yyyy-MM').format(
          selectedDate ?? DateTime.now(),
        ),
      );

      if (_isDisposed || !mounted) return;

      final List<WeightChartData> data =
          result['chartData'] ?? [];

      final List<WeightChartData> data1 =
          result['reversetable'] ?? [];

      final String mainDateString =
          result['mainDate']?.toString() ?? '';

      final double yearWeight =
          double.tryParse(
            result['weight']?.toString() ?? '',
          ) ??
              0.0;

      final String bmi =
          result['bmi']?.toString() ?? '0';

      String formattedDate = '';

      try {
        final DateTime parsedMainDateTime =
        DateFormat(
          'yyyy-MM-dd HH:mm:ss',
        ).parse(mainDateString);

        formattedDate =
            DateFormat('MMM dd, yyyy')
                .format(parsedMainDateTime);
      } catch (e) {
        debugPrint(
          'Error parsing main date: $e',
        );

        formattedDate = mainDateString;
      }

      if (mounted && !_isDisposed) {
        setState(() {
          chartData = data;
          chartData1 = data1;

          mainDate = formattedDate;

          weightrate = yearWeight;
          bmi1 = bmi;

          target_weight =
          result['weight_target'];

          target_bmi =
          result['bmi_target'];

          hasdata =
          result["has_data"];

          nodatamessage =
          result["no_data_message"];
        });
      }
      if (result["has_data"] == "true") {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (!_isDisposed && mounted) {
            _showTooltipsAfterChartLoad();
          }
        });
      }
    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      debugPrint(
        'Error fetching weight chart: $e',
      );
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      if (mounted && !_isDisposed) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // MULTI YEAR CHART
  // ============================================================

  Future<void> MultiYear_Chart() async {

    final int requestId = ++_chartRequestId;

    if (_isDisposed || !mounted) return;
    _resetTooltipState();

    setState(() {
      isLoading = true;
    });

    final SharedPreferences prefs =
    await SharedPreferences.getInstance();

    final user_id =
        prefs.getString('user_id') ?? "";

    try {
      final result =
      await weightcontroller.MultiYear_Chart(
        user_id,
        toYear!,
      );

      if (_isDisposed || !mounted) return;

      final List<WeightChartData> data =
          result['chartData'] ?? [];

      final List<WeightChartData> data1 =
          result['reversetable'] ?? [];

      final String mainDateString =
          result['mainDate']?.toString() ?? '';

      final double yearWeight =
          double.tryParse(
            result['weight']?.toString() ?? '',
          ) ??
              0.0;

      final String bmi =
          result['bmi']?.toString() ?? '0';

      String formattedDate = '';

      try {
        final DateTime parsedMainDateTime =
        DateFormat(
          'yyyy-MM-dd HH:mm:ss',
        ).parse(mainDateString);

        formattedDate =
            DateFormat('MMM dd, yyyy')
                .format(parsedMainDateTime);
      } catch (e) {
        debugPrint(
          'Error parsing main date: $e',
        );

        formattedDate = mainDateString;
      }

      if (mounted && !_isDisposed) {
        setState(() {
          chartData = data;
          chartData1 = data1;

          mainDate = formattedDate;

          weightrate = yearWeight;
          bmi1 = bmi;

          target_weight =
          result['weight_target'];

          target_bmi =
          result['bmi_target'];

          hasdata =
          result["has_data"];

          nodatamessage =
          result["no_data_message"];
        });
      }
      if (result["has_data"] == "true") {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (!_isDisposed && mounted) {
            _showTooltipsAfterChartLoad();
          }
        });
      }

    } catch (e) {
      if (!mounted || requestId != _chartRequestId) return;
      debugPrint(
        'Error fetching weight chart: $e',
      );
    } finally {
      if (!mounted || requestId != _chartRequestId) return;
      if (mounted && !_isDisposed) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // WEIGHT CHART
  // ============================================================

  Future<void> Weight_Chart() async {
    if (_isDisposed || !mounted) return;

    setState(() {
      isLoading = true;
    });

    final SharedPreferences prefs =
    await SharedPreferences.getInstance();

    final user_id =
        prefs.getString('user_id') ?? "";

    try {
      final data =
      await addweightcontroller.Weight_Chart(
        userId: user_id,
      );

      if (mounted && !_isDisposed) {
        setState(() {
          chartData2 =
              data.cast<WeightChart>();

          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint(
        "Error loading daily average weight chart: $e",
      );

      if (mounted && !_isDisposed) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // NAVIGATION
  // ============================================================
  Future<void> _loadCurrentChart() async {
    if (_isDisposed || !mounted) return;

    _resetTooltipState();

    if (Reports == 'Day') {
      await Day_Chart();
    } else if (Reports == 'Week') {
      await Week_Chart();
    } else if (Reports == 'Month') {
      await Month_Chart();
    } else if (Reports == 'Year') {
      await Year_Chart();
    } else if (Reports == 'Multi-Year') {
      await MultiYear_Chart();
    }
  }

  Future<void> _goToPreviousPeriod() async {
    if (_isDisposed ||
        !mounted ||
        isLoading) {
      return;
    }

    _resetTooltipState();

    if (Reports == 'Day') {
      final current =
          selectedDate ?? _today;

      setState(() {
        selectedDate =
            current.subtract(
              const Duration(days: 1),
            );

        mainDate =
            DateFormat('MMMM dd, yyyy')
                .format(selectedDate!);
      });

      await Day_Chart();
      return;
    }

    if (Reports == 'Week') {
      final current =
          selectedDate ?? _today;

      setState(() {
        selectedDate =
            current.subtract(
              const Duration(days: 7),
            );

        mainDate =
            DateFormat('MMMM dd, yyyy')
                .format(selectedDate!);
      });

      await Week_Chart();
      return;
    }

    if (Reports == 'Month') {
      final current =
          selectedDate ?? _today;

      setState(() {
        selectedDate =
            DateTime(
              current.year,
              current.month - 1,
              1,
            );

        mainDate =
            DateFormat('MMMM-yyyy')
                .format(selectedDate!);
      });

      await Month_Chart();
      return;
    }

    if (Reports == 'Year') {
      final current =
          selectedDate ?? _today;

      setState(() {
        selectedDate =
            DateTime(
              current.year - 1,
              1,
              1,
            );

        mainDate =
            DateFormat('MMMM-yyyy')
                .format(selectedDate!);
      });

      await Year_Chart();
      return;
    }

    if (Reports == 'Multi-Year') {
      setState(() {
        toYear =
            (toYear ?? _today.year) - 1;

        Upto = toYear.toString();

        yearPickerLabel =
            toYear.toString();
      });

      await MultiYear_Chart();
    }
  }

  Future<void> _goToNextPeriod() async {
    if (_isDisposed ||
        !mounted ||
        isLoading) {
      return;
    }

    if (_isAtCurrentPeriod) {
      return;
    }

    _resetTooltipState();

    if (Reports == 'Day') {
      final current =
          selectedDate ?? _today;

      DateTime nextDate =
      current.add(
        const Duration(days: 1),
      );

      if (nextDate.isAfter(_today)) {
        nextDate = _today;
      }

      setState(() {
        selectedDate = nextDate;

        mainDate =
            DateFormat('MMMM dd, yyyy')
                .format(selectedDate!);
      });

      await Day_Chart();
      return;
    }

    if (Reports == 'Week') {
      final current =
          selectedDate ?? _today;

      DateTime nextDate =
      current.add(
        const Duration(days: 7),
      );

      if (nextDate.isAfter(_today)) {
        nextDate = _today;
      }

      setState(() {
        selectedDate = nextDate;

        mainDate =
            DateFormat('MMMM dd, yyyy')
                .format(selectedDate!);
      });

      await Week_Chart();
      return;
    }

    if (Reports == 'Month') {
      final current =
          selectedDate ?? _today;

      final currentMonth =
      DateTime(
        _today.year,
        _today.month,
        1,
      );

      DateTime nextMonth =
      DateTime(
        current.year,
        current.month + 1,
        1,
      );

      if (nextMonth.isAfter(currentMonth)) {
        nextMonth = currentMonth;
      }

      setState(() {
        selectedDate = nextMonth;

        mainDate =
            DateFormat('MMMM-yyyy')
                .format(selectedDate!);
      });

      await Month_Chart();
      return;
    }

    if (Reports == 'Year') {
      final current =
          selectedDate ?? _today;

      int nextYear =
          current.year + 1;

      if (nextYear > _today.year) {
        nextYear = _today.year;
      }

      setState(() {
        selectedDate =
            DateTime(
              nextYear,
              1,
              1,
            );

        mainDate =
            DateFormat('MMMM-yyyy')
                .format(selectedDate!);
      });

      await Year_Chart();
      return;
    }

    if (Reports == 'Multi-Year') {
      final nextYear =
          (toYear ?? _today.year) + 1;

      if (nextYear <= _today.year) {
        setState(() {
          toYear = nextYear;

          Upto =
              toYear.toString();

          yearPickerLabel =
              toYear.toString();
        });

        await MultiYear_Chart();
      }
    }
  }

  // ============================================================
  // DATE PICKER - FIXED
  // ============================================================

  Future<void> _openDatePicker() async {
    if (_isDisposed ||
        !mounted ||
        isLoading) {
      return;
    }

    _resetTooltipState();

    if (Reports == 'Multi-Year') {
      final picked =
      await DatePicker.showSimpleDatePicker(
        context,
        initialDate: toYear != null
            ? DateTime(toYear!)
            : _today,
        firstDate:
        DateTime(1960),
        lastDate: _today,
        dateFormat: "yyyy",
        locale:
        DateTimePickerLocale.en_us,
        looping: false,
        titleText:
        'Select End Year',
      );

      if (picked == null) return;

      setState(() {
        toYear = picked.year;

        Upto =
            toYear.toString();

        yearPickerLabel =
            toYear.toString();
      });

      await MultiYear_Chart();
      return;
    }

    String dateFormatString;

    if (Reports == 'Day') {
      dateFormatString =
      'MMMM dd, yyyy';
    } else if (Reports == 'Week') {
      dateFormatString =
      'MMMM dd, yyyy';
    } else if (Reports == 'Month') {
      dateFormatString =
      'MMMM-yyyy';
    } else {
      dateFormatString =
      'MMMM-yyyy';
    }

    final picked =
    await DatePicker.showSimpleDatePicker(
      context,
      initialDate:
      selectedDate ?? _today,
      firstDate:
      DateTime(1960),
      lastDate: _today,
      dateFormat:
      dateFormatString,
      locale:
      DateTimePickerLocale.en_us,
      looping: false,
    );

    if (picked == null) return;

    setState(() {
      if (Reports == 'Day') {
        selectedDate = picked;

        currentTitle =
        'Daily Weight';

        mainDate =
            DateFormat(
              'MMMM dd, yyyy',
            ).format(picked);
      } else if (Reports == 'Week') {
        selectedDate = picked;

        currentTitle =
        'Weekly Weight Average';

        mainDate =
            DateFormat(
              'MMMM dd, yyyy',
            ).format(picked);
      } else if (Reports == 'Month') {
        selectedDate =
            DateTime(
              picked.year,
              picked.month,
              1,
            );

        currentTitle =
        'Monthly Weight Average';

        mainDate =
            DateFormat(
              'MMMM-yyyy',
            ).format(selectedDate!);
      } else if (Reports == 'Year') {
        selectedDate =
            DateTime(
              picked.year,
              1,
              1,
            );

        currentTitle =
        'Yearly Weight Average';

        mainDate =
            DateFormat(
              'MMMM-yyyy',
            ).format(selectedDate!);
      }
    });

    await _loadCurrentChart();
  }
  // Future<void> _loadCurrentChart() async {
  //   if (_isDisposed || !mounted) return;
  //
  //   if (Reports == 'Day') {
  //     await Day_Chart();
  //   } else if (Reports == 'Week') {
  //     await Week_Chart();
  //   } else if (Reports == 'Month') {
  //     await Month_Chart();
  //   } else if (Reports == 'Year') {
  //     await Year_Chart();
  //   } else if (Reports == 'Multi-Year') {
  //     await MultiYear_Chart();
  //   }
  // }
  //
  // Future<void> _goToPreviousPeriod() async {
  //   if (_isDisposed ||
  //       !mounted ||
  //       isLoading) {
  //     return;
  //   }
  //
  //   if (Reports == 'Day') {
  //     final current =
  //         selectedDate ?? _today;
  //
  //     setState(() {
  //       selectedDate =
  //           current.subtract(
  //             const Duration(days: 1),
  //           );
  //
  //       mainDate =
  //           DateFormat('MMMM dd, yyyy')
  //               .format(selectedDate!);
  //     });
  //
  //     await Day_Chart();
  //     return;
  //   }
  //
  //   if (Reports == 'Week') {
  //     final current =
  //         selectedDate ?? _today;
  //
  //     setState(() {
  //       selectedDate =
  //           current.subtract(
  //             const Duration(days: 7),
  //           );
  //
  //       mainDate =
  //           DateFormat('MMMM dd, yyyy')
  //               .format(selectedDate!);
  //     });
  //
  //     await Week_Chart();
  //     return;
  //   }
  //
  //   if (Reports == 'Month') {
  //     final current =
  //         selectedDate ?? _today;
  //
  //     setState(() {
  //       selectedDate =
  //           DateTime(
  //             current.year,
  //             current.month - 1,
  //             1,
  //           );
  //
  //       mainDate =
  //           DateFormat('MMMM-yyyy')
  //               .format(selectedDate!);
  //     });
  //
  //     await Month_Chart();
  //     return;
  //   }
  //
  //   if (Reports == 'Year') {
  //     final current =
  //         selectedDate ?? _today;
  //
  //     setState(() {
  //       selectedDate =
  //           DateTime(
  //             current.year - 1,
  //             1,
  //             1,
  //           );
  //
  //       mainDate =
  //           DateFormat('MMMM-yyyy')
  //               .format(selectedDate!);
  //     });
  //
  //     await Year_Chart();
  //     return;
  //   }
  //
  //   if (Reports == 'Multi-Year') {
  //     setState(() {
  //       toYear =
  //           (toYear ?? _today.year) - 1;
  //
  //       Upto = toYear.toString();
  //
  //       yearPickerLabel =
  //           toYear.toString();
  //     });
  //
  //     await MultiYear_Chart();
  //   }
  // }
  //
  // Future<void> _goToNextPeriod() async {
  //   if (_isDisposed ||
  //       !mounted ||
  //       isLoading) {
  //     return;
  //   }
  //
  //   if (_isAtCurrentPeriod) {
  //     return;
  //   }
  //
  //   if (Reports == 'Day') {
  //     final current =
  //         selectedDate ?? _today;
  //
  //     DateTime nextDate =
  //     current.add(
  //       const Duration(days: 1),
  //     );
  //
  //     if (nextDate.isAfter(_today)) {
  //       nextDate = _today;
  //     }
  //
  //     setState(() {
  //       selectedDate = nextDate;
  //
  //       mainDate =
  //           DateFormat('MMMM dd, yyyy')
  //               .format(selectedDate!);
  //     });
  //
  //     await Day_Chart();
  //     return;
  //   }
  //
  //   if (Reports == 'Week') {
  //     final current =
  //         selectedDate ?? _today;
  //
  //     DateTime nextDate =
  //     current.add(
  //       const Duration(days: 7),
  //     );
  //
  //     if (nextDate.isAfter(_today)) {
  //       nextDate = _today;
  //     }
  //
  //     setState(() {
  //       selectedDate = nextDate;
  //
  //       mainDate =
  //           DateFormat('MMMM dd, yyyy')
  //               .format(selectedDate!);
  //     });
  //
  //     await Week_Chart();
  //     return;
  //   }
  //
  //   if (Reports == 'Month') {
  //     final current =
  //         selectedDate ?? _today;
  //
  //     final currentMonth =
  //     DateTime(
  //       _today.year,
  //       _today.month,
  //       1,
  //     );
  //
  //     DateTime nextMonth =
  //     DateTime(
  //       current.year,
  //       current.month + 1,
  //       1,
  //     );
  //
  //     if (nextMonth.isAfter(currentMonth)) {
  //       nextMonth = currentMonth;
  //     }
  //
  //     setState(() {
  //       selectedDate = nextMonth;
  //
  //       mainDate =
  //           DateFormat('MMMM-yyyy')
  //               .format(selectedDate!);
  //     });
  //
  //     await Month_Chart();
  //     return;
  //   }
  //
  //   if (Reports == 'Year') {
  //     final current =
  //         selectedDate ?? _today;
  //
  //     int nextYear =
  //         current.year + 1;
  //
  //     if (nextYear > _today.year) {
  //       nextYear = _today.year;
  //     }
  //
  //     setState(() {
  //       selectedDate =
  //           DateTime(
  //             nextYear,
  //             1,
  //             1,
  //           );
  //
  //       mainDate =
  //           DateFormat('MMMM-yyyy')
  //               .format(selectedDate!);
  //     });
  //
  //     await Year_Chart();
  //     return;
  //   }
  //
  //   if (Reports == 'Multi-Year') {
  //     final nextYear =
  //         (toYear ?? _today.year) + 1;
  //
  //     if (nextYear <= _today.year) {
  //       setState(() {
  //         toYear = nextYear;
  //
  //         Upto =
  //             toYear.toString();
  //
  //         yearPickerLabel =
  //             toYear.toString();
  //       });
  //
  //       await MultiYear_Chart();
  //     }
  //   }
  // }
  //
  // // ============================================================
  // // DATE PICKER
  // // ============================================================
  //
  // Future<void> _openDatePicker() async {
  //   if (_isDisposed ||
  //       !mounted ||
  //       isLoading) {
  //     return;
  //   }
  //
  //   if (Reports == 'Multi-Year') {
  //     final picked =
  //     await DatePicker.showSimpleDatePicker(
  //       context,
  //       initialDate: toYear != null
  //           ? DateTime(toYear!)
  //           : _today,
  //       firstDate:
  //       DateTime(1960),
  //       lastDate: _today,
  //       dateFormat: "yyyy",
  //       locale:
  //       DateTimePickerLocale.en_us,
  //       looping: false,
  //       titleText:
  //       'Select End Year',
  //     );
  //
  //     if (picked == null) return;
  //
  //     setState(() {
  //       toYear = picked.year;
  //
  //       Upto =
  //           toYear.toString();
  //
  //       yearPickerLabel =
  //           toYear.toString();
  //     });
  //
  //     await MultiYear_Chart();
  //     return;
  //   }
  //
  //   String dateFormatString;
  //
  //   if (Reports == 'Day') {
  //     dateFormatString =
  //     'MMMM dd, yyyy';
  //   } else if (Reports == 'Week') {
  //     dateFormatString =
  //     'MMMM dd, yyyy';
  //   } else if (Reports == 'Month') {
  //     dateFormatString =
  //     'MMMM-yyyy';
  //   } else {
  //     dateFormatString =
  //     'MMMM-yyyy';
  //   }
  //
  //   final picked =
  //   await DatePicker.showSimpleDatePicker(
  //     context,
  //     initialDate:
  //     selectedDate ?? _today,
  //     firstDate:
  //     DateTime(1960),
  //     lastDate: _today,
  //     dateFormat:
  //     dateFormatString,
  //     locale:
  //     DateTimePickerLocale.en_us,
  //     looping: false,
  //   );
  //
  //   if (picked == null) return;
  //
  //   setState(() {
  //     if (Reports == 'Day') {
  //       selectedDate = picked;
  //
  //       currentTitle =
  //       'Daily Weight';
  //
  //       mainDate =
  //           DateFormat(
  //             'MMMM dd, yyyy',
  //           ).format(picked);
  //     } else if (Reports == 'Week') {
  //       selectedDate = picked;
  //
  //       currentTitle =
  //       'Weekly Weight Average';
  //
  //       mainDate =
  //           DateFormat(
  //             'MMMM dd, yyyy',
  //           ).format(picked);
  //     } else if (Reports == 'Month') {
  //       selectedDate =
  //           DateTime(
  //             picked.year,
  //             picked.month,
  //             1,
  //           );
  //
  //       currentTitle =
  //       'Monthly Weight Average';
  //
  //       mainDate =
  //           DateFormat(
  //             'MMMM-yyyy',
  //           ).format(selectedDate!);
  //     } else if (Reports == 'Year') {
  //       selectedDate =
  //           DateTime(
  //             picked.year,
  //             1,
  //             1,
  //           );
  //
  //       currentTitle =
  //       'Yearly Weight Average';
  //
  //       mainDate =
  //           DateFormat(
  //             'MMMM-yyyy',
  //           ).format(selectedDate!);
  //     }
  //   });
  //
  //   await _loadCurrentChart();
  // }

  // ============================================================
  // SELECT DATE
  // ============================================================

  Future<void> _selectDate(
      BuildContext context) async {
    if (_isDisposed || !mounted) return;

    final DateTime? picked =
    await showDatePicker(
      context: context,
      initialDate:
      DateTime.now(),
      firstDate:
      DateTime(2000),
      lastDate:
      DateTime(2101),
    );

    if (picked != null &&
        mounted &&
        !_isDisposed) {
      setState(() {
        _dateController.text =
            _dateFormat.format(picked);
      });
    }
  }

  // ============================================================
  // HEIGHT PICKER
  // ============================================================

  Future<void> showHeightPicker(
      BuildContext context) async {
    if (_isDisposed || !mounted) return;

    final int initFeet =
        heightFeet ?? 5;

    final int initInches =
        heightInches ?? 6;

    await showCupertinoModalPopup(
      context: context,
      builder:
          (BuildContext context) {
        return Container(
          height: 250,
          color: Colors.white,
          child: Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child:
                      CupertinoPicker(
                        scrollController:
                        FixedExtentScrollController(
                          initialItem:
                          initFeet,
                        ),
                        itemExtent: 32,
                        onSelectedItemChanged:
                            (index) {
                          heightFeet =
                              index;
                        },
                        children:
                        List.generate(
                          8,
                              (i) => Text(
                            "$i ft",
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child:
                      CupertinoPicker(
                        scrollController:
                        FixedExtentScrollController(
                          initialItem:
                          initInches,
                        ),
                        itemExtent: 32,
                        onSelectedItemChanged:
                            (index) {
                          heightInches =
                              index;
                        },
                        children:
                        List.generate(
                          12,
                              (i) => Text(
                            "$i in",
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding:
                const EdgeInsets.only(
                  bottom: 20,
                ),
                child: Container(
                  decoration:
                  BoxDecoration(
                    borderRadius:
                    BorderRadius.circular(
                      8,
                    ),
                    gradient:
                    AppColors.button,
                  ),
                  child:
                  CupertinoButton(
                    padding:
                    const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    borderRadius:
                    BorderRadius.circular(
                      8,
                    ),
                    child: const Text(
                      "Done",
                      style: TextStyle(
                        color:
                        Colors.white,
                      ),
                    ),
                    onPressed: () {
                      if (mounted &&
                          !_isDisposed) {
                        setState(() {
                          heightFeet ??=
                              initFeet;

                          heightInches ??=
                              initInches;

                          height.text =
                          "${heightFeet!} ft ${heightInches!} in";
                        });
                      }

                      Navigator.of(
                        context,
                      ).pop();
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ============================================================
  // ADD WEIGHT DIALOG
  // ============================================================

  Future<void> showAddWeightDialog() async {
    if (_isDisposed || !mounted) return;

    height.clear();
    weight.clear();

    heightFeet = null;
    heightInches = null;

    _dateController.text = "";

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder:
              (context, setDialogState) {
            return Dialog(
              backgroundColor:
              Colors.white,
              shape:
              RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(
                  15,
                ),
              ),
              child:
              SingleChildScrollView(
                child: Padding(
                  padding:
                  const EdgeInsets.all(
                    20,
                  ),
                  child: Column(
                    mainAxisSize:
                    MainAxisSize.min,
                    crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                    children: [
                      Center(
                        child: Text(
                          "Add Weight",
                          style:
                          Apptextstyle
                              .s18wbap,
                        ),
                      ),

                      const SizedBox(
                        height: 15,
                      ),

                      Container(
                        margin:
                        const EdgeInsets
                            .only(
                          right: 8,
                        ),
                        child:
                        GestureDetector(
                          onTap: () async {
                            await showHeightPicker(
                              context,
                            );

                            setDialogState(
                                  () {},
                            );
                          },
                          child:
                          AbsorbPointer(
                            child:
                            TextFormField(
                              controller:
                              height,
                              readOnly: true,
                              decoration:
                              InputDecoration(
                                hintText:
                                "Select Height",
                                hintStyle:
                                const TextStyle(
                                  fontSize: 11,
                                ),
                                border:
                                OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius
                                      .circular(
                                    10,
                                  ),
                                ),
                                suffixIcon:
                                const Icon(
                                  Icons.height,
                                  color:
                                  Color(
                                    0xFF365c7f,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 15,
                      ),

                      Container(
                        margin:
                        const EdgeInsets
                            .only(
                          right: 8,
                        ),
                        child:
                        TextFormField(
                          controller:
                          weight,
                          style:
                          const TextStyle(
                            fontSize: 14,
                          ),
                          keyboardType:
                          TextInputType
                              .number,
                          decoration:
                          InputDecoration(
                            hintText:
                            "Enter Weight (lbs)",
                            hintStyle:
                            const TextStyle(
                              fontSize: 11,
                            ),
                            border:
                            OutlineInputBorder(
                              borderRadius:
                              BorderRadius
                                  .circular(
                                10,
                              ),
                            ),
                            suffixIcon:
                            const Icon(
                              Icons
                                  .content_paste_rounded,
                              color:
                              Color(
                                0xFF365c7f,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 30,
                      ),

                      Center(
                        child: InkWell(
                          onTap:
                          isLoading
                              ? null
                              : () async {
                            if (height
                                .text
                                .isEmpty) {
                              showToast(
                                "Kindly Select Your height",
                              );
                              return;
                            }

                            if (weight
                                .text
                                .isEmpty) {
                              showToast(
                                "Kindly Enter Your Weight",
                              );
                              return;
                            }

                            final DateTime
                            now =
                            DateTime
                                .now();

                            _dateController
                                .text =
                                DateFormat(
                                  'MM-dd-yyyy',
                                ).format(
                                  now,
                                );

                            setDialogState(
                                  () {
                                isLoading =
                                true;
                              },
                            );

                            try {
                              final SharedPreferences
                              prefs =
                              await SharedPreferences
                                  .getInstance();

                              final userId =
                                  prefs.getString(
                                    'user_id',
                                  ) ??
                                      "";

                              await addweightcontroller
                                  .addData(
                                dateController:
                                _dateController,
                                weightController:
                                weight,
                                dateFormat:
                                _dateFormat,
                                context:
                                context,
                                showToast:
                                showToast,
                                weightChartCallback:
                                Weight_Chart,
                                heightFeet:
                                heightFeet!,
                                heightInches:
                                heightInches!,
                              );

                              if (_isDisposed ||
                                  !mounted) {
                                return;
                              }

                              Navigator.pop(
                                dialogContext,
                              );

                              if (mounted &&
                                  !_isDisposed) {
                                await Day_Chart();
                              }
                            } catch (e) {
                              debugPrint(
                                "Error adding weight: $e",
                              );

                              if (mounted &&
                                  !_isDisposed) {
                                setDialogState(
                                      () {
                                    isLoading =
                                    false;
                                  },
                                );
                              }
                            }
                          },
                          child: Container(
                            decoration:
                            const BoxDecoration(
                              borderRadius:
                              BorderRadius.all(
                                Radius.circular(
                                  8,
                                ),
                              ),
                              gradient:
                              LinearGradient(
                                colors: [
                                  Color(
                                    0xFF35B8EF,
                                  ),
                                  Color(
                                    0xFF29E7CD,
                                  ),
                                ],
                                begin:
                                Alignment
                                    .centerLeft,
                                end:
                                Alignment
                                    .centerRight,
                              ),
                            ),
                            child:
                            Padding(
                              padding:
                              const EdgeInsets
                                  .fromLTRB(
                                30,
                                10,
                                30,
                                10,
                              ),
                              child: isLoading
                                  ? const SizedBox(
                                height:
                                22,
                                width:
                                22,
                                child:
                                CircularProgressIndicator(
                                  color:
                                  Colors.white,
                                  strokeWidth:
                                  2,
                                ),
                              )
                                  : Text(
                                AppText
                                    .add,
                                style:
                                Apptextstyle
                                    .s20wbcW,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    _isDialogShown = false;
  }

  // ============================================================
  // CHART BUILDING METHOD
  // ============================================================

  Widget _buildChart({
    // ==========================================================
    // FIX:
    // tooltipBehavior is OPTIONAL.
    // ==========================================================
    TooltipBehavior? tooltipBehavior,

    required String title,
    required bool ismonth,
    required bool isDay,
    required String seriesName,
    required String xaxistitle,
    required String yaxistitle,
    required List<WeightChartData> dataSource,
    required dynamic Function(
        WeightChartData,
        int,
        ) xMapper,
    required double? Function(
        WeightChartData,
        int,
        ) yMapper,
    required Color color,
    required int targetweight,
    required int targetBmi,
    double? maxY,
    double? minY,
    double? interval,
  }) {
    final screenSize =
        MediaQuery.of(context).size;

    final isLandscape =
        MediaQuery.of(context).orientation ==
            Orientation.landscape;

    final portraitHeight =
    screenSize.height >
        screenSize.width
        ? screenSize.height
        : screenSize.width;

    final chartHeight =
        portraitHeight * 0.35;

    final List<double> yValues =
    dataSource
        .map(
          (e) => yMapper(e, 0),
    )
        .whereType<double>()
        .toList();

    double computedMin =
    yValues.isNotEmpty
        ? yValues.reduce(
          (a, b) =>
      a < b ? a : b,
    )
        : 0;

    double computedMax =
    yValues.isNotEmpty
        ? yValues.reduce(
          (a, b) =>
      a > b ? a : b,
    )
        : 0;

    computedMin =
        computedMin.floorToDouble();

    computedMax =
        computedMax.ceilToDouble();

    double buffer =
    ((computedMax -
        computedMin) *
        0.1)
        .ceilToDouble();

    if (buffer == 0) {
      buffer = 5;
    }

    computedMin =
        (computedMin - buffer)
            .clamp(
          0,
          double.infinity,
        );

    computedMax =
        computedMax + buffer;

    final double computedInterval =
        interval ?? 1;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
      ),
      height: chartHeight,
      child: SfCartesianChart(

        // ======================================================
        // FIX:
        // Use the tooltip behavior supplied by the caller.
        // If caller doesn't supply one, create a default one.
        // ======================================================

        tooltipBehavior:
        tooltipBehavior ??
            TooltipBehavior(
              enable: true,
              textStyle:
              const TextStyle(
                color:
                Colors.white,
                fontWeight:
                FontWeight.bold,
              ),
            ),

        annotations:
        hasdata == "false"
            ? <CartesianChartAnnotation>[
          CartesianChartAnnotation(
            widget: SizedBox(
              width: 210,
              child:
              Center(
                child: Text(
                  nodatamessage ??
                      '',
                  //textAlign:
                  // TextAlign
                  //     .center,
                  style:
                  TextStyle(
                    fontSize:
                    12,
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

        title:
        ChartTitle(
          text: title,
        ),

        plotAreaBorderWidth:
        0.0,

        plotAreaBorderColor:
        Colors.grey.shade100,

        backgroundColor:
        Colors.white,

        primaryXAxis: isDay
            ? NumericAxis(
          minimum: 0,
          maximum: 24,
          interval: 2,
          title: AxisTitle(
            text:
            xaxistitle,
          ),
          labelStyle:
          const TextStyle(
            fontSize: 9,
            fontWeight:
            FontWeight.bold,
            color:
            Colors.black,
          ),
          majorTickLines:
          const MajorTickLines(
            width: 0,
          ),
          majorGridLines:
          const MajorGridLines(
            width: 0,
          ),
          axisLabelFormatter:
              (
              AxisLabelRenderDetails
              details,
              ) {
            final num value =
                details.value;

            final int hour =
            value.toInt();

            return ChartAxisLabel(
              hour.toString(),
              const TextStyle(
                fontSize: 9,
                fontWeight:
                FontWeight
                    .bold,
                color:
                Colors.black,
              ),
            );
          },
          edgeLabelPlacement: EdgeLabelPlacement.shift,
        )
            : ismonth
            ? CategoryAxis(
          majorTickLines:
          const MajorTickLines(
            width: 0,
          ),
          majorGridLines:
          const MajorGridLines(
            width: 0,
          ),
          title: AxisTitle(
            text:
            xaxistitle,
          ),
          labelStyle:
          const TextStyle(
            fontSize: 9,
            fontWeight:
            FontWeight.bold,
            color:
            Colors.black,
          ),
          labelIntersectAction:
          AxisLabelIntersectAction
              .none,
          maximumLabels:
          12,
          interval: 1,
          labelPlacement:
          LabelPlacement
              .onTicks,
        )
            : CategoryAxis(
          majorTickLines:
          const MajorTickLines(
            width: 0,
          ),
          majorGridLines:
          const MajorGridLines(
            width: 0,
          ),
          title: AxisTitle(
            text:
            xaxistitle,
          ),
          labelStyle:
          const TextStyle(
            fontSize: 9,
            fontWeight:
            FontWeight.bold,
            color:
            Colors.black,
          ),
          labelPlacement:
          LabelPlacement
              .onTicks,
          edgeLabelPlacement:
          EdgeLabelPlacement
              .shift,
        ),

        primaryYAxis:
        NumericAxis(
          maximum:
          maxY != null
              ? (computedMax > maxY ? computedMax : maxY)
              : computedMax,
          minimum:
          minY ?? computedMin,
          interval:
          computedInterval,
          title: AxisTitle(
            text: yaxistitle,
          ),
          labelStyle:
          const TextStyle(
            fontSize: 9,
            fontWeight:
            FontWeight.bold,
            color:
            Colors.black,
          ),
          numberFormat:
          NumberFormat(
            '##0',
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

          // ====================================================
          // TARGET LINES
          // ====================================================

          plotBands: [
            if (targetweight > 0)
              PlotBand(
                isVisible: true,
                start:
                targetweight
                    .toDouble(),
                end:
                targetweight
                    .toDouble(),
                borderColor:
                AppColors
                    .target_color,
                borderWidth: 2,
              ),

            if (targetBmi > 0)
              PlotBand(
                isVisible: true,
                start:
                targetBmi
                    .toDouble(),
                end:
                targetBmi
                    .toDouble(),
                borderColor:
                AppColors
                    .target_color,
                borderWidth: 2,
              ),
          ],
        ),

        series: <CartesianSeries>[
          SplineSeries<
              WeightChartData,
              dynamic>(
            splineType:
            SplineType.monotonic,
            name: seriesName,
            dataSource:
            dataSource,
            xValueMapper:
            xMapper,
            yValueMapper:
            yMapper,
            color: color,
            width: 2,
            markerSettings:
            const MarkerSettings(
              isVisible:
              true,
              height: 12,
              width: 12,
            ),
            // emptyPointSettings:
            // const EmptyPointSettings(
            //   mode:
            //   EmptyPointMode
            //       .drop,
            // ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CURRENT TOOLTIP
  // ============================================================

  void _showCurrentChartTooltip() {
    if (_isDisposed || !mounted) {
      return;
    }

    _cancelTooltipTimers();

    WidgetsBinding.instance
        .addPostFrameCallback((_) {
      if (_isDisposed || !mounted) {
        return;
      }

      Future.delayed(
        const Duration(
          milliseconds: 500,
        ),
            () {
          if (_isDisposed ||
              !mounted) {
            return;
          }

          if (chartData.isEmpty) {
            return;
          }

          final int weightIndex =
          chartData.indexWhere(
                (data) =>
            data.weightrate > 0,
          );

          final int bmiIndex =
          chartData.indexWhere(
                (data) =>
            data.bmidata > 0,
          );

          if (weightIndex != -1) {
            try {
              _weightTooltipBehavior
                  .showByIndex(
                0,
                weightIndex,
              );

              _weightTooltipTimer =
                  Timer(
                    const Duration(
                      seconds: 3,
                    ),
                        () {
                      if (!mounted ||
                          _isDisposed) {
                        return;
                      }

                      _weightTooltipBehavior
                          .hide();
                    },
                  );
            } catch (e) {
              debugPrint(
                'Weight tooltip error: $e',
              );
            }
          }

          if (bmiIndex != -1) {
            try {
              _bmiTooltipBehavior
                  .showByIndex(
                0,
                bmiIndex,
              );

              _bmiTooltipTimer =
                  Timer(
                    const Duration(
                      seconds: 5,
                    ),
                        () {
                      if (!mounted ||
                          _isDisposed) {
                        return;
                      }

                      _bmiTooltipBehavior
                          .hide();
                    },
                  );
            } catch (e) {
              debugPrint(
                'BMI tooltip error: $e',
              );
            }
          }
        },
      );
    });
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(
      BuildContext context) {

    if (_isDisposed) {
      return const SizedBox.shrink();
    }

    var tableData =
    chartData
        .where(
          (data) =>
      data.weightrate >
          0 ||
          data.bmidata > 0,
    )
        .toList();

    if (Reports == 'Week') {
      tableData =
          tableData.reversed.toList();
    }

    WidgetsBinding.instance
        .addPostFrameCallback((_) {
      if (_advancedDrawerController
          .value.visible) {
        _advancedDrawerController
            .hideDrawer();
      }
    });

    final Size size =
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
              physics:
              const ScrollPhysics(),
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment
                    .center,
                children: [

                  Text(
                    AppText
                        .weight_heading,
                    textAlign:
                    TextAlign.center,
                    style: Apptextstyle.s18wbap.copyWith(color: AppColors.White),
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  Padding(
                    padding:
                    const EdgeInsets
                        .symmetric(
                      horizontal: 10,
                    ),
                    child: SizedBox(
                      width:
                      double.infinity,
                      child: Stack(
                        alignment:
                        Alignment
                            .center,
                        children: [

                          SizedBox(
                            width:
                            double.infinity,
                            child:
                            Column(
                              children: [
                                Align(
                                  alignment:
                                  Alignment
                                      .center,
                                  child:
                                  Column(
                                    mainAxisSize:
                                    MainAxisSize
                                        .min,
                                    children: [

                                      Row(
                                        mainAxisSize:
                                        MainAxisSize
                                            .min,
                                        children: [

                                          GestureDetector(
                                            child:
                                            Text(
                                              'Day',
                                              style: Reports ==
                                                  'Day'
                                                  ? Apptextstyle
                                                  .s16wncR
                                                  : Apptextstyle
                                                  .s16wncG,
                                            ),
                                            onTap:
                                                () {
                                              if (_isDisposed ||
                                                  !mounted) {
                                                return;
                                              }

                                              setState(
                                                    () {
                                                  currentTitle =
                                                  'Daily Weight';

                                                  Reports =
                                                  'Day';
                                                },
                                              );

                                              // simulateLoading(
                                              //   Day_Chart,
                                              // );
                                                  Day_Chart();
                                            },
                                          ),

                                          const SizedBox(
                                            width:
                                            20,
                                          ),

                                          GestureDetector(
                                            child:
                                            Text(
                                              AppText
                                                  .week,
                                              style: Reports ==
                                                  'Week'
                                                  ? Apptextstyle
                                                  .s16wncR
                                                  : Apptextstyle
                                                  .s16wncG,
                                            ),
                                            onTap:
                                                () {
                                              if (_isDisposed ||
                                                  !mounted) {
                                                return;
                                              }

                                              setState(
                                                    () {
                                                  currentTitle =
                                                  'Weekly Weight Average';

                                                  Reports =
                                                  'Week';
                                                },
                                              );

                                              // simulateLoading(
                                              //   Week_Chart,
                                              // );
                                                  Week_Chart();
                                            },
                                          ),

                                          const SizedBox(
                                            width:
                                            20,
                                          ),

                                          GestureDetector(
                                            child:
                                            Text(
                                              AppText
                                                  .month,
                                              style: Reports ==
                                                  'Month'
                                                  ? Apptextstyle
                                                  .s16wncR
                                                  : Apptextstyle
                                                  .s16wncG,
                                            ),
                                            onTap:
                                                () {
                                              if (_isDisposed ||
                                                  !mounted) {
                                                return;
                                              }

                                              setState(
                                                    () {
                                                  currentTitle =
                                                  'Monthly Weight Average';

                                                  Reports =
                                                  'Month';
                                                },
                                              );

                                              // simulateLoading(
                                              //   Month_Chart,
                                              // );
                                                  Month_Chart();
                                            },
                                          ),

                                          const SizedBox(
                                            width:
                                            20,
                                          ),

                                          GestureDetector(
                                            child:
                                            Text(
                                              AppText
                                                  .year,
                                              style: Reports ==
                                                  'Year'
                                                  ? Apptextstyle
                                                  .s16wncR
                                                  : Apptextstyle
                                                  .s16wncG,
                                            ),
                                            onTap:
                                                () {
                                              if (_isDisposed ||
                                                  !mounted) {
                                                return;
                                              }

                                              setState(
                                                    () {
                                                  currentTitle =
                                                  'Yearly Weight Average';

                                                  Reports =
                                                  'Year';
                                                },
                                              );

                                              // simulateLoading(
                                              //   Year_Chart,
                                              // );
                                                  Year_Chart();
                                            },
                                          ),

                                          const SizedBox(
                                            width:
                                            20,
                                          ),

                                          GestureDetector(
                                            child:
                                            Text(
                                              AppText
                                                  .multiyear,
                                              style: Reports ==
                                                  'Multi-Year'
                                                  ? Apptextstyle
                                                  .s16wncR
                                                  : Apptextstyle
                                                  .s16wncG,
                                            ),
                                            onTap:
                                                () {
                                              if (_isDisposed ||
                                                  !mounted) {
                                                return;
                                              }

                                              setState(
                                                    () {
                                                  currentTitle =
                                                  'Multi-Year Weight Average';

                                                  Reports =
                                                  'Multi-Year';

                                                  final now =
                                                  DateTime.now();

                                                  toYear =
                                                      now.year;

                                                  yearPickerLabel =
                                                      DateFormat(
                                                        'yyyy',
                                                      ).format(
                                                        DateTime(
                                                          toYear!,
                                                        ),
                                                      );
                                                },
                                              );

                                              // simulateLoading(
                                              //   MultiYear_Chart,
                                              // );
                                                  MultiYear_Chart();
                                            },
                                          ),
                                        ],
                                      ),

                                      const SizedBox(
                                        height:
                                        10,
                                      ),

                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment
                                            .center,
                                        crossAxisAlignment:
                                        CrossAxisAlignment
                                            .center,
                                        children: [

                                          GestureDetector(
                                            onTap:
                                            isLoading
                                                ? null
                                                : _goToPreviousPeriod,
                                            child:
                                            const Icon(
                                              Icons
                                                  .chevron_left,
                                              size:
                                              34,
                                              color:
                                              Colors.black,
                                            ),
                                          ),

                                          const SizedBox(
                                            width:
                                            15,
                                          ),

                                          GestureDetector(
                                            onTap:
                                            isLoading
                                                ? null
                                                : _openDatePicker,
                                            child:
                                            Container(
                                              decoration:
                                              BoxDecoration(
                                                color:
                                                AppColors.othersT,
                                                borderRadius:
                                                BorderRadius.circular(
                                                  8,
                                                ),
                                              ),
                                              padding:
                                              const EdgeInsets.symmetric(
                                                horizontal:
                                                14,
                                                vertical:
                                                9,
                                              ),
                                              child:
                                              Row(
                                                mainAxisSize:
                                                MainAxisSize.min,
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
                                                          _today,
                                                    )
                                                        : Reports ==
                                                        'Week'
                                                        ? DateFormat(
                                                      'MMMM dd, yyyy',
                                                    ).format(
                                                      selectedDate ??
                                                          _today,
                                                    )
                                                        : Reports ==
                                                        'Month'
                                                        ? DateFormat(
                                                      'MMMM-yyyy',
                                                    ).format(
                                                      selectedDate ??
                                                          _today,
                                                    )
                                                        : DateFormat(
                                                      'MMMM-yyyy',
                                                    ).format(
                                                      selectedDate ??
                                                          _today,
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
                                                    width:
                                                    4,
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
                                            width:
                                            15,
                                          ),

                                          GestureDetector(
                                            onTap:
                                            (!_isAtCurrentPeriod &&
                                                !isLoading)
                                                ? _goToNextPeriod
                                                : null,
                                            child:
                                            Icon(
                                              Icons
                                                  .chevron_right,
                                              size:
                                              34,
                                              color:
                                              _isAtCurrentPeriod
                                                  ? Colors.grey
                                                  : Colors.black,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Positioned(
                          //   right:
                          //   0,
                          //   top:
                          //   30,
                          //   child:
                          //   Padding(
                          //     padding:
                          //     const EdgeInsets.only(
                          //       right:
                          //       10,
                          //     ),
                          //     child:
                          //     GestureDetector(
                          //       onTap:
                          //           () {
                          //         Get.to(
                          //               () =>
                          //               AddWeight(),
                          //         );
                          //       },
                          //       child:
                          //       Container(
                          //         decoration:
                          //         BoxDecoration(
                          //           color:
                          //           AppColors.othersT,
                          //           borderRadius:
                          //           const BorderRadius.all(
                          //             Radius.circular(
                          //               8,
                          //             ),
                          //           ),
                          //         ),
                          //         padding:
                          //         const EdgeInsets.all(
                          //           8,
                          //         ),
                          //         child:
                          //         const Icon(
                          //           Icons.add,
                          //           color:
                          //           Colors.white,
                          //         ),
                          //       ),
                          //     ),
                          //   ),
                          // ),

                        ],
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 25,
                  ),

                  // if (isLoading)
                  //   Shimmer.fromColors(
                  //     baseColor:
                  //     Colors.grey[300]!,
                  //     highlightColor:
                  //     Colors.grey[100]!,
                  //     child:
                  //     Container(
                  //       width:
                  //       double.infinity,
                  //       height:
                  //       400,
                  //       color:
                  //       Colors.white,
                  //     ),
                  //   )
                  // else if (Reports ==
                  //     "Day")
                  //   Column(
                  //     children: [
                  //
                  //       // =================================================
                  //       // DAILY WEIGHT
                  //       // =================================================
                  //
                  //       _buildChart(
                  //         title:
                  //         'Daily Weight',
                  //
                  //         seriesName:
                  //         'Weight(lbs)',
                  //
                  //         dataSource:
                  //         chartData,
                  //
                  //         ismonth:
                  //         false,
                  //
                  //         isDay:
                  //         true,
                  //
                  //         // FIXED
                  //         xMapper:
                  //             (data, _) {
                  //           return data.date
                  //               .hour +
                  //               (data.date
                  //                   .minute /
                  //                   60.0);
                  //         },
                  //
                  //         yMapper:
                  //             (data, _) {
                  //           return data
                  //               .weightrate ==
                  //               0
                  //               ? null
                  //               : data
                  //               .weightrate
                  //               .toDouble();
                  //         },
                  //
                  //         color:
                  //         AppColors
                  //             .weight,
                  //
                  //         maxY:
                  //         240,
                  //
                  //         minY:
                  //         30,
                  //
                  //         interval:
                  //         10,
                  //
                  //         xaxistitle:
                  //         'Time',
                  //
                  //         yaxistitle:
                  //         AppText
                  //             .weight_lbs,
                  //
                  //         targetweight:
                  //         target_weight ??
                  //             215,
                  //
                  //         targetBmi:
                  //         0,
                  //
                  //         // FIXED
                  //         tooltipBehavior:
                  //         _weightTooltipBehavior,
                  //       ),
                  //
                  //       // =================================================
                  //       // DAILY BMI
                  //       // =================================================
                  //
                  //       _buildChart(
                  //         title:
                  //         'Daily BMI',
                  //
                  //         seriesName:
                  //         'BMI',
                  //
                  //         dataSource:
                  //         chartData,
                  //
                  //         ismonth:
                  //         false,
                  //
                  //         isDay:
                  //         true,
                  //
                  //         xMapper:
                  //             (data, _) {
                  //           return data.date
                  //               .hour +
                  //               (data.date
                  //                   .minute /
                  //                   60.0);
                  //         },
                  //
                  //         yMapper:
                  //             (data, _) {
                  //           return data
                  //               .bmidata ==
                  //               0
                  //               ? null
                  //               : data
                  //               .bmidata
                  //               .toDouble();
                  //         },
                  //
                  //         color:
                  //         AppColors
                  //             .bmi,
                  //
                  //         maxY:
                  //         70,
                  //
                  //         minY:
                  //         10,
                  //
                  //         interval:
                  //         10,
                  //
                  //         xaxistitle:
                  //         'Time',
                  //
                  //         yaxistitle:
                  //         AppText.bmiu,
                  //
                  //         targetweight:
                  //         0,
                  //
                  //         targetBmi:
                  //         target_bmi ??
                  //             30,
                  //
                  //         // FIXED
                  //         tooltipBehavior:
                  //         _bmiTooltipBehavior,
                  //       ),
                  //     ],
                  //   )
                  //
                  // // =======================================================
                  // // WEEK
                  // // =======================================================
                  //
                  // else if (Reports ==
                  //       "Week")
                  //     Column(
                  //       children: [
                  //
                  //         _buildChart(
                  //           title:
                  //           'Avg Daily Weight',
                  //
                  //           seriesName:
                  //           "Weight(lbs)",
                  //
                  //           dataSource:
                  //           chartData,
                  //
                  //           xMapper:
                  //               (data, _) =>
                  //           data.day,
                  //
                  //           yMapper:
                  //               (data, _) {
                  //             return data
                  //                 .weightrate ==
                  //                 0
                  //                 ? null
                  //                 : data
                  //                 .weightrate
                  //                 .toDouble();
                  //           },
                  //
                  //           color:
                  //           AppColors
                  //               .weight,
                  //
                  //           maxY:
                  //           240,
                  //
                  //           minY:
                  //           30,
                  //
                  //           interval:
                  //           10,
                  //
                  //           xaxistitle:
                  //           'Days',
                  //
                  //           yaxistitle:
                  //           AppText
                  //               .weight_lbs,
                  //
                  //           ismonth:
                  //           false,
                  //
                  //           targetweight:
                  //           target_weight ??
                  //               215,
                  //
                  //           targetBmi:
                  //           0,
                  //
                  //           isDay:
                  //           false,
                  //
                  //           tooltipBehavior:
                  //           _weightTooltipBehavior,
                  //         ),
                  //
                  //         _buildChart(
                  //           title:
                  //           'Avg Daily BMI',
                  //
                  //           seriesName:
                  //           "BMI(lbs/m²)",
                  //
                  //           dataSource:
                  //           chartData,
                  //
                  //           isDay:
                  //           false,
                  //
                  //           xMapper:
                  //               (data, _) =>
                  //           data.day,
                  //
                  //           yMapper:
                  //               (data, _) {
                  //             return data
                  //                 .bmidata ==
                  //                 0
                  //                 ? null
                  //                 : data
                  //                 .bmidata
                  //                 .toDouble();
                  //           },
                  //
                  //           color:
                  //           AppColors
                  //               .bmi,
                  //
                  //           maxY:
                  //           70,
                  //
                  //           minY:
                  //           10,
                  //
                  //           interval:
                  //           10,
                  //
                  //           xaxistitle:
                  //           'Days',
                  //
                  //           yaxistitle:
                  //           AppText.bmiu,
                  //
                  //           targetBmi:
                  //           target_bmi ??
                  //               30,
                  //
                  //           targetweight:
                  //           0,
                  //
                  //           ismonth:
                  //           false,
                  //
                  //           tooltipBehavior:
                  //           _bmiTooltipBehavior,
                  //         ),
                  //       ],
                  //     )
                  //
                  //   // =======================================================
                  //   // MONTH
                  //   // =======================================================
                  //
                  //   else if (Reports ==
                  //         "Month")
                  //       Column(
                  //         children: [
                  //
                  //           _buildChart(
                  //             ismonth:
                  //             false,
                  //
                  //             isDay:
                  //             false,
                  //
                  //             title:
                  //             'Avg Weekly Weight',
                  //
                  //             seriesName:
                  //             "Weight(lbs)",
                  //
                  //             dataSource:
                  //             chartData,
                  //
                  //             xMapper:
                  //                 (data, _) =>
                  //             data.months,
                  //
                  //             yMapper:
                  //                 (data, _) {
                  //               return data
                  //                   .weightrate ==
                  //                   0
                  //                   ? null
                  //                   : data
                  //                   .weightrate
                  //                   .toDouble();
                  //             },
                  //
                  //             maxY:
                  //             240,
                  //
                  //             minY:
                  //             30,
                  //
                  //             interval:
                  //             10,
                  //
                  //             color:
                  //             AppColors
                  //                 .weight,
                  //
                  //             xaxistitle:
                  //             'Weeks',
                  //
                  //             yaxistitle:
                  //             AppText
                  //                 .weight_lbs,
                  //
                  //             targetweight:
                  //             target_weight ??
                  //                 215,
                  //
                  //             targetBmi:
                  //             0,
                  //
                  //             tooltipBehavior:
                  //             _weightTooltipBehavior,
                  //           ),
                  //
                  //           _buildChart(
                  //             ismonth:
                  //             false,
                  //
                  //             isDay:
                  //             false,
                  //
                  //             title:
                  //             'Avg Weekly BMI',
                  //
                  //             seriesName:
                  //             "BMI(lbs/m²)",
                  //
                  //             dataSource:
                  //             chartData,
                  //
                  //             xMapper:
                  //                 (data, _) =>
                  //             data.months,
                  //
                  //             yMapper:
                  //                 (data, _) {
                  //               return data
                  //                   .bmidata ==
                  //                   0
                  //                   ? null
                  //                   : data
                  //                   .bmidata
                  //                   .toDouble();
                  //             },
                  //
                  //             color:
                  //             AppColors
                  //                 .bmi,
                  //
                  //             maxY:
                  //             70,
                  //
                  //             minY:
                  //             10,
                  //
                  //             interval:
                  //             10,
                  //
                  //             xaxistitle:
                  //             'Weeks',
                  //
                  //             yaxistitle:
                  //             AppText.bmiu,
                  //
                  //             targetBmi:
                  //             target_bmi ??
                  //                 30,
                  //
                  //             targetweight:
                  //             0,
                  //
                  //             tooltipBehavior:
                  //             _bmiTooltipBehavior,
                  //           ),
                  //         ],
                  //       )
                  //
                  //     // =======================================================
                  //     // YEAR
                  //     // =======================================================
                  //
                  //     else if (Reports ==
                  //           "Year")
                  //         Column(
                  //           children: [
                  //
                  //             _buildChart(
                  //               ismonth:
                  //               true,
                  //
                  //               isDay:
                  //               false,
                  //
                  //               title:
                  //               'Avg Monthly Weight',
                  //
                  //               seriesName:
                  //               "Weight(lbs)",
                  //
                  //               dataSource:
                  //               chartData,
                  //
                  //               xMapper:
                  //                   (data, _) =>
                  //               data.months,
                  //
                  //               yMapper:
                  //                   (data, _) {
                  //                 return data
                  //                     .weightrate ==
                  //                     0
                  //                     ? null
                  //                     : data
                  //                     .weightrate
                  //                     .toDouble();
                  //               },
                  //
                  //               color:
                  //               AppColors
                  //                   .weight,
                  //
                  //               maxY:
                  //               240,
                  //
                  //               minY:
                  //               30,
                  //
                  //               interval:
                  //               10,
                  //
                  //               xaxistitle:
                  //               'Months',
                  //
                  //               yaxistitle:
                  //               AppText
                  //                   .weight_lbs,
                  //
                  //               targetweight:
                  //               target_weight ??
                  //                   215,
                  //
                  //               targetBmi:
                  //               0,
                  //
                  //               tooltipBehavior:
                  //               _weightTooltipBehavior,
                  //             ),
                  //
                  //             _buildChart(
                  //               ismonth:
                  //               true,
                  //
                  //               isDay:
                  //               false,
                  //
                  //               title:
                  //               'Avg Monthly BMI',
                  //
                  //               seriesName:
                  //               "BMI(lbs/m²)",
                  //
                  //               dataSource:
                  //               chartData,
                  //
                  //               xMapper:
                  //                   (data, _) =>
                  //               data.months,
                  //
                  //               yMapper:
                  //                   (data, _) {
                  //                 return data
                  //                     .bmidata ==
                  //                     0
                  //                     ? null
                  //                     : data
                  //                     .bmidata
                  //                     .toDouble();
                  //               },
                  //
                  //               color:
                  //               AppColors
                  //                   .bmi,
                  //
                  //               maxY:
                  //               70,
                  //
                  //               minY:
                  //               10,
                  //
                  //               interval:
                  //               10,
                  //
                  //               xaxistitle:
                  //               'Months',
                  //
                  //               yaxistitle:
                  //               AppText.bmiu,
                  //
                  //               targetBmi:
                  //               target_bmi ??
                  //                   30,
                  //
                  //               targetweight:
                  //               0,
                  //
                  //               tooltipBehavior:
                  //               _bmiTooltipBehavior,
                  //             ),
                  //           ],
                  //         )
                  //
                  //       // =======================================================
                  //       // MULTI YEAR
                  //       // =======================================================
                  //
                  //       else if (Reports ==
                  //             "Multi-Year")
                  //           Column(
                  //             children: [
                  //
                  //               _buildChart(
                  //                 ismonth:
                  //                 false,
                  //
                  //                 isDay:
                  //                 false,
                  //
                  //                 title:
                  //                 'Avg Yearly Weight',
                  //
                  //                 seriesName:
                  //                 "Weight(lbs)",
                  //
                  //                 dataSource:
                  //                 chartData,
                  //
                  //                 xMapper:
                  //                     (data, _) =>
                  //                 data.Years,
                  //
                  //                 yMapper:
                  //                     (data, _) {
                  //                   return data
                  //                       .weightrate ==
                  //                       0
                  //                       ? null
                  //                       : data
                  //                       .weightrate
                  //                       .toDouble();
                  //                 },
                  //
                  //                 color:
                  //                 AppColors
                  //                     .weight,
                  //
                  //                 maxY:
                  //                 250,
                  //
                  //                 minY:
                  //                 30,
                  //
                  //                 interval:
                  //                 20,
                  //
                  //                 xaxistitle:
                  //                 'Years',
                  //
                  //                 yaxistitle:
                  //                 AppText
                  //                     .weight_lbs,
                  //
                  //                 targetweight:
                  //                 target_weight ??
                  //                     215,
                  //
                  //                 targetBmi:
                  //                 0,
                  //
                  //                 tooltipBehavior:
                  //                 _weightTooltipBehavior,
                  //               ),
                  //
                  //               _buildChart(
                  //                 ismonth:
                  //                 false,
                  //
                  //                 isDay:
                  //                 false,
                  //
                  //                 title:
                  //                 'Avg Yearly BMI',
                  //
                  //                 seriesName:
                  //                 "BMI(lbs/m²)",
                  //
                  //                 dataSource:
                  //                 chartData,
                  //
                  //                 xMapper:
                  //                     (data, _) =>
                  //                 data.Years,
                  //
                  //                 yMapper:
                  //                     (data, _) {
                  //                   return data
                  //                       .bmidata ==
                  //                       0
                  //                       ? null
                  //                       : data
                  //                       .bmidata
                  //                       .toDouble();
                  //                 },
                  //
                  //                 color:
                  //                 AppColors
                  //                     .bmi,
                  //
                  //                 maxY:
                  //                 70,
                  //
                  //                 minY:
                  //                 10,
                  //
                  //                 interval:
                  //                 10,
                  //
                  //                 xaxistitle:
                  //                 'Years',
                  //
                  //                 yaxistitle:
                  //                 AppText.bmiu,
                  //
                  //                 targetBmi:
                  //                 target_bmi ??
                  //                     30,
                  //
                  //                 targetweight:
                  //                 0,
                  //
                  //                 tooltipBehavior:
                  //                 _bmiTooltipBehavior,
                  //               ),
                  //             ],
                  //           ),
                  Stack(
                    children: [
                      // if (isLoading)
                      //   Shimmer.fromColors(
                      //     baseColor:
                      //     Colors.grey[300]!,
                      //     highlightColor:
                      //     Colors.grey[100]!,
                      //     child:
                      //     Container(
                      //       width:
                      //       double.infinity,
                      //       height:
                      //       400,
                      //       color:
                      //       Colors.white,
                      //     ),
                      //   )
                       if (Reports ==
                          "Day")
                        Column(
                          children: [

                            // =================================================
                            // DAILY WEIGHT
                            // =================================================

                            _buildChart(
                              title:
                              'Daily Weight',

                              seriesName:
                              'Weight(lbs)',

                              dataSource:
                              chartData,

                              ismonth:
                              false,

                              isDay:
                              true,

                              // FIXED
                              xMapper:
                                  (data, _) {
                                return data.date
                                    .hour +
                                    (data.date
                                        .minute /
                                        60.0);
                              },

                              yMapper:
                                  (data, _) {
                                return data
                                    .weightrate ==
                                    0
                                    ? null
                                    : data
                                    .weightrate
                                    .toDouble();
                              },

                              color:
                              AppColors
                                  .weight,

                              maxY:
                              240,

                              minY:
                              30,

                              interval:
                              10,

                              xaxistitle:
                              'Time',

                              yaxistitle:
                              AppText
                                  .weight_lbs,

                              targetweight:
                              target_weight ??
                                  215,

                              targetBmi:
                              0,

                              // FIXED
                              tooltipBehavior:
                              _weightTooltipBehavior,
                            ),

                            // =================================================
                            // DAILY BMI
                            // =================================================

                            _buildChart(
                              title:
                              'Daily BMI',

                              seriesName:
                              'BMI',

                              dataSource:
                              chartData,

                              ismonth:
                              false,

                              isDay:
                              true,

                              xMapper:
                                  (data, _) {
                                return data.date
                                    .hour +
                                    (data.date
                                        .minute /
                                        60.0);
                              },

                              yMapper:
                                  (data, _) {
                                return data
                                    .bmidata ==
                                    0
                                    ? null
                                    : data
                                    .bmidata
                                    .toDouble();
                              },

                              color:
                              AppColors
                                  .bmi,

                              maxY:
                              70,

                              minY:
                              10,

                              interval:
                              10,

                              xaxistitle:
                              'Time',

                              yaxistitle:
                              AppText.bmiu,

                              targetweight:
                              0,

                              targetBmi:
                              target_bmi ??
                                  30,

                              // FIXED
                              tooltipBehavior:
                              _bmiTooltipBehavior,
                            ),
                          ],
                        )

                      // =======================================================
                      // WEEK
                      // =======================================================

                      else if (Reports ==
                            "Week")
                          Column(
                            children: [

                              _buildChart(
                                title:
                                'Avg Daily Weight',

                                seriesName:
                                "Weight(lbs)",

                                dataSource:
                                chartData,

                                xMapper:
                                    (data, _) =>
                                data.day,

                                yMapper:
                                    (data, _) {
                                  return data
                                      .weightrate ==
                                      0
                                      ? null
                                      : data
                                      .weightrate
                                      .toDouble();
                                },

                                color:
                                AppColors
                                    .weight,

                                maxY:
                                240,

                                minY:
                                30,

                                interval:
                                10,

                                xaxistitle:
                                'Days',

                                yaxistitle:
                                AppText
                                    .weight_lbs,

                                ismonth:
                                false,

                                targetweight:
                                target_weight ??
                                    215,

                                targetBmi:
                                0,

                                isDay:
                                false,

                                tooltipBehavior:
                                _weightTooltipBehavior,
                              ),

                              _buildChart(
                                title:
                                'Avg Daily BMI',

                                seriesName:
                                "BMI(lbs/m²)",

                                dataSource:
                                chartData,

                                isDay:
                                false,

                                xMapper:
                                    (data, _) =>
                                data.day,

                                yMapper:
                                    (data, _) {
                                  return data
                                      .bmidata ==
                                      0
                                      ? null
                                      : data
                                      .bmidata
                                      .toDouble();
                                },

                                color:
                                AppColors
                                    .bmi,

                                maxY:
                                70,

                                minY:
                                10,

                                interval:
                                10,

                                xaxistitle:
                                'Days',

                                yaxistitle:
                                AppText.bmiu,

                                targetBmi:
                                target_bmi ??
                                    30,

                                targetweight:
                                0,

                                ismonth:
                                false,

                                tooltipBehavior:
                                _bmiTooltipBehavior,
                              ),
                            ],
                          )

                        // =======================================================
                        // MONTH
                        // =======================================================

                        else if (Reports ==
                              "Month")
                            Column(
                              children: [

                                _buildChart(
                                  ismonth:
                                  false,

                                  isDay:
                                  false,

                                  title:
                                  'Avg Weekly Weight',

                                  seriesName:
                                  "Weight(lbs)",

                                  dataSource:
                                  chartData,

                                  xMapper:
                                      (data, _) =>
                                  data.months,

                                  yMapper:
                                      (data, _) {
                                    return data
                                        .weightrate ==
                                        0
                                        ? null
                                        : data
                                        .weightrate
                                        .toDouble();
                                  },

                                  maxY:
                                  240,

                                  minY:
                                  30,

                                  interval:
                                  10,

                                  color:
                                  AppColors
                                      .weight,

                                  xaxistitle:
                                  'Weeks',

                                  yaxistitle:
                                  AppText
                                      .weight_lbs,

                                  targetweight:
                                  target_weight ??
                                      215,

                                  targetBmi:
                                  0,

                                  tooltipBehavior:
                                  _weightTooltipBehavior,
                                ),

                                _buildChart(
                                  ismonth:
                                  false,

                                  isDay:
                                  false,

                                  title:
                                  'Avg Weekly BMI',

                                  seriesName:
                                  "BMI(lbs/m²)",

                                  dataSource:
                                  chartData,

                                  xMapper:
                                      (data, _) =>
                                  data.months,

                                  yMapper:
                                      (data, _) {
                                    return data
                                        .bmidata ==
                                        0
                                        ? null
                                        : data
                                        .bmidata
                                        .toDouble();
                                  },

                                  color:
                                  AppColors
                                      .bmi,

                                  maxY:
                                  70,

                                  minY:
                                  10,

                                  interval:
                                  10,

                                  xaxistitle:
                                  'Weeks',

                                  yaxistitle:
                                  AppText.bmiu,

                                  targetBmi:
                                  target_bmi ??
                                      30,

                                  targetweight:
                                  0,

                                  tooltipBehavior:
                                  _bmiTooltipBehavior,
                                ),
                              ],
                            )

                          // =======================================================
                          // YEAR
                          // =======================================================

                          else if (Reports ==
                                "Year")
                              Column(
                                children: [

                                  _buildChart(
                                    ismonth:
                                    true,

                                    isDay:
                                    false,

                                    title:
                                    'Avg Monthly Weight',

                                    seriesName:
                                    "Weight(lbs)",

                                    dataSource:
                                    chartData,

                                    xMapper:
                                        (data, _) =>
                                    data.months,

                                    yMapper:
                                        (data, _) {
                                      return data
                                          .weightrate ==
                                          0
                                          ? null
                                          : data
                                          .weightrate
                                          .toDouble();
                                    },

                                    color:
                                    AppColors
                                        .weight,

                                    maxY:
                                    240,

                                    minY:
                                    30,

                                    interval:
                                    10,

                                    xaxistitle:
                                    'Months',

                                    yaxistitle:
                                    AppText
                                        .weight_lbs,

                                    targetweight:
                                    target_weight ??
                                        215,

                                    targetBmi:
                                    0,

                                    tooltipBehavior:
                                    _weightTooltipBehavior,
                                  ),

                                  _buildChart(
                                    ismonth:
                                    true,

                                    isDay:
                                    false,

                                    title:
                                    'Avg Monthly BMI',

                                    seriesName:
                                    "BMI(lbs/m²)",

                                    dataSource:
                                    chartData,

                                    xMapper:
                                        (data, _) =>
                                    data.months,

                                    yMapper:
                                        (data, _) {
                                      return data
                                          .bmidata ==
                                          0
                                          ? null
                                          : data
                                          .bmidata
                                          .toDouble();
                                    },

                                    color:
                                    AppColors
                                        .bmi,

                                    maxY:
                                    70,

                                    minY:
                                    10,

                                    interval:
                                    10,

                                    xaxistitle:
                                    'Months',

                                    yaxistitle:
                                    AppText.bmiu,

                                    targetBmi:
                                    target_bmi ??
                                        30,

                                    targetweight:
                                    0,

                                    tooltipBehavior:
                                    _bmiTooltipBehavior,
                                  ),
                                ],
                              )

                            // =======================================================
                            // MULTI YEAR
                            // =======================================================

                            else if (Reports ==
                                  "Multi-Year")
                                Column(
                                  children: [

                                    _buildChart(
                                      ismonth:
                                      false,

                                      isDay:
                                      false,

                                      title:
                                      'Avg Yearly Weight',

                                      seriesName:
                                      "Weight(lbs)",

                                      dataSource:
                                      chartData,

                                      xMapper:
                                          (data, _) =>
                                      data.Years,

                                      yMapper:
                                          (data, _) {
                                        return data
                                            .weightrate ==
                                            0
                                            ? null
                                            : data
                                            .weightrate
                                            .toDouble();
                                      },

                                      color:
                                      AppColors
                                          .weight,

                                      maxY:
                                      250,

                                      minY:
                                      30,

                                      interval:
                                      20,

                                      xaxistitle:
                                      'Years',

                                      yaxistitle:
                                      AppText
                                          .weight_lbs,

                                      targetweight:
                                      target_weight ??
                                          215,

                                      targetBmi:
                                      0,

                                      tooltipBehavior:
                                      _weightTooltipBehavior,
                                    ),

                                    _buildChart(
                                      ismonth:
                                      false,

                                      isDay:
                                      false,

                                      title:
                                      'Avg Yearly BMI',

                                      seriesName:
                                      "BMI(lbs/m²)",

                                      dataSource:
                                      chartData,

                                      xMapper:
                                          (data, _) =>
                                      data.Years,

                                      yMapper:
                                          (data, _) {
                                        return data
                                            .bmidata ==
                                            0
                                            ? null
                                            : data
                                            .bmidata
                                            .toDouble();
                                      },

                                      color:
                                      AppColors
                                          .bmi,

                                      maxY:
                                      70,

                                      minY:
                                      10,

                                      interval:
                                      10,

                                      xaxistitle:
                                      'Years',

                                      yaxistitle:
                                      AppText.bmiu,

                                      targetBmi:
                                      target_bmi ??
                                          30,

                                      targetweight:
                                      0,

                                      tooltipBehavior:
                                      _bmiTooltipBehavior,
                                    ),
                                  ],
                                ),
                      // if (isLoading)
                      //   Positioned(
                      //     top: 0,
                      //     left: 0,
                      //     right: 0,
                      //     child: Shimmer.fromColors(
                      //       baseColor: Colors.grey[300]!,
                      //       highlightColor: Colors.grey[100]!,
                      //       child: Container(
                      //         width: double.infinity,
                      //        // height: size.height * 0.3,
                      //         height: 400,
                      //         color: Colors.white,
                      //       ),
                      //     ),
                      //   )
                      if (isLoading)
                        Positioned.fill(
                          child: _buildChartShimmer(),
                        ),

                    ],
                  ),

                  const SizedBox(
                    height: 30,
                  ),

                  // =======================================================
                  // LEGEND
                  // =======================================================

                  Padding(
                    padding:
                    const EdgeInsets
                        .only(
                      left: 20,
                      right: 10,
                    ),
                    child: Container(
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
                          color: Colors
                              .grey
                              .shade500,
                          width: 1.0,
                        ),
                      ),
                      child: Align(
                        alignment:
                        Alignment
                            .center,
                        child: SizedBox(
                          width:
                          size.width *
                              0.75,
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                            children: [

                              const SizedBox(
                                height: 10,
                              ),

                              Row(
                                children: [

                                  Container(
                                    width:
                                    size.width *
                                        0.1,
                                    height:
                                    10,
                                    color:
                                    AppColors
                                        .weight,
                                  ),

                                  const SizedBox(
                                    width: 5,
                                  ),

                                  Text(
                                    AppText
                                        .WEIGHT,
                                    style:
                                    Apptextstyle
                                        .s11wbcB,
                                  ),

                                  SizedBox(
                                    width:
                                    size.width *
                                        0.1,
                                  ),

                                  Container(
                                    width:
                                    size.width *
                                        0.1,
                                    height:
                                    10,
                                    color:
                                    AppColors
                                        .bmi,
                                  ),

                                  const SizedBox(
                                    width: 5,
                                  ),

                                  Text(
                                    AppText
                                        .bmi_1,
                                    style:
                                    Apptextstyle
                                        .s11wbcB,
                                  ),
                                ],
                              ),

                              const SizedBox(
                                height: 10,
                              ),

                              Row(
                                children: [

                                  Container(
                                    width:
                                    size.width *
                                        0.1,
                                    height:
                                    10,
                                    color:
                                    AppColors
                                        .target_color,
                                  ),

                                  const SizedBox(
                                    width: 5,
                                  ),

                                  Text(
                                    AppText
                                        .target,
                                    style:
                                    Apptextstyle
                                        .s11wbcB,
                                  ),
                                ],
                              ),

                              const SizedBox(
                                height: 10,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 30,
                  ),

                  // =======================================================
                  // MOST RECENT WEIGHT
                  // =======================================================

                  weightrate == null
                      ? Padding(
                    padding:
                    const EdgeInsets
                        .fromLTRB(
                      30,
                      10,
                      20,
                      10,
                    ),
                    child:
                    Shimmer.fromColors(
                      baseColor:
                      Colors.grey[
                      300]!,
                      highlightColor:
                      Colors.grey[
                      100]!,
                      child:
                      Container(
                        width:
                        double.infinity,
                        height:
                        75,
                        color:
                        Colors.white,
                      ),
                    ),
                  )
                      : Padding(
                    padding:
                    const EdgeInsets
                        .only(
                      right: 10,
                      left: 20,
                    ),
                    child: Stack(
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
                              Colors.white,
                              borderRadius:
                              BorderRadius.circular(
                                5,
                              ),
                              border:
                              Border.all(
                                color: Colors
                                    .grey
                                    .shade500,
                                width:
                                1.0,
                              ),
                            ),
                            child:
                            Column(
                              mainAxisAlignment:
                              MainAxisAlignment
                                  .end,
                              crossAxisAlignment:
                              CrossAxisAlignment
                                  .end,
                              children: [

                                const SizedBox(
                                  height:
                                  10,
                                ),

                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment
                                      .end,
                                  children: [
                                    Text(
                                      AppText
                                          .mostrecent,
                                      style:
                                      Apptextstyle
                                          .s13wbcB,
                                    ),

                                    Padding(
                                      padding:
                                      const EdgeInsets
                                          .fromLTRB(
                                        8,
                                        0,
                                        8,
                                        0,
                                      ),
                                      child:
                                      Text(
                                        mainDate1 ??
                                            ' ',
                                        style:
                                        Apptextstyle
                                            .s14wbcB,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(
                                  height:
                                  10,
                                ),

                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment
                                      .spaceBetween,
                                  crossAxisAlignment:
                                  CrossAxisAlignment
                                      .center,
                                  children: [

                                    Padding(
                                      padding:
                                      const EdgeInsets
                                          .symmetric(
                                        horizontal:
                                        8,
                                      ),
                                      child:
                                      Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment
                                            .start,
                                        children: [

                                          Text(
                                            AppText
                                                .weight_lbs,
                                            style:
                                            Apptextstyle
                                                .s12wncB,
                                          ),

                                          const SizedBox(
                                            height:
                                            10,
                                          ),

                                          Container(
                                            padding:
                                            const EdgeInsets
                                                .symmetric(
                                              horizontal:
                                              8,
                                            ),
                                            decoration:
                                            BoxDecoration(
                                              border:
                                              Border.all(
                                                color:
                                                AppColors.weight,
                                                width:
                                                1.0,
                                              ),
                                              borderRadius:
                                              BorderRadius.circular(
                                                5,
                                              ),
                                            ),
                                            child:
                                            Text(
                                              '$weightrate lbs',
                                              style:
                                              Apptextstyle.s13wbcY,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    Row(
                                      crossAxisAlignment:
                                      CrossAxisAlignment
                                          .end,
                                      children: [

                                        Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,
                                          children: [

                                            Text(
                                              AppText
                                                  .bmi_1,
                                              style:
                                              Apptextstyle.s12wncB,
                                            ),

                                            const SizedBox(
                                              height:
                                              10,
                                            ),

                                            Row(
                                              children: [

                                                Container(
                                                  padding:
                                                  const EdgeInsets
                                                      .symmetric(
                                                    horizontal:
                                                    8,
                                                  ),
                                                  decoration:
                                                  BoxDecoration(
                                                    border:
                                                    Border.all(
                                                      color:
                                                      AppColors.bmi,
                                                      width:
                                                      1.0,
                                                    ),
                                                    borderRadius:
                                                    BorderRadius.circular(
                                                      5,
                                                    ),
                                                  ),
                                                  child:
                                                  Text(
                                                    bmi1 != null
                                                        ? '$bmi1 lbs/in²'
                                                        : ' ',
                                                    style:
                                                    Apptextstyle.s13wbcBl,
                                                  ),
                                                ),

                                                const SizedBox(
                                                  width:
                                                  4,
                                                ),

                                                Padding(
                                                  padding:
                                                  const EdgeInsets.only(
                                                    right:
                                                    10,
                                                  ),
                                                  child:
                                                  GestureDetector(
                                                    onTap:
                                                    _toggletextinfo,
                                                    child:
                                                    Icon(
                                                      Icons
                                                          .info_outline_rounded,
                                                      color:
                                                      is_weight
                                                          ? const Color(
                                                        0xff1AB9EA,
                                                      )
                                                          : const Color(
                                                        0xFF997f7f,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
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
                                  Curves.easeInOut,
                                  child:
                                  AnimatedOpacity(
                                    opacity:
                                    is_weight
                                        ? 1.0
                                        : 0.0,
                                    duration:
                                    const Duration(
                                      milliseconds:
                                      300,
                                    ),
                                    child:
                                    is_weight
                                        ? Padding(
                                      padding:
                                      const EdgeInsets.all(
                                        10,
                                      ),
                                      child:
                                      Text(
                                        AppText
                                            .weight_info,
                                        style:
                                        Apptextstyle.s12wncb,
                                        textAlign:
                                        TextAlign.left,
                                      ),
                                    )
                                        : const SizedBox
                                        .shrink(),
                                  ),
                                ),

                                const SizedBox(
                                  height:
                                  5,
                                ),

                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment
                                      .center,
                                  children: [

                                    Column(
                                      mainAxisAlignment:
                                      MainAxisAlignment
                                          .center,
                                      children: [

                                        Text(
                                          'Target Daily Weight is $target_weight lbs',
                                          style:
                                          Apptextstyle.s12wbcG,
                                        ),

                                        const SizedBox(
                                          height:
                                          5,
                                        ),

                                        Text(
                                          'Target Daily BMI is $target_bmi lbs/in²',
                                          style:
                                          Apptextstyle.s12wbcG,
                                        ),
                                      ],
                                    ),
                                  ],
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
                                (
                                context,
                                child,
                                ) {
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
                                      BoxDecoration(
                                        color:
                                        AppColors.weight,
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
                                              .Weight_logo,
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

                  const SizedBox(
                    height: 20,
                  ),

                  // =======================================================
                  // TABLE
                  // =======================================================

                  isLoading
                      ? Center(
                    child:
                    Image.asset(
                      Appimages
                          .applogo,
                      height:
                      size.height *
                          0.07,
                      fit:
                      BoxFit.contain,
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
                          color: Colors
                              .grey
                              .shade500,
                          width:
                          1.0,
                        ),
                      ),
                      child: Card(
                        color:
                        Colors.white,
                        elevation:
                        0,
                        shape:
                        RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                            5,
                          ),
                        ),
                        child:
                        Column(
                          mainAxisAlignment:
                          MainAxisAlignment
                              .center,
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .center,
                          children: [

                            const SizedBox(
                              height:
                              15,
                            ),

                            Text(
                              currentTitle,
                              style:
                              TextStyle(
                                color:
                                AppColors.othersT,
                                fontWeight:
                                FontWeight.bold,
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
                                mainAxisAlignment:
                                MainAxisAlignment
                                    .spaceBetween,
                                crossAxisAlignment:
                                CrossAxisAlignment
                                    .center,
                                children: [

                                  Expanded(
                                    child:
                                    Text(
                                      Reports,
                                      style:
                                      TextStyle(
                                        fontWeight:
                                        FontWeight.bold,
                                        color:
                                        AppColors.othersT,
                                      ),
                                      overflow:
                                      TextOverflow.ellipsis,
                                      textAlign:
                                      TextAlign.left,
                                    ),
                                  ),

                                  Expanded(
                                    child:
                                    Text(
                                      AppText
                                          .bmi_1,
                                      style:
                                      TextStyle(
                                        fontWeight:
                                        FontWeight.bold,
                                        color:
                                        AppColors.othersT,
                                      ),
                                      overflow:
                                      TextOverflow.ellipsis,
                                      textAlign:
                                      TextAlign.center,
                                    ),
                                  ),

                                  Expanded(
                                    child:
                                    Text(
                                      AppText
                                          .weight_lbs,
                                      style:
                                      TextStyle(
                                        fontWeight:
                                        FontWeight.bold,
                                        color:
                                        AppColors.othersT,
                                      ),
                                      overflow:
                                      TextOverflow.ellipsis,
                                      textAlign:
                                      TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(
                              height:
                              10,
                            ),

                            Container(
                              color:
                              Colors.white,
                              child:
                              ListView.builder(
                                shrinkWrap:
                                true,
                                physics:
                                const NeverScrollableScrollPhysics(),
                                itemCount:
                                chartData1.length,
                                itemBuilder:
                                    (
                                    context,
                                    index,
                                    ) {
                                  return Padding(
                                    padding:
                                    const EdgeInsets
                                        .fromLTRB(
                                      10,
                                      8,
                                      0,
                                      0,
                                    ),
                                    child:
                                    Column(
                                      children: [

                                        Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment
                                              .center,
                                          crossAxisAlignment:
                                          CrossAxisAlignment
                                              .center,
                                          children: [

                                            Expanded(
                                              child:
                                              Text(
                                                Reports ==
                                                    'Month'
                                                    ? chartData1[index]
                                                    .months
                                                    : Reports ==
                                                    'Year'
                                                    ? chartData1[index]
                                                    .months
                                                    : Reports ==
                                                    'Multi-Year'
                                                    ? chartData1[index]
                                                    .Years
                                                    : Reports == 'Week'
                                                    ? DateFormat('EEE').format(
                                                  chartData1[index].date,
                                                )
                                                    : DateFormat('MMM dd, yyyy HH:mm').format(
                                                  chartData1[index].date,
                                                ),
                                                // ).format(
                                                //   chartData1[index]
                                                //       .date,
                                                // )
                                                //     : chartData1[index]
                                                //     .day,
                                                overflow:
                                                TextOverflow.ellipsis,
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
                                                 // '${chartData1[index].bmidata}',
                                                  '${chartData1[index].bmidata.round()}',
                                                  overflow:
                                                  TextOverflow.ellipsis,
                                                  textAlign:
                                                  TextAlign.center,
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
                                                  '${chartData1[index].weightrate}',
                                                  overflow:
                                                  TextOverflow.ellipsis,
                                                  textAlign:
                                                  TextAlign.center,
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
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 70,
                  )
                ],
              ),
            ),

          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
          floatingActionButton: SizedBox(

            width: 150,
            height: 50,
            child: FloatingActionButton(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              onPressed: () {
                Get.to(
                      () =>
                      AddWeight(),
                );
              },
              backgroundColor: Color(0xff275176),
              foregroundColor: Colors.white,
              child: const Text(
                "+ Add Weight",
                style: Apptextstyle.s16wbcW,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _buildChartShimmer() {
  return Shimmer.fromColors(
    baseColor: Colors.grey[300]!,
    highlightColor: Colors.grey[100]!,
    child: Column(
      children: [
        Container(
          width: double.infinity,
          height: 400,
          color: Colors.white,
        ),

        const SizedBox(height: 20),

        Container(
          width: double.infinity,
          height: 400,
          color: Colors.white,
        ),
      ],
    ),
  );
}