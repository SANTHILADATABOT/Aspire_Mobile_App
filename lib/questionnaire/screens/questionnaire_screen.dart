import 'dart:convert';
import 'package:azpire_new/cling_ble_service.dart';
import 'package:azpire_new/questionnaire/models/questionnaire_master_model.dart';
import 'package:azpire_new/questionnaire/models/questionnaire_view_model.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/flutter_percent_indicator.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';

import '../provider/questionnaire_provider.dart';
import '../widgets/reusable_question_widgets.dart';
import '../../View/Dashboard_screen.dart';
import '../../View/bluetoothscreen.dart';
import '../../utils/app_color.dart';
import '../../utils/apptextstyle.dart';

class QuestionnaireScreen extends StatefulWidget {
  final bool isEditMode;

  const QuestionnaireScreen({
    super.key,
    required this.isEditMode,
  });

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  String _userId = '';

  @override
  void initState() {
    super.initState();
    _loadUserAndData();
  }

  final Set<int> _expandedMedicationIndexes = {};

  Future<void> _loadUserAndData() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id') ?? '';
    setState(() {
      _userId = userId;
    });

    if (userId.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Provider.of<QuestionnaireProvider>(context, listen: false)
            .loadQuestionnaire(userId, isEditMode: widget.isEditMode);
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.defaultDialog(
          title: "Session Expired",
          middleText: "Please login to proceed.",
          barrierDismissible: false,
          textConfirm: "Login",
          confirmTextColor: Colors.white,
          buttonColor: AppColors.others,
          onConfirm: () {
            Get.offAllNamed('/login'); // Fallback or route directly
          },
        );
      });
    }
  }

  Future<void> _handleNavigationAfterSave() async {
    if (widget.isEditMode) {
      // In Edit Mode, we popped from Drawer. Just go back to Drawer/Dashboard screen.
      Navigator.of(context).pop();
      return;
    }

    // In Creation Mode, user is entering the app. Identify registered device and navigate to Dashboard.
    final prefs = await SharedPreferences.getInstance();
    String registeredDevice = prefs.getString('DeviceId') ?? '';

    if (registeredDevice.isNotEmpty) {
      print("Navigating to DashboardScreen with deviceID: '$registeredDevice'");
      Get.offAll(() => DashboardScreen(deviceID: registeredDevice));
    } else {
      print("No registered device found. Navigating to BluetoothPair");
      Get.offAll(() => BluetoothPair());
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuestionnaireProvider>(context);
    Size size = MediaQuery
        .of(context)
        .size;

    // Disable pop scope in mandatory creation mode
    return WillPopScope(
      onWillPop: () async {
        if (!widget.isEditMode) {
          // Block back navigation when filling out mandatory registration form
          Get.snackbar(
            "Required Profile questionnaire",
            "You must complete this onboarding questionnaire before accessing the dashboard.",
            backgroundColor: Colors.red.withOpacity(0.9),
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
          return false;
        }
        return true;
      },
      child: Scaffold(
        backgroundColor:AppColors.updatedcolor,
        appBar: AppBar(
          backgroundColor: AppColors.updatedcolor,
          elevation: 1,
          automaticallyImplyLeading:
          widget.isEditMode,
          // Only show back arrow if in edit mode
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(
            widget.isEditMode ? "Update Questionnaire" : "Questionnaire",
            style: Apptextstyle.s18wbcw,
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Builder(
                  builder: (context) {
                    if (provider.isLoading) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                                valueColor:
                                AlwaysStoppedAnimation(AppColors.others)),
                            SizedBox(height: 16),
                            Text("Loading questionnaire profile...",
                                style: Apptextstyle.s14w500cw),
                          ],
                        ),
                      );
                    }

                    if (provider.errorMessage != null) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Card(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                            elevation: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.error_outline,
                                      color: Colors.red, size: 54),
                                  const SizedBox(height: 16),
                                  Text(
                                    "Connection Error",
                                    style: Apptextstyle.s18wbcB,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    provider.errorMessage!,
                                    style: Apptextstyle.s13wncg,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 24),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.others,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(8)),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 32, vertical: 12),
                                    ),
                                    onPressed: () {
                                      provider.loadQuestionnaire(_userId,
                                          isEditMode: widget.isEditMode);
                                    },
                                    child: const Text("Retry",
                                        style: TextStyle(color: Colors.white)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }

                    final master = provider.masterData;
                    if (master == null || master.questions.isEmpty) {
                      return Center(
                        child: Text("No questions configured.",
                            style: Apptextstyle.s14wncBlack),
                      );
                    }

                    final showPersonalityProfile = widget.isEditMode &&
                        provider.editingAnswers?.personalityLevel != null &&
                        provider.editingAnswers!.personalityLevel!.isNotEmpty;

                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      itemCount: master.questions.length +
                          1 +
                          (showPersonalityProfile ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          // Beautiful Banner Card at the top
                          return Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 32.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(30),
                                      border: Border.all(
                                          color: AppColors.greyshaded100)),
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                      MainAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Column(
                                                crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                                mainAxisAlignment:
                                                MainAxisAlignment.start,
                                                children: [
                                                  Padding(
                                                    padding:
                                                    const EdgeInsets.only(
                                                        left: 8.0),
                                                    child: Text(
                                                      "${provider
                                                          .completedQuestions} of ${provider
                                                          .totalQuestions} Completed",
                                                      style: Apptextstyle
                                                          .s14wncBlack,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  new LinearPercentIndicator(
                                                    // width: size.width,
                                                    lineHeight: 8.0,
                                                    percent: provider
                                                        .completionPercentage,
                                                    backgroundColor:
                                                    Colors.grey,
                                                    progressColor:
                                                    AppColors.others,
                                                    barRadius:
                                                    Radius.circular(10),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            CircularPercentIndicator(
                                              radius: 35.0,
                                              lineWidth: 6.0,
                                              animation: true,
                                              percent:
                                              provider.completionPercentage,
                                              center: new Text(
                                                "${(provider
                                                    .completionPercentage * 100)
                                                    .round()}%",
                                                style: new TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 20.0),
                                              ),
                                              circularStrokeCap:
                                              CircularStrokeCap.round,
                                              progressColor: AppColors.others,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              // SizedBox(height: 32),
                              // Container(
                              //   width: double.infinity,
                              //   margin: const EdgeInsets.only(bottom: 12),
                              //   padding: const EdgeInsets.all(20),
                              //   decoration: BoxDecoration(
                              //     gradient: LinearGradient(
                              //       colors: [
                              //         AppColors.others,
                              //         AppColors.others.withOpacity(0.8)
                              //       ],
                              //       begin: Alignment.topLeft,
                              //       end: Alignment.bottomRight,
                              //     ),
                              //     borderRadius: BorderRadius.circular(16),
                              //     boxShadow: [
                              //       BoxShadow(
                              //         color: AppColors.others.withOpacity(0.3),
                              //         blurRadius: 10,
                              //         offset: const Offset(0, 4),
                              //       )
                              //     ],
                              //   ),
                              //   child: Column(
                              //     children: [
                              //
                              //       Column(
                              //         crossAxisAlignment: CrossAxisAlignment.start,
                              //         children: [
                              //
                              //           const Text(
                              //             "Let's customize your healthspan journey",
                              //             style: TextStyle(
                              //               color: Colors.white,
                              //               fontSize: 20,
                              //               fontWeight: FontWeight.bold,
                              //             ),
                              //           ),
                              //           const SizedBox(height: 8),
                              //           Text(
                              //             widget.isEditMode
                              //                 ? "Review and update your preferences, medical routines, and goals."
                              //                 : "Please answer the questions below to finalize your health customization settings.",
                              //             style: const TextStyle(
                              //               color: Colors.white70,
                              //               fontSize: 13,
                              //               height: 1.4,
                              //             ),
                              //           ),
                              //         ],
                              //       ),
                              //     ],
                              //   ),
                              // ),
                            ],
                          );
                        }
                        if (showPersonalityProfile &&
                            index == master.questions.length + 1) {
                          return Column(
                            children: [
                              _buildComputedPersonalityProfile(
                                provider.editingAnswers!.personalityLevel!,
                              ),

                              // _buildMedicationDetails(
                              //   context,
                              //   provider,
                              // ),
                            ],
                          );
                        }
                        // if (showPersonalityProfile &&
                        //     index == master.questions.length + 1) {
                        //   return _buildComputedPersonalityProfile(
                        //       provider.editingAnswers!.personalityLevel!);
                        // }

                        final question = master.questions[index - 1];

                        return buildExpandableQuestion(
                          context,
                          provider,
                          question,
                          index,
                        );
                      },
                    );
                  },
                ),
              ),
              if (!provider.isLoading &&
                  provider.errorMessage == null &&
                  provider.masterData != null)
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.updatedcolor,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -4),
                      )
                    ],
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: GestureDetector(
                      onTap: provider.isSaving
                          ? null
                          : () async {
                        final success = await provider.submitResponse(
                            _userId,
                            isEditMode: widget.isEditMode);
                        if (success) {
                          // ================= WATCH MEDICATION REMINDER =================

                          try {
                            final jsonStr =
                            await ClingBleService.loadMedsAlarmsFromNative();
                            List<dynamic> list = jsonDecode(jsonStr);

                            // In Edit Mode, clean up any alarms for medications that were removed or had their times updated
                            if (widget.isEditMode &&
                                provider.editingAnswers != null) {
                              for (var initialMed in provider.editingAnswers!.medications) {
                                bool stillExistsWithSameTime =
                                provider.medications.any((m) =>
                                m.hour == initialMed.hour &&
                                    m.minute == initialMed.minute &&
                                    m.isAm == initialMed.isAm &&
                                    m.medicineName == initialMed.medicineName);

                                if (!stillExistsWithSameTime) {
                                  int oldHour24 = initialMed.isAm
                                      ? (initialMed.hour == 12
                                      ? 0
                                      : initialMed.hour)
                                      : (initialMed.hour == 12
                                      ? 12
                                      : initialMed.hour + 12);
                                  list.removeWhere((alarm) =>
                                  alarm["hour"] == oldHour24 &&
                                      alarm["minute"] == initialMed.minute);
                                }
                              }
                            }

                            for (var med in provider.medications) {
                              if (med.days.isEmpty) continue;

                              int hour24 = med.isAm
                                  ? (med.hour == 12 ? 0 : med.hour)
                                  : (med.hour == 12 ? 12 : med.hour + 12);

                              int weekdayBitmask = 0;
                              for (int day in med.days) {
                                weekdayBitmask |= (1 << day);
                              }

                              Map<String, dynamic> newAlarm = {
                                "alarmGroupId": med.alerm_id?.toString() ??
                                    med.id?.toString() ??
                                    "",
                                'hour': hour24,
                                'minute': med.minute,
                                'weekday': weekdayBitmask,
                                'isEnable': true,
                                'medicines': [
                                  {
                                    'id': med.id ?? 0,
                                    'name': med.medicineName,
                                    'dosage': med.dosage,
                                    'remaining': "0",
                                  }
                                ],
                              };

                              int index = list.indexWhere((alarm) =>
                              alarm["hour"] == hour24 &&
                                  alarm["minute"] == med.minute);

                              if (index != -1) {
                                list[index] = newAlarm;
                              } else {
                                list.add(newAlarm);
                              }
                            }

                            print("Reminder count: ${list.length}");
                            print("FINAL WATCH JSON FROM QUESTIONNAIRE");
                            print(const JsonEncoder.withIndent("  ")
                                .convert(list));

                            await ClingBleService.saveMedsAlarmsToNative(
                              jsonEncode(list),
                            );

                            print("✅ Medication reminder synced to watch");

                          } catch (e) {
                            print(
                                "❌ Failed to sync medication reminder to watch: $e");
                          }
                          // ================= END WATCH REMINDER =================

                          _handleNavigationAfterSave();
                        }
                      },
                      child: Container(

                        decoration: BoxDecoration(
                          gradient: AppColors.button,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: provider.isSaving
                            ? Center(
                              child: const CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation(Colors.white)),
                            )
                            : Center(
                          child: Text(
                            widget.isEditMode
                                ? "Save Questionnaire"
                                : "Finish Customization",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // child: ElevatedButton(
                    //   style: ElevatedButton.styleFrom(
                    //     backgroundColor: AppColors.others,
                    //     elevation: 0,
                    //     shape: RoundedRectangleBorder(
                    //       borderRadius: BorderRadius.circular(12),
                    //     ),
                    //   ),
                    //   onPressed: provider.isSaving
                    //       ? null
                    //       : () async {
                    //     final success = await provider.submitResponse(
                    //         _userId,
                    //         isEditMode: widget.isEditMode);
                    //     if (success) {
                    //       // ================= WATCH MEDICATION REMINDER =================
                    //
                    //       try {
                    //         final jsonStr =
                    //             await ClingBleService.loadMedsAlarmsFromNative();
                    //         List<dynamic> list = jsonDecode(jsonStr);
                    //
                    //         // In Edit Mode, clean up any alarms for medications that were removed or had their times updated
                    //         if (widget.isEditMode &&
                    //             provider.editingAnswers != null) {
                    //           for (var initialMed in provider.editingAnswers!.medications) {
                    //             bool stillExistsWithSameTime =
                    //                 provider.medications.any((m) =>
                    //                     m.hour == initialMed.hour &&
                    //                     m.minute == initialMed.minute &&
                    //                     m.isAm == initialMed.isAm &&
                    //                     m.medicineName == initialMed.medicineName);
                    //
                    //             if (!stillExistsWithSameTime) {
                    //               int oldHour24 = initialMed.isAm
                    //                   ? (initialMed.hour == 12
                    //                       ? 0
                    //                       : initialMed.hour)
                    //                   : (initialMed.hour == 12
                    //                       ? 12
                    //                       : initialMed.hour + 12);
                    //               list.removeWhere((alarm) =>
                    //                   alarm["hour"] == oldHour24 &&
                    //                   alarm["minute"] == initialMed.minute);
                    //             }
                    //           }
                    //         }
                    //
                    //         for (var med in provider.medications) {
                    //           if (med.days.isEmpty) continue;
                    //
                    //           int hour24 = med.isAm
                    //               ? (med.hour == 12 ? 0 : med.hour)
                    //               : (med.hour == 12 ? 12 : med.hour + 12);
                    //
                    //           int weekdayBitmask = 0;
                    //           for (int day in med.days) {
                    //             weekdayBitmask |= (1 << day);
                    //           }
                    //
                    //           Map<String, dynamic> newAlarm = {
                    //             "alarmGroupId": med.alerm_id?.toString() ??
                    //                 med.id?.toString() ??
                    //                 "",
                    //             'hour': hour24,
                    //             'minute': med.minute,
                    //             'weekday': weekdayBitmask,
                    //             'isEnable': true,
                    //             'medicines': [
                    //               {
                    //                 'id': med.id ?? 0,
                    //                 'name': med.medicineName,
                    //                 'dosage': med.dosage,
                    //                 'remaining': "0",
                    //               }
                    //             ],
                    //           };
                    //
                    //           int index = list.indexWhere((alarm) =>
                    //               alarm["hour"] == hour24 &&
                    //               alarm["minute"] == med.minute);
                    //
                    //           if (index != -1) {
                    //             list[index] = newAlarm;
                    //           } else {
                    //             list.add(newAlarm);
                    //           }
                    //         }
                    //
                    //         print("Reminder count: ${list.length}");
                    //         print("FINAL WATCH JSON FROM QUESTIONNAIRE");
                    //         print(const JsonEncoder.withIndent("  ")
                    //             .convert(list));
                    //
                    //         await ClingBleService.saveMedsAlarmsToNative(
                    //           jsonEncode(list),
                    //         );
                    //
                    //         print("✅ Medication reminder synced to watch");
                    //
                    //       } catch (e) {
                    //         print(
                    //             "❌ Failed to sync medication reminder to watch: $e");
                    //       }
                    //       // ================= END WATCH REMINDER =================
                    //
                    //       _handleNavigationAfterSave();
                    //     }
                    //   },
                    //   child: provider.isSaving
                    //       ? const CircularProgressIndicator(
                    //       valueColor: AlwaysStoppedAnimation(Colors.white))
                    //       : Text(
                    //     widget.isEditMode
                    //         ? "Save Questionnaire"
                    //         : "Finish Customization",
                    //     style: const TextStyle(
                    //       fontSize: 16,
                    //       fontWeight: FontWeight.bold,
                    //       color: Colors.white,
                    //     ),
                    //   ),
                    // ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildExpandableQuestion(BuildContext context,
      QuestionnaireProvider provider,
      QuestionModel question,
      int index,) {
    final expanded = provider.expandedQuestions.contains(index);

    return Column(
      children: [
        InkWell(
          onTap: () {
            provider.toggleQuestion(index);
          },
          child: Container(
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12))),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      "$index.${question.question}",
                      style: Apptextstyle.s16wbcB,
                    ),
                  ),
                  AnimatedRotation(
                    duration: const Duration(milliseconds: 250),
                    turns: expanded ? .5 : 0,
                    child: const Icon(
                      Icons.keyboard_arrow_down,
                    ),
                  )
                ],
              ),
            ),
          ),
        ),

        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 250),
            opacity: expanded ? 1 : 0,
            child: expanded ? buildQuestionWidget(question) : const SizedBox(),
          ),
        ),
        const SizedBox(height: 16),

        // const Divider(
        //   thickness: 1,
        // ),
      ],
    );
  }

  Widget buildQuestionWidget(QuestionModel question,) {
    switch (question.type) {
      case "single_select":
        return SingleChoiceWidget(
          question: question,
        );

      case "multi_select":
        return MultiChoiceWidget(
          question: question,
        );

      case "text":
        return TextAnswerWidget(
          question: question,
        );

      case "rating":
        return RatingGridWidget(
          question: question,
        );

      case "medication":
        return MedicationWidget(
          question: question,
        );

      default:
        return const SizedBox();
    }
  }

  Widget _buildComputedPersonalityProfile(Map<String, String> levels) {
    const Map<String, String> displayNameMap = {
      'conscientiousness': 'Conscientiousness',
      'neuroticism': 'Neuroticism',
      'agreeableness': 'Agreeableness',
      'extraversion': 'Extraversion',
      'openness': 'Openness',
    };

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8.0, bottom: 24.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFFF1FBF4),
        border: Border.all(color: const Color(0xFFC2EAD0), width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Computed Personality Profile",
            style: TextStyle(
              color: Color(0xFF1E7043),
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: "Inter",
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: levels.entries.map((entry) {
              final key = entry.key.toLowerCase().trim();
              final displayName = displayNameMap[key] ??
                  (key.isNotEmpty
                      ? '${key[0].toUpperCase()}${key.substring(1)}'
                      : '');
              final levelText = entry.value.toUpperCase();

              return Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "$displayName: ",
                      style: const TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        fontFamily: "Inter",
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDF0E6),
                        border: Border.all(color: const Color(0xFFF5C5A3)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        levelText,
                        style: const TextStyle(
                          color: Color(0xFFC05621),
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          letterSpacing: 0.5,
                          fontFamily: "Inter",
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationDetails(BuildContext context,
      QuestionnaireProvider provider,) {
    final medications = provider.medications;

    // Don't show anything if there are no medications
    if (medications.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      // margin: const EdgeInsets.only(
      //   left: 16,
      //   right: 16,
      //   bottom: 24,
      // ),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.medication_outlined,
                color: AppColors.others,
                size: 24,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "Medication Details",
                  style: Apptextstyle.s18wbctitle,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          Text(
            "Medications provided during onboarding",
            style: Apptextstyle.s13wncg,
          ),

          const SizedBox(height: 16),

          ...List.generate(
            medications.length,
                (index) {
              final medication = medications[index];

              return _buildMedicationCard(
                medication,
                index,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationCard(MedicationModel medication,
      int index,) {
    final bool isExpanded =
    _expandedMedicationIndexes.contains(index);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  medication.medicineName,
                  style: Apptextstyle.s16wbcB,
                ),
              ),

              const SizedBox(width: 8),

              InkWell(
                onTap: () {
                  setState(() {
                    if (isExpanded) {
                      _expandedMedicationIndexes.remove(index);
                    } else {
                      _expandedMedicationIndexes.add(index);
                    }
                  });
                },
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isExpanded ? "Show Less" : "Show More",
                        style: Apptextstyle.s13wncg.copyWith(
                          color: AppColors.others,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 2),
                      AnimatedRotation(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        turns: isExpanded ? 0.5 : 0,
                        child: Icon(
                          Icons.keyboard_arrow_down,
                          size: 18,
                          color: AppColors.others,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Animated details
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: isExpanded
                ? Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMedicationInfoRow(
                    "Purpose",
                    medication.purpose,
                  ),

                  _buildMedicationInfoRow(
                    "Dosage",
                    medication.dosage,
                  ),
                  if (medication.days.isNotEmpty)
                    _buildMedicationInfoRow(
                      "Days",
                      _formatMedicationDays(
                        medication.days,
                      ),
                    ),

                  // ==========================================
                  // REMINDER TIME
                  // ==========================================

                  _buildMedicationInfoRow(
                    "Time",
                    medication.times
                    // _formatMedicationTime(
                    //   medication.hour,
                    //   medication.minute,
                    //   medication.isAm,
                    // ),
                  ),
                  // if (medication.weekdays.isNotEmpty)
                  //   _buildMedicationWeekdays(
                  //     medication.weekdays,
                  //   ),
                  //
                  // if (medication.times.trim().isNotEmpty)
                  //   _buildMedicationInfoRow(
                  //     "Time",
                  //     medication.times,
                  //   ),

                  // _buildMedicationInfoRow(
                  //   "Dosage Form",
                  //   medication.dosageForm,
                  // ),

                  // _buildMedicationInfoRow(
                  //   "Frequency",
                  //   medication.frequency,
                  // ),

                  // if (medication.times.trim().isNotEmpty)
                  //   _buildMedicationInfoRow(
                  //     "Time",
                  //     medication.times,
                  //   ),

                  if (medication.startDate
                      .trim()
                      .isNotEmpty)
                    _buildMedicationInfoRow(
                      "Start Date",
                      medication.startDate,
                    ),

                  if (medication
                      .prescribingClinician
                      .trim()
                      .isNotEmpty)
                    _buildMedicationInfoRow(
                      "Prescribing Clinician",
                      medication.prescribingClinician,
                    ),

                  if (medication.instructions
                      .trim()
                      .isNotEmpty) ...[
                    const SizedBox(height: 4),

                    Text(
                      "Instructions",
                      style: Apptextstyle.s13wncg,
                    ),

                    const SizedBox(height: 4),

                    Text(
                      medication.instructions,
                      style: Apptextstyle.s14w500cothers,
                    ),
                  ],
                ],
              ),
            )
                : const SizedBox.shrink(),
          ),


        ],
      ),
    );
  }
  String _formatMedicationDays(Set<int> days) {
    const dayLabels = [
      "S",
      "M",
      "T",
      "W",
      "T",
      "F",
      "S",
    ];

    if (days.isEmpty) {
      return "None";
    }

    // Sort so they always appear Sunday -> Saturday
    final sortedDays = days.toList()..sort();

    return sortedDays
        .where((day) => day >= 0 && day <= 6)
        .map((day) => dayLabels[day])
        .join(", ");
  }

  String _formatMedicationTime(
      int hour,
      int minute,
      bool isAm,
      ) {
    final formattedMinute =
    minute.toString().padLeft(2, '0');

    final period = isAm ? "AM" : "PM";

    return "$hour:$formattedMinute $period";
  }
  Widget _buildMedicationInfoRow(String label,
      String value,) {
    if (value
        .trim()
        .isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 135,
            child: Text(
              label,
              style: Apptextstyle.s13wncg,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Apptextstyle.s14w500cothers,
            ),
          ),
        ],
      ),
    );
  }


}
