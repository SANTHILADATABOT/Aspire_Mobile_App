import 'dart:math' as math;
import 'package:azpire_new/View/Dialy_steps.dart';
import 'package:azpire_new/View/Heart_rate.dart';
import 'package:azpire_new/View/Notifications.dart';
import 'package:azpire_new/View/Sleep_chart.dart';
import 'package:azpire_new/View/blood_pressure.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/utils/appimages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

class DashboardSplashContent extends StatefulWidget {
  final VoidCallback? onClose;
  final Map<String, dynamic>? recentData;
  final dynamic email, profile, noti_count, name;

  const DashboardSplashContent({
    super.key,
    this.onClose,
    this.recentData,
    required this.name,
    required this.email,
    required this.profile,
    required this.noti_count,
  });

  @override
  State<DashboardSplashContent> createState() => _DashboardSplashContentState();
}

class _DashboardSplashContentState extends State<DashboardSplashContent> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    final bool isApiLoading =
        widget.recentData == null || widget.recentData!.isEmpty;

    // Parse API Data
    // Parse API Data

// =========================
// HEART RATE
// =========================
    final Map<String, dynamic>? hrData =
    widget.recentData?['heart_rate']?['recent_records']
    is Map
        ? Map<String, dynamic>.from(
      widget.recentData!['heart_rate']['recent_records'],
    )
        : null;

    final String hrValue =
        hrData?['value']?.toString() ?? '65';

    final String hrUnit =
        hrData?['unit']?.toString() ?? 'bpm';

    final String hrStatus =
        hrData?['status']?.toString() ?? 'Resting - within normal range';


// =========================
// BLOOD PRESSURE
// =========================
    final Map<String, dynamic>? bpData =
    widget.recentData?['blood_pressure']?['recent_records']
    is Map
        ? Map<String, dynamic>.from(
      widget.recentData!['blood_pressure']['recent_records'],
    )
        : null;

    final String bpValue =
    bpData?['systolic'] != null &&
        bpData?['diastolic'] != null
        ? '${bpData!['systolic']}/${bpData['diastolic']}'
        : (bpData?['formatted']
        ?.toString()
        .replaceAll(' mmHg', '') ??
        '');

    final String bpUnit =
        bpData?['unit']?.toString() ?? 'mmHg';

    final String bpStatus =
        bpData?['status']?.toString() ?? '';

    final String systolicValue =
        bpData?['systolic']?.toString() ?? '';

    final String diastolicValue =
        bpData?['diastolic']?.toString() ?? '';


// // =========================
// // STEPS
// // =========================

    final Map<String, dynamic>? stepsData =
    widget.recentData?['steps']?['recent_records'] is Map
        ? Map<String, dynamic>.from(
      widget.recentData!['steps']['recent_records'],
    )
        : null;

// Current steps
    final int rawCurrentSteps =
        int.tryParse(
          stepsData?['current']?.toString() ?? '',
        ) ??
            0;

// Target steps
    final int rawTargetSteps =
        int.tryParse(
          stepsData?['target']?.toString() ?? '',
        ) ??
            10000;

// Main value: 7,542
    final String stepsValue =
    NumberFormat.decimalPattern('en_US').format(rawCurrentSteps);

// Calculate progress from current / target
    final double calculatedPercentage =
    rawTargetSteps > 0
        ? (rawCurrentSteps / rawTargetSteps) * 100
        : 0.0;

// Progress for circular ring: 0.0 - 1.0
    final double stepsProgress =
    (calculatedPercentage / 100).clamp(0.0, 1.0);

/// Subtitle: "0.3% of 12k goal"
    String formatGoal(int target) {
      if (target >= 1000) {
        final double thousands = target / 1000;

        if (thousands == thousands.roundToDouble()) {
          return '${thousands.toInt()}k';
        }

        return '${thousands.toStringAsFixed(1)}k';
      }

      return target.toString();
    }

    final String stepsSubtext =
        '${stepsData?['percentage'] ?? 0}% of ${formatGoal(rawTargetSteps)} goal';


    // =========================
// SLEEP
// =========================
    final Map<String, dynamic>? sleepData =
    widget.recentData?['sleep']?['recent_records'] is Map
        ? Map<String, dynamic>.from(
      widget.recentData!['sleep']['recent_records'],
    )
        : null;

    final String totalSleep =
        sleepData?['total_hours']?.toString() ?? '0h 0m';

    final List<dynamic> sleepBreakdown =
    sleepData?['breakdown'] is List
        ? sleepData!['breakdown'] as List<dynamic>
        : <dynamic>[];

    String deepSleep = '0h 0m';
    String middleSleep = '0h 0m';
    String lightSleep = '0h 0m';

// Keep API percentage EXACTLY as String
    String deepSleepPercentage = '0.0';
    String middleSleepPercentage = '0.0';
    String lightSleepPercentage = '0.0';

    for (final item in sleepBreakdown) {
      if (item is! Map) continue;

      final int? sleepValue =
      int.tryParse(item['sleep_value']?.toString() ?? '');

      final String hours =
          item['hours']?.toString() ?? '0h 0m';

      final double percentage =
          double.tryParse(
            item['percentage']?.toString().replaceAll('%', '') ?? '0',
          ) ??
              0.0;

      final String formattedPercentage =
      percentage.toStringAsFixed(1);

      switch (sleepValue) {
        case 3:
          deepSleep = hours;
          deepSleepPercentage = formattedPercentage;
          break;

        case 4:
          middleSleep = hours;
          middleSleepPercentage = formattedPercentage;
          break;

        case 2:
          lightSleep = hours;
          lightSleepPercentage = formattedPercentage;
          break;

        case 6:
          break;
      }
    }

// Only convert to double for the progress bar flex
    final int deepFlex =
        double.tryParse(deepSleepPercentage)?.round() ?? 0;

    final int middleFlex =
        double.tryParse(middleSleepPercentage)?.round() ?? 0;

    final int lightFlex =
        double.tryParse(lightSleepPercentage)?.round() ?? 0;

    final int totalFlex =
        deepFlex + middleFlex + lightFlex;


// =========================
// NUDGE
// =========================
    final Map<String, dynamic>? nudgeData =
    widget.recentData?['nudge'] is Map
        ? Map<String, dynamic>.from(
      widget.recentData!['nudge'],
    )
        : null;

    final String primaryNudgeText =
        nudgeData?['nudge_text']?.toString() ?? '';

    final String subNudgeText =
        nudgeData?['sub_text']?.toString() ?? '';

    final String nudgeTimestamp =
        nudgeData?['timestamp']?.toString() ?? '';

    String formatRecentTime(String timestamp) {
      try {
        final dateTime = DateTime.parse(timestamp);

        return DateFormat(
          'MMM dd, yyyy h:mm a',
          'en_US',
        ).format(dateTime);
      } catch (e) {
        return timestamp;
      }
    }

    final String recentTime =
    nudgeTimestamp.isNotEmpty
        ? formatRecentTime(nudgeTimestamp)
        : '';

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1A3856), // Dark navy theme matching screenshot
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 28.0 : 18.0,
        vertical: 16.0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Drag handle indicator
          // Center(
          //   child: Container(
          //     width: 38,
          //     height: 4,
          //     decoration: BoxDecoration(
          //       color: Colors.white.withValues(alpha: 0.4),
          //       borderRadius: BorderRadius.circular(2),
          //     ),
          //   ),
          // ),
          // const SizedBox(height: 12),
          // Header Row with Close Icon & App Name
          Stack(
            alignment: Alignment.center,
            children: [
              Center(
                child: RichText(
                  text: const TextSpan(
                    children: [
                      TextSpan(
                        text: 'Aspire ',
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 20,
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                        ),
                      ),
                      TextSpan(
                        text: 'Healthspan',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: -10,
                child: IconButton(
                  onPressed: widget.onClose,
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 20,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Close',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Subtitle
          const Text(
            'Your health at a glance',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              letterSpacing: 0.2,
            ),
          ),
          if (subNudgeText.trim().isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              '($subNudgeText)',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: 0.2,
              ),
            ),
          ],
          const SizedBox(height: 16),
          // Decorative ECG Line
          SizedBox(
            height: 18,
            width: double.infinity,
            child: CustomPaint(
              painter: _EcgLinePainter(),
            ),
          ),
          const SizedBox(height: 20),

          if (isApiLoading)
            _buildShimmerContent()
          else ...[
            // 2x2 Grid of Reusable Metric Cards using Appimages (Equal Heights)
            Column(
              children: [
                // 1. HEART RATE + 2. BLOOD PRESSURE
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 175,
                        child: _ReusableMetricCard(
                          title: 'HEART RATE',
                          imagePath: Appimages.Hr_logo,
                          // fallbackIcon: Icons.favorite,
                          iconColor: const Color(0xFFE11D48),
                          iconBgColor: const Color(0xFFFFEAED),
                          valueText: hrValue,
                          unitText: hrUnit,
                          statusText: hrStatus,
                          customContent: SizedBox(
                            height: 16,
                            width: double.infinity,
                            child: CustomPaint(
                              painter: _SparklinePainter(
                                color: const Color(0xFFB91C1C),
                                // points: [
                                //   double.tryParse(hrValue) ?? 0.0,
                                // ],
                              ),
                            ),
                          ),
                          press: () async {
                            await Get.to(() => HeartRateChart(name: widget.name, email: widget.email, profile: widget.profile, noti_count: widget.noti_count));
                          },
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: SizedBox(
                        height: 175,
                        child: _ReusableMetricCard(
                          title: 'BLOOD PRESSURE',
                          imagePath: Appimages.bp_logo,
                          // fallbackIcon: Icons.water_drop,
                          iconColor: const Color(0xFF3B82F6),
                          iconBgColor: const Color(0xFFEEF2FF),
                          valueText: bpValue,
                          unitText: bpUnit,
                          statusText: '',
                          customContent: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  Container(
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE2E8F0),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  FractionallySizedBox(
                                    widthFactor: 0.85,
                                    child: Container(
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: AppColors.color1,
                                        // color: bpStatus.toLowerCase().contains('high')
                                        //     ? AppColors.color1
                                        //     : AppColors.color2,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 6),
                              Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Sys',
                                          style: TextStyle(
                                            fontSize: 9,
                                            color: AppColors.color1,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          'Dia',
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                            fontSize: 9,
                                            color: AppColors.color2,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Column(
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              systolicValue,
                                              textAlign: TextAlign.left,
                                              style: const TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF475569),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              bpStatus,
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.w500,
                                                color: AppColors.color1,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              diastolicValue,
                                              textAlign: TextAlign.right,
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.color2,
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
                          ), press: () async {
                          await Get.to(() => BloodPressureChartPage(name: widget.name, email: widget.email, profile: widget.profile, noti_count: widget.noti_count));
                        },
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // 3. STEPS + 4. SLEEP STAGES
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 175,
                        child: _ReusableMetricCard(
                          title: 'STEPS',
                          imagePath: Appimages.Steps_logo,
                          // fallbackIcon: Icons.directions_walk,
                          iconColor: const Color(0xFFA855F7),
                          iconBgColor: const Color(0xFFF3E8FF),
                          customBody: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 44,
                                height: 44,
                                child: CustomPaint(
                                  painter: _CircularProgressPainter(
                                    progress: stepsProgress,
                                    color: const Color(0xFF10B981),
                                    backgroundColor: const Color(0xFFE2E8F0),
                                    strokeWidth: 5.5,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      stepsValue,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF0F172A),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      stepsSubtext,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w400,
                                        color: Color(0xFF64748B),
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          press: () async {
                            await Get.to(() => StepsChartPage(name: widget.name, email: widget.email, profile: widget.profile, noti_count: widget.noti_count));

                          },
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: SizedBox(
                        height: 175,
                        child: _ReusableMetricCard(
                          title: 'SLEEP STAGES',
                          imagePath: Appimages.sleep_logo,
                          iconColor: const Color(0xFF008080),
                          iconBgColor: const Color(0xFFE0F2FE),

                          valueText: totalSleep,
                          unitText: 'total',

                          statusText: '',

                          customContent: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: SizedBox(
                                  height: 6,
                                  child: totalFlex > 0
                                      ? Row(
                                    children: [
                                      if (deepFlex > 0)
                                        Expanded(
                                          flex: deepFlex,
                                          child: Container(
                                            color: AppColors.others_D,
                                          ),
                                        ),

                                      if (deepFlex > 0 && middleFlex > 0)
                                        const SizedBox(width: 2),

                                      if (middleFlex > 0)
                                        Expanded(
                                          flex: middleFlex,
                                          child: Container(
                                            color: AppColors.others_M,
                                          ),
                                        ),

                                      if ((deepFlex > 0 || middleFlex > 0) &&
                                          lightFlex > 0)
                                        const SizedBox(width: 2),

                                      if (lightFlex > 0)
                                        Expanded(
                                          flex: lightFlex,
                                          child: Container(
                                            color: AppColors.others_L,
                                          ),
                                        ),
                                    ],
                                  )
                                      : const SizedBox.shrink(),
                                ),
                              ),

                              const SizedBox(height: 6),

                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _SleepLegendItem(
                                    color: AppColors.others_D,
                                    text: 'Deep $deepSleepPercentage%',
                                  ),
                                  const SizedBox(height: 2),

                                  _SleepLegendItem(
                                    color: AppColors.others_M,
                                    text: 'Middle $middleSleepPercentage%',
                                  ),
                                  const SizedBox(height: 2),

                                  _SleepLegendItem(
                                    color: AppColors.others_L,
                                    text: 'Light $lightSleepPercentage%',
                                  ),
                                ],
                              ),
                            ],
                          ),
                          press: () async {
                            await Get.to(() => SleepChartPage(name: widget.name, email: widget.email, profile: widget.profile, noti_count: widget.noti_count));

                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            // GridView.builder(
            //   shrinkWrap: true,
            //   physics: const NeverScrollableScrollPhysics(),
            //   itemCount: 4,
            //   gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            //     crossAxisCount: 2,
            //     mainAxisSpacing: 12,
            //     crossAxisSpacing: 12,
            //     mainAxisExtent: 175,
            //   ),
            //   itemBuilder: (context, index) {
            //     switch (index) {
            //     // 1. HEART RATE CARD
            //       case 0:
            //         return _ReusableMetricCard(
            //           title: 'HEART RATE',
            //           imagePath: Appimages.Hr_logo,
            //          // fallbackIcon: Icons.favorite,
            //           iconColor: const Color(0xFFE11D48),
            //           iconBgColor: const Color(0xFFFFEAED),
            //           valueText: hrValue,
            //           unitText: hrUnit,
            //           statusText: hrStatus,
            //           customContent: SizedBox(
            //             height: 16,
            //             width: double.infinity,
            //             child: CustomPaint(
            //               painter: _SparklinePainter(
            //                 color: const Color(0xFFB91C1C),
            //                 // points: [
            //                 //   double.tryParse(hrValue) ?? 0.0,
            //                 // ],
            //               ),
            //             ),
            //           ),
            //         );
            //
            //     // 2. BLOOD PRESSURE CARD
            //       case 1:
            //         return _ReusableMetricCard(
            //           title: 'BLOOD PRESSURE',
            //           imagePath: Appimages.bp_logo,
            //          // fallbackIcon: Icons.water_drop,
            //           iconColor: const Color(0xFF3B82F6),
            //           iconBgColor: const Color(0xFFEEF2FF),
            //           valueText: bpValue,
            //           unitText: bpUnit,
            //           statusText: '',
            //           customContent: Column(
            //             crossAxisAlignment: CrossAxisAlignment.start,
            //             children: [
            //               Stack(
            //                 children: [
            //                   Container(
            //                     height: 7,
            //                     decoration: BoxDecoration(
            //                       color: const Color(0xFFE2E8F0),
            //                       borderRadius: BorderRadius.circular(4),
            //                     ),
            //                   ),
            //                   FractionallySizedBox(
            //                     widthFactor: 0.85,
            //                     child: Container(
            //                       height: 7,
            //                       decoration: BoxDecoration(
            //                         color: AppColors.color1,
            //                         // color: bpStatus.toLowerCase().contains('high')
            //                         //     ? AppColors.color1
            //                         //     : AppColors.color2,
            //                         borderRadius: BorderRadius.circular(4),
            //                       ),
            //                     ),
            //                   ),
            //                 ],
            //               ),
            //                SizedBox(height: 6),
            //               Column(
            //                 children: [
            //                   Row(
            //                     children: [
            //                       Expanded(
            //                         child: Text(
            //                           'Sys',
            //                           style: TextStyle(
            //                             fontSize: 9,
            //                             color: AppColors.color1,
            //                           ),
            //                         ),
            //                       ),
            //
            //                       Expanded(
            //                         child: Text(
            //                           'Dia',
            //                           textAlign: TextAlign.right,
            //                           style: TextStyle(
            //                             fontSize: 9,
            //                             color: AppColors.color2,
            //                           ),
            //                         ),
            //                       ),
            //                     ],
            //                   ),
            //
            //                   const SizedBox(height: 2),
            //                   Column(
            //                     children: [
            //                       // Values
            //                       Row(
            //                         children: [
            //                           Expanded(
            //                             child: Text(
            //                               systolicValue,
            //                               textAlign: TextAlign.left,
            //                               style: const TextStyle(
            //                                 fontSize: 9,
            //                                 fontWeight: FontWeight.w600,
            //                                 color: Color(0xFF475569),
            //                               ),
            //                             ),
            //                           ),
            //
            //                           Expanded(
            //                             child: Text(
            //                               bpStatus,
            //                               textAlign: TextAlign.center,
            //                               style: TextStyle(
            //                                 fontSize: 9,
            //                                 fontWeight: FontWeight.w500,
            //                                 color: AppColors.color1,
            //                               ),
            //                             ),
            //                           ),
            //
            //                           Expanded(
            //                             child: Text(
            //                               diastolicValue,
            //                               textAlign: TextAlign.right,
            //                               style: TextStyle(
            //                                 fontSize: 9,
            //                                 fontWeight: FontWeight.w600,
            //                                 color: AppColors.color2,
            //                               ),
            //                             ),
            //                           ),
            //                         ],
            //                       ),
            //                     ],
            //                   ),
            //                 ],
            //               )
            //             ],
            //           ),
            //         );
            //
            //
            const SizedBox(height: 10),
            Transform.translate(
              offset: const Offset(0, 0),
              child: _NudgeCard(
                primaryText: primaryNudgeText,
              ),
            ),
            const SizedBox(height: 20),
            // Footer Text
            Text(
              recentTime.isNotEmpty
                  ? 'Updated at: $recentTime'
                  : 'Updated at: --',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white54,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _buildShimmerContent() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        children: [
          // 1. HEART RATE + 2. BLOOD PRESSURE
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildShimmerMetricCard(),
              ),

              // EXACT SAME GAP AS ELSE
              const SizedBox(width: 12),

              Expanded(
                child: _buildShimmerMetricCard(),
              ),
            ],
          ),

          // EXACT SAME GAP AS ELSE
          const SizedBox(height: 10),

          // 3. STEPS + 4. SLEEP STAGES
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildShimmerMetricCard(
                  isSteps: true,
                ),
              ),

              // EXACT SAME GAP AS ELSE
              const SizedBox(width: 12),

              Expanded(
                child: _buildShimmerMetricCard(),
              ),
            ],
          ),

          // EXACT SAME GAP AS ELSE
          const SizedBox(height: 18),

          // NUDGE CARD SHIMMER
          Container(
            width: double.infinity,
            height: 75,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 60,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.grey[400],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        height: 14,
                        decoration: BoxDecoration(
                          color: Colors.grey[400],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Same spacing before Updated At
          const SizedBox(height: 20),

          Container(
            width: 140,
            height: 12,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(4),
            ),
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildShimmerMetricCard({
    bool isSteps = false,
  }) {
    return SizedBox(
      height: 175,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Main value
            Container(
              width: 80,
              height: 22,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(4),
              ),
            ),

            const SizedBox(height: 12),

            if (isSteps) ...[
              // Steps circular progress placeholder
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey[400],
                    ),
                  ),

                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 70,
                          height: 18,
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: double.infinity,
                          height: 10,
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ] else ...[
              // Content placeholder
              Container(
                width: double.infinity,
                height: 10,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),

              const SizedBox(height: 8),

              Container(
                width: 100,
                height: 10,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Widget _buildShimmerContent() {
  //   return Shimmer.fromColors(
  //     baseColor: Colors.grey[300]!,
  //     highlightColor: Colors.grey[100]!,
  //     child: Column(
  //       children: [
  //         GridView.builder(
  //           shrinkWrap: true,
  //           physics: const NeverScrollableScrollPhysics(),
  //           itemCount: 4,
  //           gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
  //             crossAxisCount: 2,
  //             mainAxisSpacing: 12,
  //             crossAxisSpacing: 12,
  //             mainAxisExtent: 175,
  //           ),
  //           itemBuilder: (context, index) {
  //             return Container(
  //               padding: const EdgeInsets.all(12),
  //               decoration: BoxDecoration(
  //                 color: Colors.white,
  //                 borderRadius: BorderRadius.circular(16),
  //               ),
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Row(
  //                     children: [
  //                       Container(
  //                         width: 32,
  //                         height: 32,
  //                         decoration: BoxDecoration(
  //                           color: Colors.grey[400],
  //                           borderRadius: BorderRadius.circular(10),
  //                         ),
  //                       ),
  //                       const SizedBox(width: 8),
  //                       Expanded(
  //                         child: Container(
  //                           height: 12,
  //                           decoration: BoxDecoration(
  //                             color: Colors.grey[400],
  //                             borderRadius: BorderRadius.circular(4),
  //                           ),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                   const SizedBox(height: 16),
  //                   Container(
  //                     width: 80,
  //                     height: 22,
  //                     decoration: BoxDecoration(
  //                       color: Colors.grey[400],
  //                       borderRadius: BorderRadius.circular(4),
  //                     ),
  //                   ),
  //                   const SizedBox(height: 12),
  //                   Container(
  //                     width: double.infinity,
  //                     height: 12,
  //                     decoration: BoxDecoration(
  //                       color: Colors.grey[400],
  //                       borderRadius: BorderRadius.circular(4),
  //                     ),
  //                   ),
  //                   const SizedBox(height: 8),
  //                   Container(
  //                     width: 100,
  //                     height: 10,
  //                     decoration: BoxDecoration(
  //                       color: Colors.grey[400],
  //                       borderRadius: BorderRadius.circular(4),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             );
  //           },
  //         ),
  //         const SizedBox(height: 18),
  //         Container(
  //           width: double.infinity,
  //           height: 75,
  //           padding: const EdgeInsets.all(16),
  //           decoration: BoxDecoration(
  //             color: Colors.white,
  //             borderRadius: BorderRadius.circular(18),
  //           ),
  //           child: Row(
  //             children: [
  //               Container(
  //                 width: 4,
  //                 height: double.infinity,
  //                 decoration: BoxDecoration(
  //                   color: Colors.grey[400],
  //                   borderRadius: BorderRadius.circular(2),
  //                 ),
  //               ),
  //               const SizedBox(width: 14),
  //               Expanded(
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.center,
  //                   mainAxisAlignment: MainAxisAlignment.center,
  //                   children: [
  //                     Container(
  //                       width: 60,
  //                       height: 12,
  //                       decoration: BoxDecoration(
  //                         color: Colors.grey[400],
  //                         borderRadius: BorderRadius.circular(4),
  //                       ),
  //                     ),
  //                     const SizedBox(height: 10),
  //                     Container(
  //                       width: double.infinity,
  //                       height: 14,
  //                       decoration: BoxDecoration(
  //                         color: Colors.grey[400],
  //                         borderRadius: BorderRadius.circular(4),
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //         const SizedBox(height: 20),
  //         Container(
  //           width: 140,
  //           height: 12,
  //           decoration: BoxDecoration(
  //             color: Colors.grey[400],
  //             borderRadius: BorderRadius.circular(4),
  //           ),
  //         ),
  //         const SizedBox(height: 12),
  //       ],
  //     ),
  //   );
  // }
}

/// Single Reusable Metric Card Widget using Appimages
class _ReusableMetricCard extends StatelessWidget {
  final String title;
  final String imagePath;
  final IconData? fallbackIcon;
  final Color iconColor;
  final Color iconBgColor;
  final String valueText;
  final String unitText;
  final String statusText;
  final Widget? customContent;
  final Widget? customBody;
  final VoidCallback press;
  const _ReusableMetricCard({
    required this.title,
    required this.imagePath,
    this.fallbackIcon,
    required this.iconColor,
    required this.iconBgColor,
    this.valueText = '',
    this.unitText = '',
    this.statusText = '',
    this.customContent,
    this.customBody,
    required this.press
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: press,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              spreadRadius: 0,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Image.asset(
                    imagePath,
                    width: 22,
                    height: 22,
                    color: iconColor,
                    colorBlendMode: BlendMode.srcIn,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF475569),
                      letterSpacing: 0.4,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (customBody != null)
              Expanded(child: customBody!)
            else
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (valueText.isNotEmpty)
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '$valueText ',
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            if (unitText.isNotEmpty)
                              TextSpan(
                                text: unitText,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF475569),
                                ),
                              ),
                          ],
                        ),
                      ),
                    if (customContent != null) ...[
                      const SizedBox(height: 8),
                      customContent!,
                    ],
                    if (statusText.isNotEmpty) ...[
                     SizedBox(height: 10,),
                      Text(
                        statusText,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF64748B),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}


class _SleepLegendItem extends StatelessWidget {
  final Color color;
  final String text;

  const _SleepLegendItem({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            fontSize: 10,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

/// Nudge Card Widget
class _NudgeCard extends StatelessWidget {
  final String primaryText;
  //final String subText;

  const _NudgeCard({
    required this.primaryText,
    //required this.subText,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap:() => Get.to(() => Notifications_Screen()),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Green accent line on left
              Container(
                width: 4,
                decoration: BoxDecoration(
                  //color: const Color(0xFF10B981),
                  color: Colors.black.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
               SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'NUDGE',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF047857),
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildFormattedPrimaryText(primaryText),
                    // if (subText.isNotEmpty) ...[
                    //   const SizedBox(height: 10),
                    //   Text(
                    //     subText,
                    //     textAlign: TextAlign.center,
                    //     style: const TextStyle(
                    //       fontSize: 11.5,
                    //       color: Color(0xFF64748B),
                    //       fontWeight: FontWeight.w400,
                    //     ),
                    //   ),
                    // ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormattedPrimaryText(String text) {
    final regex = RegExp(r'(\d[\d,]*\s+steps)');
    final match = regex.firstMatch(text);
    if (match != null) {
      final matchedText = match.group(0)!;
      final parts = text.split(matchedText);
      return RichText(
        textAlign: TextAlign.left,
        text: TextSpan(
          style: const TextStyle(
            fontSize: 13.5,
            color: Color(0xFF1E293B),
            height: 1.35,
            fontWeight: FontWeight.w500,
          ),
          children: [
            TextSpan(text: parts[0]),
            TextSpan(
              text: matchedText,
              style: const TextStyle(
                //color: Color(0xFF10B981),
                color: Color(0xFF1E293B),
                fontWeight: FontWeight.w500,
              ),
            ),
            if (parts.length > 1) TextSpan(text: parts[1]),
          ],
        ),
      );
    }
    return Text(
      text,
      textAlign: TextAlign.left,
      style: const TextStyle(
        fontSize: 13.5,
        color: Color(0xFF1E293B),
        height: 1.35,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

/// ECG pulse line custom painter
class _EcgLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFC86D6B)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;

    final path = Path();
    final midY = size.height / 2;
    final midX = size.width / 2;

    path.moveTo(0, midY);
    path.lineTo(midX - 30, midY);
    path.lineTo(midX - 20, midY);
    path.lineTo(midX - 12, midY + 4);
    path.lineTo(midX - 6, midY - 14);
    path.lineTo(midX + 4, midY + 12);
    path.lineTo(midX + 12, midY - 6);
    path.lineTo(midX + 20, midY);
    path.lineTo(size.width, midY);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Mini Sparkline Custom Painter
class _SparklinePainter extends CustomPainter {
  final Color color;

  _SparklinePainter({
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;

    final path = Path();

    final centerY = size.height / 2;

    // Screenshot proportions:
    //
    // ────────────────╱╲╲╱────────────────────────
    //                 ↑  ↓
    //              peak  valley

    // Start of line
    path.moveTo(0, centerY);

    // Short flat section
    path.lineTo(size.width * 0.24, centerY);

    // Upward peak
    path.lineTo(
      size.width * 0.29,
      centerY - size.height * 0.48,
    );

    // Downward peak
    path.lineTo(
      size.width * 0.39,
      centerY + size.height * 0.48,
    );

    // Return to baseline
    path.lineTo(
      size.width * 0.44,
      centerY,
    );

    // Long flat section
    path.lineTo(size.width, centerY);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}


/// Circular Progress Custom Painter for Steps Donut Ring
class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color backgroundColor;
  final double strokeWidth;

  _CircularProgressPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final bgPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, bgPaint);

    final progressPaint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

