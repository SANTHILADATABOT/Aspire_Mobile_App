import 'dart:convert';
import 'package:azpire_new/Controller/sleep_controller.dart';
import 'package:azpire_new/Model/sleep_model.dart';
import 'package:azpire_new/View/Sleep_chart.dart';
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




class SleepChart extends StatefulWidget {
  const SleepChart({super.key});

  @override
  State<SleepChart> createState() => SleepChartState();
}

class SleepChartState extends State<SleepChart> {

  final List<String> daysOfWeek = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];
  final SleepController _sleepcontroller = Get.put(SleepController());
  bool _isLoading = false;
  String formattedTime = "";
  List<SleepBarData> _daySleepBars = [];
  List<SleepBarData> _weekSleepBars = [];
  DateTime? selectedDate;
  List<SleepDataChart1> _sleepsData = [];
  double yAxisMax = 0;
  String? deepPercentage;
  String? lightPercentage;
  String? remPercentage;
  String? middlePercentage;
  String? totalPercentage;
  String? deepsleep; // Variable to store the systolic value
  String? lightsleep;
  String? remsleep;
  String? totalsleep;
  String? awake;
  String? day_target_sleep;
  double? targetSleepValue;
  String? mainDate;
  bool target_visible = false;

  @override
  void initState() {
    super.initState();
    Day_Chart();
    mainDate = DateFormat('MMMM dd, yyyy').format(DateTime.now());
    selectedDate = DateTime.now(); // To show today's date initially
  }

  Color _getColor(int value) {
    switch (value) {
      case 2: return Color(0xFFa4bce7); // Light
      case 3: return Color(0xFFb5e78c);
      case 4: return Color(0xFFef989e);
      case 5: return Color(0xFFef989e);
      default: return Color(0xFFef989e); // Unknown or filler
    }
  }

  String? _formatPercentage(dynamic value) {
    if (value is String) {
      final stripped = value.replaceAll('%', '');
      final parsed = double.tryParse(stripped);
      return parsed != null ? '${parsed.toStringAsFixed(1)}%' : null;
    } else if (value is num) {
      return '${value.toDouble().toStringAsFixed(1)}%';
    }
    return null;
  }

  Future<void> Day_Chart({bool isSilent = false}) async {
    if (mounted && !isSilent && _daySleepBars.isEmpty) setState(() => _isLoading = true);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var user_id = prefs.getString('user_id') ?? "";
    try {
      final result = await _sleepcontroller.Day_Chart(
        userId: user_id,
        date: DateFormat('yyyy-MM-dd').format(selectedDate ?? DateTime.now()),
        type: 'daily',
      );

      if (mounted) {
        setState(() {
          _daySleepBars = result['chartData'];
          _sleepsData = result['summaryData'];
          mainDate = result['mainDate'];
          deepsleep = result['recent_deep'];
          lightsleep = result['recent_light'];
          remsleep = result['recent_rem'];
          deepPercentage = _formatPercentage(result['recent_deep_percent']);
          lightPercentage = _formatPercentage(result['recent_light_percent']);
          middlePercentage = _formatPercentage(result['recent_rem_percent']);
          yAxisMax = result['y_axis_max'];
          totalsleep = result['recent_total'];
          totalPercentage = result['recent_total_percent'];
          day_target_sleep = result['target_sleep']; // Original String
          targetSleepValue =
              parseTargetSleep(day_target_sleep!);
          // targetSleepValue = parseTargetSleep(
          //   day_target_sleep ?? '0 hr 0 mins',
          // );
          target_visible = true;
        });
      }

      print("✅ Sleep Chart Data Loaded");
    } catch (e) {
      print('❌ Error loading sleep chart: $e');
    } finally {
      if (mounted && !isSilent) setState(() => _isLoading = false);
    }
  }

  double parseTargetSleep(String targetSleepString) {
    final regex = RegExp(r'(\d+)\s*h(?:rs?)?\s*(\d+)?\s*m(?:ins?)?', caseSensitive: false);
    final match = regex.firstMatch(targetSleepString);
    if (match != null) {
      final hours = double.tryParse(match.group(1) ?? '0') ?? 0;
      final minutes = double.tryParse(match.group(2) ?? '0') ?? 0;
      return hours + (minutes / 60.0);
    }
    return 0;
  }


  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: _isLoading
            ? _buildShimmerEffect()
            : Column(
          children: [
            /// Chart takes available space
            Expanded(
              child: SfCartesianChart(
                tooltipBehavior: TooltipBehavior(
                  enable: true,
                  textStyle: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold
                  ),
                  canShowMarker: false, // Hides the marker dot
                ),
                onTooltipRender: (TooltipArgs args) {
                  final dayLabel = args.dataPoints![args.pointIndex!.toInt()].x;
                  final summary = _sleepsData.firstWhere(
                        (e) => e.day_name == dayLabel,
                    orElse: () => SleepDataChart1(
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
                plotAreaBorderWidth: 0.0,
                plotAreaBorderColor: AppColors.greyshaded100,
                backgroundColor: Colors.white,
                // primaryXAxis: CategoryAxis(
                //   majorGridLines: const MajorGridLines(width: 0),
                //   majorTickLines: MajorTickLines(width: 0),
                //   axisLine: const AxisLine(width: 1, color: AppColors.Grey),
                //   title: AxisTitle(text: ''),
                //   labelStyle: TextStyle(
                //     fontSize: 9,
                //     fontWeight: FontWeight.bold,
                //     color: Colors.black
                //   ),
                // ),
                primaryXAxis:CategoryAxis(
                  majorGridLines: MajorGridLines(width: 0),
                  majorTickLines: MajorTickLines(width: 0),
                  axisLine: AxisLine(width: 1, color: AppColors.Grey),
                  labelStyle: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  title: AxisTitle(
                      text:selectedDate != null
                          ? DateFormat('MMM dd, yyyy').format(selectedDate!)
                          : '',
                  ),
                  // labelIntersectAction: AxisLabelIntersectAction.none, // ✅ Prevents skipping
                  // maximumLabels: 12,
                  interval: 1,
                ),
                primaryYAxis: NumericAxis(
                  majorGridLines: const MajorGridLines(width: 0),
                  minorGridLines: const MinorGridLines(width: 0),
                  majorTickLines: MajorTickLines(width: 0),
                  minimum: 0,
                  maximum: yAxisMax,
                  interval: 1,
                  labelStyle: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: Colors.black
                  ),
                  title: const AxisTitle(
                    text: '',
                    textStyle: TextStyle(color: AppColors.contentColorBlack),
                  ),
                  plotBands: [
                    if (targetSleepValue != null && targetSleepValue! > 0)
                      PlotBand(
                        isVisible: true,
                        start: targetSleepValue,
                        end: targetSleepValue,
                        borderColor:AppColors.target_color,
                        borderWidth: 2,
                        text: '',
                        horizontalTextAlignment: TextAnchor.end,
                        verticalTextAlignment: TextAnchor.middle,
                      ),
                  ],
                ),
                series: <CartesianSeries>[
                  RangeColumnSeries<SleepBarData, String>(
                    dataSource: _daySleepBars,
                    xValueMapper: (SleepBarData data, _) => data.label,
                    lowValueMapper: (SleepBarData data, _) => data.startHour,
                    highValueMapper: (SleepBarData data, _) => data.endHour,
                    pointColorMapper: (SleepBarData data, _) => _getColor(data.value),
                    name: 'Sleep',
                  ),
                ],
              ),
            ),

          ]
        ),
      ),
    );
  }




  Widget _buildLegendItem(Color color, String label) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey.shade500),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 5, vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(width: 15, height: 10, color: color),
            SizedBox(width: 5),
            Text(label, style: Apptextstyle.s12wbcb),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendvalues(Color color, Color Color1,String label) {
    return Container(
      decoration: BoxDecoration(
        color:  color,
        border: Border.all(
          color: Color1, // Border color for Deep Sleep
          width: 1.0,
        ),
        borderRadius: BorderRadius.circular(5),
      ),
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Text(
            label,
          overflow: TextOverflow.ellipsis,
          style:Apptextstyle.s10wbcB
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
}








