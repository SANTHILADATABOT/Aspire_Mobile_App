
import 'package:azpire_new/Controller/bloodpressure_controller.dart';
import 'package:azpire_new/Model/bloodpressure_model.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../root/root.dart';

class BloodPressureChart extends StatefulWidget {
  const BloodPressureChart({super.key});

  @override
  State<BloodPressureChart> createState() => BloodPressureChartState();
}

class BloodPressureChartState extends State<BloodPressureChart>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<BloodPressureData> chartData = [];
  final List<String> daysOfWeek = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];
  bool _isLoading = false;

  final BloodPressureController _bloodpressurecontroller = Get.put(BloodPressureController());
  DateTime? selectedDate;
  String? mainDate;
  double? diastolic_sd_low;
  double? systolic_sd_high;
  double? systolic_sd_low;
  double? diastolic_sd_high;
  int? target_sys, target_dys;
  int? systolicValue; // Variable to store the systolic value
  int? diastolicValue;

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

  Future<void> Day_Chart({bool isSilent = false}) async {
    if (mounted && !isSilent && chartData.isEmpty) setState(() => _isLoading = true);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    try {
      final result = await _bloodpressurecontroller.Day_Chart(
          userId: user_id,
          date: DateFormat('yyyy-MM-dd').format(selectedDate ?? DateTime.now()),
          type: 'daily'
      );

      if (mounted) {
        setState(() {
          systolicValue = result['dayBpSystolic'];
          diastolicValue = result['dayBpDiastolic'];
          target_sys = result['targetSystolic'];
          target_dys = result['targetDiastolic'];
          chartData = result['chartData'];
          diastolic_sd_low = (result['diastolic_sd_low'] as num?)?.toDouble();
          systolic_sd_high = (result['systolic_sd_high'] as num?)?.toDouble();
          systolic_sd_low = (result['systolic_sd_low'] as num?)?.toDouble();
          diastolic_sd_high = (result['diastolic_sd_high'] as num?)?.toDouble();
        });
      }
    } catch (e) {
      print('Error fetching BP Day Chart: $e');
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
          ? _buildShimmerEffect() :
      buildWeeklyBloodPressureChart(
        chartData: chartData,
        targetSystolic: target_sys ?? 120,
        targetDiastolic: target_dys ?? 80,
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
              color: Color(0xFFffffff),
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


  Widget buildWeeklyBloodPressureChart({
    required List<BloodPressureData> chartData,
    required int targetSystolic,
    required int targetDiastolic,

  }) {
    final screenSize = MediaQuery.of(context).size;
    final double portraitHeight = screenSize.height > screenSize.width
        ? screenSize.height
        : screenSize.width;

    print("$systolic_sd_low....$systolic_sd_high");
    final List<BloodPressureData> targetChartData = chartData.length >= 2
        ? chartData
        : [
      ...chartData,
      BloodPressureData(
        months: '',
        Year: '',
        day: chartData.isEmpty
            ? '23:59'
            : '${DateFormat('HH:mm').format(
          chartData.first.date.add(const Duration(minutes: 1)),
        )}',
        date: chartData.isEmpty
            ? DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
          23,
          59,
        )
            : chartData.first.date.add(const Duration(minutes: 1)),
        systolic: 0,
        diastolic: 0,
        targetSystolic: targetSystolic,
        targetDiastolic: targetDiastolic,
        systolic_sd_high: 0,
        systolic_sd_low: 0,
        diastolic_sd_high: 0,
        diastolic_sd_low: 0,
      ),
    ];

    return Container(
      width: double.infinity,
      height: portraitHeight * 0.30,
      child: SfCartesianChart(
        plotAreaBorderWidth: 0.0,
        backgroundColor: Color(0xFFffffff),
        tooltipBehavior: TooltipBehavior(
            enable: true,
            textStyle: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold
            )
        ),
        primaryXAxis: CategoryAxis(
          title: AxisTitle( text: 'Time of Day',),
          labelStyle: TextStyle(fontSize: 9,
              fontWeight: FontWeight.bold,
              color: Colors.black
          ),
          majorTickLines: MajorTickLines(width: 0),
          majorGridLines: MajorGridLines(width: 0),
          labelPlacement: LabelPlacement.onTicks,
          edgeLabelPlacement: EdgeLabelPlacement.shift,
          axisLabelFormatter: (AxisLabelRenderDetails details) {
            if (chartData.isEmpty) {
              return  ChartAxisLabel(
                '',
                TextStyle(fontSize: 0),
              );
            }

            return ChartAxisLabel(
              details.text,
              const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            );
          },
        ),
        primaryYAxis: NumericAxis(
          majorGridLines:  MajorGridLines(width: 0),
          minorGridLines:  MinorGridLines(width: 0),
          majorTickLines: MajorTickLines(width: 0),
          minimum: 60,
          maximum: 200,
          interval: 20,
          // title: AxisTitle(text: 'mmHg',textStyle: TextStyle(color: AppColors.White)),
          labelStyle: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: Colors.black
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
        series: <CartesianSeries>[
          SplineRangeAreaSeries<BloodPressureData, String>(
            //dataSource: chartData.where((d) => d.date.isBefore(DateTime.now().add(Duration(days: 0)))).toList(),
            dataSource: chartData,
            xValueMapper: (data, _) => data.day,
            highValueMapper: (data, _) => systolic_sd_high,
            lowValueMapper: (data, _) => systolic_sd_low,
            color: Color(0xFFd9d9ff).withOpacity(0.6),
            name: '',
            enableTooltip: false,
          ),
          SplineRangeAreaSeries<BloodPressureData, String>(
            // dataSource: chartData.where((d) => d.date.isBefore(DateTime.now().add(Duration(days: 0)))).toList(),
            dataSource: chartData,
            xValueMapper: (data, _) => data.day,
            highValueMapper: (data, _) => diastolic_sd_high,
            lowValueMapper: (data, _) => diastolic_sd_low,
            color: Color(0xFFfddcc9).withOpacity(0.6),
            name: '',
            enableTooltip: false,
          ),
          // Target Lines
          // LineSeries<BloodPressureData, String>(
          //   name: 'Target Systolic',
          //   dataSource: chartData,
          //   xValueMapper: (data, _) => data.day,
          //   yValueMapper: (data, _) => targetSystolic,
          //   color: Colors.green,
          //   width: 2,
          //   enableTooltip: false,
          //   markerSettings: MarkerSettings(
          //       isVisible: false
          //   ),
          // ),
          //
          // LineSeries<BloodPressureData, String>(
          //   name: 'Target Diastolic',
          //   dataSource: chartData,
          //   xValueMapper: (data, _) => data.day,
          //   yValueMapper: (data, _) => targetDiastolic,
          //   color: Colors.green,
          //   // dashArray: [5, 5],
          //   width: 2,
          //   enableTooltip: false,
          //   markerSettings: MarkerSettings(
          //       isVisible: false
          //   ),
          // ),
          // Target Systolic
//           LineSeries<BloodPressureData, String>(
//             name: 'Target Systolic',
//             dataSource: targetChartData,
//             xValueMapper: (data, _) => data.day,
//             yValueMapper: (data, _) => targetSystolic,
//             color: Colors.green,
//             width: 2,
//             enableTooltip: false,
//             markerSettings: const MarkerSettings(
//               isVisible: false,
//             ),
//           ),
//
// // Target Diastolic
//           LineSeries<BloodPressureData, String>(
//             name: 'Target Diastolic',
//             dataSource: targetChartData,
//             xValueMapper: (data, _) => data.day,
//             yValueMapper: (data, _) => targetDiastolic,
//             color: Colors.green,
//             width: 2,
//             enableTooltip: false,
//             markerSettings: const MarkerSettings(
//               isVisible: false,
//             ),
//           ),
          // Systolic Line
          SplineSeries<BloodPressureData, String>(
            name: 'Systolic',
            dataSource: chartData,
            xValueMapper: (data, _) => data.day,
            yValueMapper: (data, _) => data.systolic == 0 ? null: data.systolic,
            color: Color(0xFF5454ff),
            markerSettings: const MarkerSettings(
                isVisible: true,
                height: 12,width: 12
            ),
          ),
          // Diastolic Line
          SplineSeries<BloodPressureData, String>(
            name: 'Diastolic',
            dataSource: chartData,
            xValueMapper: (data, _) => data.day,
            yValueMapper: (data, _) => data.diastolic == 0 ? null : data.diastolic,
            color: Color(0xFFf6803d),
            markerSettings: const MarkerSettings(
                isVisible: true,
                height: 12,width: 12
            ),
          ),

        ],
      ),
    );
  }

}
