

import 'dart:convert';
import 'package:azpire_new/Controller/Heartrate_controller.dart';
import 'package:azpire_new/Model/Heartrate_model.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:http/http.dart' as http;

import '../../root/root.dart';

class HeartRateChartPage extends StatefulWidget {
  const HeartRateChartPage({super.key});

  @override
  State<HeartRateChartPage> createState() => HeartRateChartPageState();
}

class HeartRateChartPageState extends State<HeartRateChartPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<HeartRateData> chartData = [];
  final List<String> daysOfWeek = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];
  bool _isLoading = false;
  DateTime? selectedDate;
  int? target_HR;
  double? sd_low;
  double? sd_high;
  double? heartrate_sd_high;
  double? heartrate_sd_low;
  String? mainDate;
  int? hearrtrate; // Variable to store the systolic value
  int? heartrateValue;
  final HeartRatecontroller _Heartratecontroller = Get.put(HeartRatecontroller());

  Future<void> Day_Chart({bool isSilent = false}) async {
    if (mounted && !isSilent && chartData.isEmpty) setState(() => _isLoading = true);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    try {
      final result = await _Heartratecontroller.Day_Chart(
        userId: user_id,
        date: DateFormat('yyyy-MM-dd').format(selectedDate ?? DateTime.now()),
      );

      print('✅ Day Chart API result: $result');

      if (mounted) {
        setState(() {
          heartrateValue = result['targetHeartRate'];
          hearrtrate = result['recent_heart_rate'];
          chartData = result['chartData'];
          sd_low = result['sd_low'];
          sd_high = result['sd_high'];
        });
      }
      print("sd_low${sd_low.toString()} sd_high ${sd_high.toString()}");
      print('✅ mainDate: $mainDate');
      print('✅ Day_hear_rate: $hearrtrate');
    } catch (e) {
      print('❌ Error fetching HR Day Chart: $e');
    } finally {
      if (mounted && !isSilent) setState(() => _isLoading = false);
    }
  }

 

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    Day_Chart(); // Fetch data on init
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _isLoading
          ? _buildShimmerEffect() // Show shimmer effect while loading
          :  buildWeeklyHeartRateChart(
        chartData: chartData,
        targetHR: target_HR ?? 75,
      ),
    );
  }
  Widget _buildShimmerEffect() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: 1, // Adjust this count as necessary
        itemBuilder: (context, index) {
          return Container(
            height: 200,
            margin: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color:Color(0xFFffffff),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.5),
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: Offset(0, 3),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget buildWeeklyHeartRateChart({
    required List<HeartRateData> chartData,
    required int targetHR,
  }) {
    final screenSize = MediaQuery.of(context).size;

    final double portraitHeight =
    screenSize.height > screenSize.width
        ? screenSize.height
        : screenSize.width;

    int getDayHour(HeartRateData data) {
      if (data.day.contains(':')) {
        final parsed = int.tryParse(data.day.split(':').first);
        if (parsed != null) return parsed;
      }
      return (data.date.hour == 0 && data.day.startsWith('24')) ? 24 : data.date.hour;
    }

    // -------------------------------------------------------
    // ACTUAL HEART RATE DATA
    // -------------------------------------------------------
    final List<HeartRateData> actualHeartRateData = (chartData
        .where((data) => data.heartrate != 0)
        .toList()
      ..sort((a, b) => getDayHour(a).compareTo(getDayHour(b))));

    // -------------------------------------------------------
    // FIND LATEST ACTUAL HEART RATE HOUR
    // -------------------------------------------------------
    final int? latestHeartRateHour =
    actualHeartRateData.isNotEmpty
        ? actualHeartRateData
        .map((data) => getDayHour(data))
        .reduce((a, b) => a > b ? a : b)
        : null;

    // -------------------------------------------------------
    // SD DATA
    // SHOW ONLY UPTO LATEST ACTUAL HR VALUE
    // -------------------------------------------------------
    final List<HeartRateData> sdChartData =
    latestHeartRateHour != null
        ? (chartData
        .where(
          (data) =>
      getDayHour(data) <= latestHeartRateHour,
    )
        .toList()
      ..sort((a, b) => getDayHour(a).compareTo(getDayHour(b))))
        : [];

    return Container(
      width: double.infinity,
      height: portraitHeight * 0.28,

      child: SfCartesianChart(
        plotAreaBorderWidth: 0.0,

        backgroundColor: const Color(0xFFffffff),

        tooltipBehavior: TooltipBehavior(
          enable: true,
          textStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),

        // -------------------------------------------------------
        // X AXIS
        // -------------------------------------------------------
        primaryXAxis: NumericAxis(
          minimum: 0,
          maximum: 24,
          interval: 2,

          title: const AxisTitle(
            text: '',
            textStyle: TextStyle(
              color: AppColors.contentColorBlack,
            ),
          ),

          labelStyle: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),

          majorTickLines: const MajorTickLines(
            width: 0,
          ),

          majorGridLines: const MajorGridLines(
            width: 0,
          ),

          edgeLabelPlacement:
          EdgeLabelPlacement.shift,
        ),

        // -------------------------------------------------------
        // Y AXIS
        // -------------------------------------------------------
        primaryYAxis: NumericAxis(
          maximum: 170,
          interval: 20,
          minimum: 40,

          labelStyle: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),

          majorGridLines:
          const MajorGridLines(width: 0),

          minorGridLines:
          const MinorGridLines(width: 0),

          majorTickLines:
          const MajorTickLines(width: 0),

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

        // -------------------------------------------------------
        // SERIES
        // -------------------------------------------------------
        series: <CartesianSeries>[

          // -----------------------------------------------------
          // STANDARD DEVIATION
          // -----------------------------------------------------
          if (sd_low != null &&
              sd_high != null &&
              sdChartData.isNotEmpty)
            SplineRangeAreaSeries<HeartRateData, num>(
              dataSource: sdChartData,

              xValueMapper: (data, _) =>
              getDayHour(data),

              highValueMapper: (data, _) =>
              sd_high,

              lowValueMapper: (data, _) =>
              sd_low,

              color: Colors.red.withOpacity(0.2),

              name: '',

              enableTooltip: false,
            ),

          // -----------------------------------------------------
          // HEART RATE
          // -----------------------------------------------------
          SplineSeries<HeartRateData, num>(
            name: 'Heart Rate',

            dataSource: actualHeartRateData,

            xValueMapper: (data, _) =>
            getDayHour(data),

            yValueMapper: (data, _) =>
            data.heartrate == 0
                ? null
                : data.heartrate.toDouble(),

            emptyPointSettings: const EmptyPointSettings(
              mode: EmptyPointMode.gap,
            ),

            color: Colors.red,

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



