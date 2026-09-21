
import 'dart:convert';
import 'package:azpire_new/Controller/weight_controller.dart';
import 'package:azpire_new/Model/weight_model.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/utils/apptext.dart';
import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:http/http.dart' as http;

import '../../root/root.dart';

class WeightChartPage extends StatefulWidget {
  const WeightChartPage({super.key});

  @override
  State<WeightChartPage> createState() => WeightChartPageState();
}

class WeightChartPageState extends State<WeightChartPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<WeightChartData> weekChart = [];
  final WeightController _weightcontroller = Get.put(WeightController());
  final List<String> daysOfWeek = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];
  bool _isLoading = false;
  List<WeightChartData> chartData = [];
  double? weightrate;// Variable to store the systolic value
  var bmi1;
  String? mainDate;
  DateTime? selectedDate;
  int? target_weight, target_bmi;




  Future<void> Day_Chart({bool isSilent = false}) async {
    if (mounted && !isSilent && chartData.isEmpty) {
      setState(() {
        _isLoading = true;
      });
    }

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id') ?? "";

    try {
      final result = await _weightcontroller.Day_Chart(
        userId,
        DateFormat('yyyy-MM-dd')
            .format(selectedDate ?? DateTime.now()),
      );

      final List<WeightChartData> data =
      List<WeightChartData>.from(result['chartData'] ?? []);

      final double dayWeight =
          double.tryParse(result['weight']?.toString() ?? '') ?? 0.0;

      final String bmi =
          result['bmi']?.toString() ?? '0';

      print("Weight chart count: ${data.length}");
      print("Weight chart data: $data");
      print("Day weight: $dayWeight");
      print("Target weight: ${result['weight_target']}");

      if (!mounted) return;

      setState(() {
        // chartData = data;
        // weightrate = dayWeight;
        // bmi1 = bmi;

        // target_weight =
        //     int.tryParse(result['weight_target']?.toString() ?? '');
        //
        // target_bmi =
        //     int.tryParse(result['bmi_target']?.toString() ?? '');
        final int apiTargetWeight =
            (result['weight_target'] as num?)?.toInt() ?? 0;

        final int apiTargetBmi =
            (result['bmi_target'] as num?)?.toInt() ?? 0;

        setState(() {
          chartData = data;

          weightrate = dayWeight;
          bmi1 = bmi;

          // Keep existing target if API returns 0
          if (apiTargetWeight > 0) {
            target_weight = apiTargetWeight;
          }

          if (apiTargetBmi > 0) {
            target_bmi = apiTargetBmi;
          }
        });
      });

    } catch (e) {
      print('Error fetching day weight chart: $e');
    } finally {
      if (mounted && !isSilent) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }






  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    Day_Chart();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? _buildShimmerEffect()
          : Column(
        children: [
          Expanded(
            child: _buildChart(
              title: '',
              seriesName: "Weight(lbs)",
              dataSource: chartData,
              xMapper: (data, _) => data.day,
              yMapper: (data, _) => data.weightrate.toDouble(),
              color: Color(0xffF5B849),
            ),
          ),
        ],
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
              color: Colors.white,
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
  Widget _buildChart({
    required String title,
    required String seriesName,
    required List<WeightChartData> dataSource,
    required String Function(WeightChartData, int) xMapper,
    required double Function(WeightChartData, int) yMapper,
    required Color color,
    double maxY = 240,
    double minY = 30,
    double interval = 30,
  }) {
    final double targetValue = (target_weight ?? 0).toDouble();

    print("Weight chart data length: ${dataSource.length}");
    print("Weight target: $targetValue");

    return SfCartesianChart(
      tooltipBehavior: TooltipBehavior(
        enable: true,
        textStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),

      title: ChartTitle(
        alignment: ChartAlignment.near,
        text: title,
        textStyle: Apptextstyle.swn14cothers,
      ),

      plotAreaBorderWidth: 0.0,
      backgroundColor: Colors.white,

      // =========================================================
      // X AXIS : 0 TO 24
      // =========================================================
      primaryXAxis: NumericAxis(
        minimum: 0,
        maximum: 24,
        interval: 2,

        title: const AxisTitle(text: ''),

        labelStyle: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),

        majorTickLines: const MajorTickLines(width: 0),
        majorGridLines: const MajorGridLines(width: 0),

        edgeLabelPlacement: EdgeLabelPlacement.shift,

        axisLabelFormatter: (AxisLabelRenderDetails details) {
          final int hour = details.value.toInt();

          return ChartAxisLabel(
            hour.toString(),
            const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          );
        },
      ),

      // =========================================================
      // Y AXIS
      // =========================================================
      primaryYAxis: NumericAxis(
        minimum: minY,
        maximum: maxY,
        interval: interval,

        title: const AxisTitle(text: ''),

        labelStyle: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),

        majorGridLines: const MajorGridLines(width: 0),
        minorGridLines: const MinorGridLines(width: 0),
        majorTickLines: const MajorTickLines(width: 0),

        // =======================================================
        // TARGET WEIGHT LINE
        // =======================================================
        plotBands: [
          if (targetValue > 0)
            PlotBand(
              isVisible: true,

              // Same value for start/end = horizontal line
              start: targetValue,
              end: targetValue,

              borderColor: Colors.green,
              borderWidth: 2,

              // No text on target line
              text: '',

              horizontalTextAlignment: TextAnchor.end,
              verticalTextAlignment: TextAnchor.middle,
            ),
        ],
      ),

      // =========================================================
      // SERIES
      // =========================================================
      series: <CartesianSeries>[
        // Actual Weight
        if (dataSource.isNotEmpty)
          SplineSeries<WeightChartData, double>(
            name: seriesName,

            dataSource: dataSource,

            // API datetime -> 0 to 24
            //
            // 09:00 AM = 9
            // 09:30 AM = 9.5
            // 12:00 PM = 12
            xValueMapper: (WeightChartData data, _) {
              return data.date.hour +
                  (data.date.minute / 60.0);
            },

            yValueMapper: (WeightChartData data, _) {
              return data.weightrate > 0
                  ? data.weightrate
                  : null;
            },

            color: color,

            markerSettings: const MarkerSettings(
              isVisible: true,
              height: 12,
              width: 12,
            ),
          ),
      ],
    );
  }




}

class WeightTargetData {
  final double hour;
  final double target;

  WeightTargetData({
    required this.hour,
    required this.target,
  });
}

