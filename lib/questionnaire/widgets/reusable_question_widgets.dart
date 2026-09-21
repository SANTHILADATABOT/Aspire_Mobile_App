import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../View/nudges_screen.dart';
import '../../utils/apptext.dart';
import '../../widgets/time_remainder_picker.dart';
import '../models/questionnaire_master_model.dart';
import '../models/questionnaire_view_model.dart';
import '../provider/questionnaire_provider.dart';
import '../../utils/app_color.dart';
import '../../utils/apptextstyle.dart';

class SingleChoiceWidget extends StatelessWidget {
  final QuestionModel question;

  const SingleChoiceWidget({super.key, required this.question});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuestionnaireProvider>(context);
    final selectedCode = provider.formAnswers[question.field] as String?;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.only(bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12))),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Text(
            //   question.question,
            //   style: Apptextstyle.s16wbcB,
            // ),
            if (question.instruction != null &&
                question.instruction!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                question.instruction!,
                style: Apptextstyle.s13wncg,
              ),
            ],
            const SizedBox(height: 12),
            if (question.options != null)
              Column(
                children: question.options!.map((opt) {
                  final isSelected = selectedCode == opt.code;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isSelected
                            ? AppColors.others
                            : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      color: isSelected
                          ? AppColors.others.withOpacity(0.05)
                          : Colors.white,
                    ),
                    child: RadioListTile<String>(
                      activeColor: AppColors.others,
                      title: Text(
                        opt.title,
                        style: isSelected
                            ? Apptextstyle.s14wbcothers1
                            : Apptextstyle.s14wncBlack,
                      ),
                      value: opt.code,
                      groupValue: selectedCode,
                      onChanged: (val) {
                        if (val != null) {
                          final questionIndex =
                          provider.masterData!.questions.indexOf(question);

                          provider.updateAnswer(
                            question.field,
                            val,
                            questionIndex,
                          );
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class MultiChoiceWidget extends StatelessWidget {
  final QuestionModel question;

  const MultiChoiceWidget({super.key, required this.question});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuestionnaireProvider>(context);
    final selectedCodes =
        List<String>.from(provider.formAnswers[question.field] ?? []);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.only(bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12))),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Text(
            //   question.question,
            //   style: Apptextstyle.s16wbcB,
            // ),
            if (question.instruction != null &&
                question.instruction!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                question.instruction!,
                style: Apptextstyle.s13wncg,
              ),
            ],
            const SizedBox(height: 12),
            if (question.options != null)
              Column(
                children: question.options!.map((opt) {
                  final isSelected = selectedCodes.contains(opt.code);
                  return InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      final questionIndex =
                      provider.masterData!.questions.indexOf(question);

                      provider.toggleBarrier(
                        opt.code,
                        questionIndex,
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            value: isSelected,
                            activeColor: AppColors.others,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            visualDensity: const VisualDensity(
                              horizontal: -4,
                              vertical: -4,
                            ),
                            onChanged: (_) {
                              final questionIndex =
                              provider.masterData!.questions.indexOf(question);

                              provider.toggleBarrier(
                                opt.code,
                                questionIndex,
                              );
                            },
                          ),

                          const SizedBox(width: 8),

                          Expanded(
                            child: Text(
                              opt.title,
                              style: isSelected
                                  ? Apptextstyle.s16wbcothers1
                                  : Apptextstyle.s16wncBlack,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class TextAnswerWidget extends StatefulWidget {
  final QuestionModel question;

  const TextAnswerWidget({super.key, required this.question});

  @override
  State<TextAnswerWidget> createState() => _TextAnswerWidgetState();
}

class _TextAnswerWidgetState extends State<TextAnswerWidget> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<QuestionnaireProvider>(context, listen: false);
    final currentVal =
        provider.formAnswers[widget.question.field]?.toString() ?? "";
    _controller = TextEditingController(text: currentVal);
  }

  @override
  void didUpdateWidget(covariant TextAnswerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final provider = Provider.of<QuestionnaireProvider>(context, listen: false);
    final currentVal =
        provider.formAnswers[widget.question.field]?.toString() ?? "";
    if (_controller.text != currentVal) {
      _controller.text = currentVal;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuestionnaireProvider>(context);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.only(bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12))),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Text(
            //   widget.question.question,
            //   style: Apptextstyle.s16wbcB,
            // ),
            if (widget.question.instruction != null &&
                widget.question.instruction!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                widget.question.instruction!,
                style: Apptextstyle.s13wncg,
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText:
                    widget.question.placeholder ?? "Type your response here...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade400),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide:
                      const BorderSide(color: AppColors.others, width: 2),
                ),
              ),
              maxLines: 3,
              style: Apptextstyle.s14wncBlack,
              onChanged: (val) {
                final questionIndex =
                provider.masterData!.questions.indexOf(widget.question);

                provider.updateAnswer(
                  widget.question.field,
                  val,
                  questionIndex,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class RatingGridWidget extends StatelessWidget {
  final QuestionModel question;

  const RatingGridWidget({super.key, required this.question});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuestionnaireProvider>(context);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.only(bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12))),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Text(
            //   question.question,
            //   style: Apptextstyle.s16wbcB,
            // ),
            if (question.instruction != null &&
                question.instruction!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
               "Rate how well each statement describes you.",
                style: Apptextstyle.s13wncg,
              ),
              SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  style: Apptextstyle.s13wncg,
                  children: [
                    TextSpan(
                      text: '1',
                      style: Apptextstyle.s13wncg.copyWith(fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                    const TextSpan(text: ' = Strongly Disagree, '),

                    TextSpan(
                      text: '2',
                      style: Apptextstyle.s13wncg.copyWith(fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                    const TextSpan(text: ' = Disagree, '),

                    TextSpan(
                      text: '3',
                      style: Apptextstyle.s13wncg.copyWith(fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                    const TextSpan(text: ' = Neutral,\n'),

                    TextSpan(
                      text: '4',
                      style: Apptextstyle.s13wncg.copyWith(fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                    const TextSpan(text: ' = Agree, '),

                    TextSpan(
                      text: '5',
                      style: Apptextstyle.s13wncg.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const TextSpan(text: ' = Strongly Agree'),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (question.questions != null)
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: question.questions!.length,
                separatorBuilder: (context, index) => const Divider(height: 24),
                itemBuilder: (context, idx) {
                  final item = question.questions![idx];
                  final selectedValue =
                      provider.formAnswers[item.code.toLowerCase()] as int? ??
                          0;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: parseColor(item.containercolor),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: parseColor(item.textcolor),
                              ),
                            ),
                            child: Text(
                              item.trait,
                              style: TextStyle(
                                color: parseColor(item.textcolor),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              item.question,
                              style: Apptextstyle.s14w500cothers,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(5, (optionIndex) {
                          final rateVal = optionIndex + 1;
                          final isSelected = selectedValue == rateVal;

                          return GestureDetector(
                            onTap: () {
                              final questionIndex =
                              provider.masterData!.questions.indexOf(question);

                              provider.updateAnswer(
                                item.code.toLowerCase(),
                                rateVal,
                                questionIndex,
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected
                                    ? AppColors.others
                                    : Colors.grey.shade100,
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.others
                                      : Colors.grey.shade300,
                                  width: 1,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                rateVal.toString(),
                                style: TextStyle(
                                  fontFamily: "Inter",
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.black87,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Strongly Disagree",
                                style: Apptextstyle.s13wncg
                                    .copyWith(fontSize: 10)),
                            Text("Strongly Agree",
                                style: Apptextstyle.s13wncg
                                    .copyWith(fontSize: 10)),
                          ],
                        ),
                      )
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
  Color parseColor(String color) {
    return Color(int.parse(color.replaceFirst('0x', ''), radix: 16));
  }
}

class MedicationWidget extends StatelessWidget {
  final QuestionModel question;

  const MedicationWidget({super.key, required this.question});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuestionnaireProvider>(context);
    final medications = provider.medications;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.only(bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12))),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Text(
                      //   question.question,
                      //   style: Apptextstyle.s16wbcB,
                      // ),
                      if (question.instruction != null &&
                          question.instruction!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          question.instruction!,
                          style: Apptextstyle.s13wncg,
                        ),
                      ],
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.others,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () {
                    _showAppMedicationDialog(
                        context, provider, question, null, -1);
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text("Add"),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (medications.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  border: Border.all(
                      color: Colors.grey.shade300, style: BorderStyle.solid),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  "No medications added yet. Tap 'Add' if you take any.",
                  style: Apptextstyle.s13wncg,
                  textAlign: TextAlign.center,
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: medications.length,
                itemBuilder: (context, index) {
                  final med = medications[index];

                  return Card(
                    elevation: 0,
                    color: Colors.grey.shade50,
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: Colors.grey.shade200,
                      ),
                    ),
                    child: ListTile(
                      title: Text(
                        med.medicineName,
                        style: Apptextstyle.s14wbcothers1,
                      ),

                      subtitle: Text(
                        "${med.dosage} \n"
                            "Days: ${med.days.isNotEmpty ? _formatMedicationDays(med.days) : 'None'}\n"
                            "Time: ${med.times}\n"
                            "Started: ${med.startDate}",
                        style: Apptextstyle.s13wncg.copyWith(
                          height: 1.3,
                        ),
                      ),

                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          // EDIT
                          IconButton(
                            icon: Image.asset(
                              "assets/gif/edit_icon.png",
                              color: const Color(0xff757575),
                              height: 15,
                              width: 15,
                            ),
                            onPressed: () {
                              _showAppMedicationDialog(
                                context,
                                provider,
                                question,
                                med,
                                index,
                              );
                            },
                          ),

                          // DELETE
                          IconButton(
                            icon: Image.asset(
                              "assets/gif/bin_icon.png",
                              height: 15,
                              width: 15,
                            ),
                            onPressed: () {
                              provider.removeMedication(index);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Apptextstyle.s18wbctitle,
    );
  }
  void _showAppMedicationDialog(
      BuildContext context,
      QuestionnaireProvider provider,
      QuestionModel q,
      MedicationModel? existingMed,
      int index,
      )
  {
    final formKey = GlobalKey<FormState>();

    // ============================================================
    // CONTROLLERS
    // ============================================================

    final nameCtrl = TextEditingController(
      text: existingMed?.medicineName ?? "",
    );

    final purposeCtrl = TextEditingController(
      text: existingMed?.purpose ?? "",
    );

    final dosageCtrl = TextEditingController(
      text: existingMed?.dosage ?? "",
    );

    final timesCtrl = TextEditingController(
      text: existingMed?.times ?? "",
    );

    final instrCtrl = TextEditingController(
      text: existingMed?.instructions ?? "",
    );

    final dateCtrl = TextEditingController(
      text: existingMed?.startDate ?? "",
    );

    final clinicianCtrl = TextEditingController(
      text: existingMed?.prescribingClinician ?? "",
    );

    // ============================================================
    // DROPDOWN VALUES
    // ============================================================

    String? selectedDosageForm =
        existingMed?.dosageForm;

    String? selectedFrequency =
        existingMed?.frequency;

    // ============================================================
    // WEEKDAY + TIME
    // ============================================================

    Set<int> selectedDays =
        existingMed?.days ?? <int>{};

    int selectedHour =
        existingMed?.hour ?? 8;

    int selectedMinute =
        existingMed?.minute ?? 0;

    bool selectedIsAm =
        existingMed?.isAm ?? true;

    // ============================================================
    // DEFAULT DOSAGE FORMS
    // ============================================================

    final defaultDosageForms = q.dosageForms ??
        [
          OptionModel(
            code: "TAB",
            title: "Tablet",
          ),
          OptionModel(
            code: "CAP",
            title: "Capsule",
          ),
          OptionModel(
            code: "LIQ",
            title: "Liquid",
          ),
          OptionModel(
            code: "INJ",
            title: "Injection",
          ),
        ];

    // ============================================================
    // DEFAULT FREQUENCIES
    // ============================================================

    final defaultFrequencies = q.frequencyOptions ??
        [
          OptionModel(
            code: "QD",
            title: "Once Daily",
          ),
          OptionModel(
            code: "BID",
            title: "Twice Daily",
          ),
          OptionModel(
            code: "TID",
            title: "Three Times Daily",
          ),
          OptionModel(
            code: "PRN",
            title: "As Needed",
          ),
        ];

    // ============================================================
    // DEFAULT VALUES FOR NEW MEDICATION
    // ============================================================

    if (existingMed == null) {
      if (defaultDosageForms.isNotEmpty) {
        selectedDosageForm =
            defaultDosageForms.first.title;
      }

      if (defaultFrequencies.isNotEmpty) {
        selectedFrequency =
            defaultFrequencies.first.title;
      }

      dateCtrl.text =
          DateFormat('yyyy-MM-dd')
              .format(DateTime.now());

      selectedDays = <int>{};

      selectedHour = 8;
      selectedMinute = 0;
      selectedIsAm = true;
    }
    bool daysError = false;
    // ============================================================
    // SHOW DIALOG
    // ============================================================

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (
              context,
              setDialogState,
              ) {
            return AlertDialog(
              backgroundColor: Colors.white,

              shape: RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(16),
              ),

              // ==================================================
              // TITLE
              // ==================================================

              // title: Text(
              //   existingMed == null
              //       ? "Add Medication"
              //       : "Edit Medication",
              //   style:
              //   Apptextstyle.s18wbctitle,
              // ),

              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      existingMed == null
                          ? "Add Medication"
                          : "Edit Medication",
                      style: Apptextstyle.s18wbctitle,
                    ),
                  ),

                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(
                      Icons.close,
                      size: 24,
                      color: AppColors.greytext,
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),


              // ==================================================
              // CONTENT
              // ==================================================

              content: SizedBox(
                width:
                MediaQuery.of(context)
                    .size
                    .width *
                    0.9,

                child: Form(
                  key: formKey,

                  child:
                  SingleChildScrollView(
                    child: Column(
                      mainAxisSize:
                      MainAxisSize.min,

                      crossAxisAlignment:
                      CrossAxisAlignment.start,

                      children: [

                        // ==========================================
                        // MEDICINE NAME
                        // ==========================================

                        TextFormField(
                          controller: nameCtrl,

                          decoration:
                          buildInputDecoration(
                            label:
                            "Medicine Name",
                            hint:
                            "e.g. Lisinopril",
                          ),

                          validator: (value) {
                            if (value == null ||
                                value
                                    .trim()
                                    .isEmpty) {
                              return "Required";
                            }

                            return null;
                          },
                        ),

                        const SizedBox(
                          height: 8,
                        ),

                        // ==========================================
                        // PURPOSE
                        // ==========================================

                        TextFormField(
                          controller:
                          purposeCtrl,

                          decoration:
                          buildInputDecoration(
                            label: "Purpose",
                            hint:
                            "e.g. Blood Pressure Control",
                          ),

                          // validator: (value) {
                          //   if (value == null ||
                          //       value
                          //           .trim()
                          //           .isEmpty) {
                          //     return "Required";
                          //   }
                          //
                          //   return null;
                          // },
                        ),

                        const SizedBox(
                          height: 8,
                        ),

                        // ==========================================
                        // DOSAGE + DOSAGE FORM
                        // ==========================================
                        TextFormField(
                          controller:
                          dosageCtrl,

                          decoration:
                          buildInputDecoration(
                            label:
                            "Dosage",
                            hint:
                            "10",
                          ),

                          validator:
                              (value) {
                            if (value ==
                                null ||
                                value
                                    .trim()
                                    .isEmpty) {
                              return "Required";
                            }

                            return null;
                          },
                        ),


                        const SizedBox(
                          height: 8,
                        ),

                        // ==========================================
                        // WEEKDAYS
                        // ==========================================

                        _buildSectionTitle(
                          AppText.weekdays,
                        ),

                        const SizedBox(
                          height: 8,
                        ),



                        WeekdaysSelector1(
                          selectedDays: selectedDays,
                          onChanged: (Set<int> days) {
                            setDialogState(() {
                              selectedDays = days;
                              daysError = false;
                            });
                          },
                        ),

                        if (daysError)
                          const Padding(
                            padding: EdgeInsets.only(top: 6),
                            child: Text(
                              "Please select at least one reminder day.",
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        const SizedBox(
                          height: 8,
                        ),


                        TextFormField(
                          controller: timesCtrl,

                          readOnly: true,

                          decoration: buildInputDecoration(
                            label: "Time",
                            hint: "Select time",
                            suffixIcon: const Icon(
                              Icons.access_time,
                            ),
                          ),

                          onTap: () {
                            // Temporary values.
                            // These will only be applied when user presses OK.
                            int tempHour = selectedHour;
                            int tempMinute = selectedMinute;
                            bool tempIsAm = selectedIsAm;

                            showDialog(
                              context: context,
                              barrierDismissible: false,

                              builder: (timeDialogContext) {
                                return StatefulBuilder(
                                  builder: (
                                      timeDialogContext,
                                      setTimeDialogState,
                                      ) {
                                    // return AlertDialog(
                                    //   backgroundColor: Colors.white,
                                    //   // Reduce the horizontal space around the dialog
                                    //
                                    //   shape: RoundedRectangleBorder(
                                    //     borderRadius: BorderRadius.circular(16),
                                    //   ),
                                    //
                                    //   title: const Text(
                                    //     "Select Time",
                                    //     style: TextStyle(
                                    //       fontSize: 18,
                                    //       fontWeight: FontWeight.bold,
                                    //     ),
                                    //   ),
                                    //
                                    //   content: TimeToRemindPicker(
                                    //     initialHour: tempHour,
                                    //     initialMinute: tempMinute,
                                    //     initialIsAm: tempIsAm,
                                    //
                                    //     onChanged: (h, m, am) {
                                    //       // Only update temporary values.
                                    //       // Do NOT update selectedHour etc. yet.
                                    //       setTimeDialogState(() {
                                    //         tempHour = h;
                                    //         tempMinute = m;
                                    //         tempIsAm = am;
                                    //       });
                                    //     },
                                    //   ),
                                    //
                                    //   actions: [
                                    //     // ==========================================
                                    //     // CANCEL
                                    //     // ==========================================
                                    //
                                    //     TextButton(
                                    //       onPressed: () {
                                    //         // Simply close the time dialog.
                                    //         // Original time remains unchanged.
                                    //         Navigator.of(
                                    //           timeDialogContext,
                                    //         ).pop();
                                    //       },
                                    //
                                    //       child: const Text(
                                    //         "Cancel",
                                    //       ),
                                    //     ),
                                    //
                                    //     // ==========================================
                                    //     // OK
                                    //     // ==========================================
                                    //     ElevatedButton(
                                    //       style: ElevatedButton.styleFrom(
                                    //         backgroundColor: AppColors.others,
                                    //         foregroundColor: Colors.white,
                                    //         shape: RoundedRectangleBorder(
                                    //           borderRadius: BorderRadius.circular(10),
                                    //         ),
                                    //       ),
                                    //
                                    //       onPressed: () {
                                    //         setDialogState(() {
                                    //           selectedHour = tempHour;
                                    //           selectedMinute = tempMinute;
                                    //           selectedIsAm = tempIsAm;
                                    //
                                    //           final period = tempIsAm ? 'AM' : 'PM';
                                    //
                                    //           timesCtrl.text =
                                    //           '${tempHour.toString().padLeft(2, '0')}:'
                                    //               '${tempMinute.toString().padLeft(2, '0')} '
                                    //               '$period';
                                    //         });
                                    //
                                    //         // Close only the Time dialog.
                                    //         Navigator.of(timeDialogContext).pop();
                                    //       },
                                    //
                                    //       child: const Text(
                                    //         "OK",
                                    //         style: TextStyle(
                                    //           color: Colors.white,
                                    //           fontWeight: FontWeight.bold,
                                    //         ),
                                    //       ),
                                    //     ),
                                    //     // ElevatedButton(
                                    //     //   onPressed: () {
                                    //     //     // Convert selected time to 24-hour format.
                                    //     //     final hour24 = tempIsAm
                                    //     //         ? (tempHour == 12
                                    //     //         ? 0
                                    //     //         : tempHour)
                                    //     //         : (tempHour == 12
                                    //     //         ? 12
                                    //     //         : tempHour + 12);
                                    //     //
                                    //     //     // NOW save the temporary values.
                                    //     //     setDialogState(() {
                                    //     //       selectedHour = tempHour;
                                    //     //       selectedMinute = tempMinute;
                                    //     //       selectedIsAm = tempIsAm;
                                    //     //     });
                                    //     //
                                    //     //     // Update displayed time.
                                    //     //     setDialogState(() {
                                    //     //       final period = tempIsAm ? 'AM' : 'PM';
                                    //     //
                                    //     //       timesCtrl.text =
                                    //     //       '${tempHour.toString().padLeft(2, '0')}:'
                                    //     //           '${tempMinute.toString().padLeft(2, '0')} '
                                    //     //           '$period';
                                    //     //       // timesCtrl.text =
                                    //     //       // '${hour24.toString().padLeft(2, '0')}:'
                                    //     //       //     '${tempMinute.toString().padLeft(2, '0')}';
                                    //     //     });
                                    //     //
                                    //     //     // Close only the Time dialog.
                                    //     //     Navigator.of(
                                    //     //       timeDialogContext,
                                    //     //     ).pop();
                                    //     //   },
                                    //     //
                                    //     //   child: const Text(
                                    //     //     "OK",
                                    //     //   ),
                                    //     // ),
                                    //   ],
                                    // );
                                    return AlertDialog(
                                      backgroundColor: Colors.white,




                                      // Reduce distance from screen edges
                                      insetPadding: const EdgeInsets.symmetric(
                                        horizontal: 40,
                                        vertical: 24,
                                      ),

                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),

                                      // Reduce title padding
                                      titlePadding: const EdgeInsets.fromLTRB(
                                        20,
                                        12,
                                        20,
                                        4,
                                      ),

                                      title: const Text(
                                        "Select Time",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      // Reduce content padding
                                      contentPadding: const EdgeInsets.fromLTRB(
                                        10,
                                        4,
                                        10,
                                        0,
                                      ),

                                      content: TimeToRemindPicker(
                                        initialHour: tempHour,
                                        initialMinute: tempMinute,
                                        initialIsAm: tempIsAm,

                                        onChanged: (h, m, am) {
                                          setTimeDialogState(() {
                                            tempHour = h;
                                            tempMinute = m;
                                            tempIsAm = am;
                                          });
                                        },
                                      ),

                                      // Reduce action area height
                                      actionsPadding: const EdgeInsets.fromLTRB(
                                        16,
                                        0,
                                        16,
                                        10,
                                      ),

                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.of(
                                              timeDialogContext,
                                            ).pop();
                                          },
                                          child: const Text(
                                            "Cancel",
                                          ),
                                        ),

                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.others,
                                            foregroundColor: Colors.white,
                                            minimumSize: const Size(
                                              70,
                                              40,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 16,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                          ),

                                          onPressed: () {
                                            setDialogState(() {
                                              selectedHour = tempHour;
                                              selectedMinute = tempMinute;
                                              selectedIsAm = tempIsAm;

                                              final period =
                                              tempIsAm ? 'AM' : 'PM';

                                              timesCtrl.text =
                                              '${tempHour.toString().padLeft(2, '0')}:'
                                                  '${tempMinute.toString().padLeft(2, '0')} '
                                                  '$period';
                                            });

                                            Navigator.of(
                                              timeDialogContext,
                                            ).pop();
                                          },

                                          child: const Text(
                                            "OK",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                            );
                          },

                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return "Required";
                            }

                            return null;
                          },
                        ),


                        const SizedBox(
                          height:8,
                        ),

                        // ==========================================
                        // INSTRUCTIONS
                        // ==========================================

                        TextFormField(
                          controller:
                          instrCtrl,

                          decoration:
                          buildInputDecoration(
                            label:
                            "Instructions",

                            hint:
                            "Take with water. Monitor Blood Pressure Regularly",
                          ),
                        ),

                        const SizedBox(
                          height: 8,
                        ),

                        // ==========================================
                        // START DATE
                        // ==========================================

                        TextFormField(
                          controller:
                          dateCtrl,

                          decoration:
                          buildInputDecoration(
                            label:
                            "Start Date",

                            hint:
                            "MMM-dd-yyyy",

                            suffixIcon:
                            const Icon(
                              Icons
                                  .calendar_today,
                            ),
                          ),

                          readOnly: true,

                          onTap:
                              () async {
                            final pickedDate =
                            await showDatePicker(
                              context:
                              context,

                              initialDate:
                              DateTime.now(),

                              firstDate:
                              DateTime(
                                2000,
                              ),

                              lastDate:
                              DateTime(
                                2100,
                              ),
                            );

                            if (pickedDate !=
                                null) {
                              setDialogState(
                                    () {
                                  dateCtrl
                                      .text =
                                      DateFormat(
                                        'MMM-dd-yyyy',
                                      ).format(
                                        pickedDate,
                                      );
                                },
                              );
                            }
                          },
                        ),

                        const SizedBox(
                          height: 8,
                        ),

                        // ==========================================
                        // PRESCRIBING CLINICIAN
                        // ==========================================

                        TextFormField(
                          controller:
                          clinicianCtrl,

                          decoration:
                          buildInputDecoration(
                            label:
                            "Prescribing Clinician",

                            hint:
                            "Dr. John Smith",
                          ),
                          //
                          // validator:
                          //     (value) {
                          //   if (value == null ||
                          //       value
                          //           .trim()
                          //           .isEmpty) {
                          //     return "Required";
                          //   }
                          //
                          //   return null;
                          // },
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ====================================================
              // ACTIONS
              // ====================================================

              actions: [

                SizedBox(
                  width: double.infinity,
                  height: 50,

                  child:
                  ElevatedButton(
                    style:
                    ElevatedButton.styleFrom(
                      backgroundColor:
                      AppColors.others,

                      shape:
                      RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(
                          14,
                        ),
                      ),
                    ),

                    // ============================================
                    // SAVE
                    // ============================================

                    onPressed: () {

                      if (!formKey
                          .currentState!
                          .validate()) {
                        return;
                      }
                      if (selectedDays.isEmpty) {
                        setDialogState(() {
                          daysError = true;
                        });
                        return;
                      }

                      final med =
                      MedicationModel(
                        id: existingMed?.id,
                        alerm_id: existingMed?.alerm_id,
                        medicineName:
                        nameCtrl.text
                            .trim(),

                        purpose:
                        purposeCtrl.text
                            .trim(),

                        dosage:
                        dosageCtrl.text
                            .trim(),

                        dosageForm:
                        selectedDosageForm ??
                            "",

                        frequency:
                        selectedFrequency ??
                            "",

                        times:
                        timesCtrl.text
                            .trim(),

                        // REMINDER DAYS
                        days:
                        selectedDays,

                        // REMINDER TIME
                        hour:
                        selectedHour,

                        minute:
                        selectedMinute,

                        isAm:
                        selectedIsAm,

                        instructions:
                        instrCtrl.text
                            .trim(),

                        startDate:
                        dateCtrl.text
                            .trim(),

                        prescribingClinician:
                        clinicianCtrl.text
                            .trim(),
                      );

                      // ==========================================
                      // ADD / UPDATE
                      // ==========================================

                      if (existingMed ==
                          null) {

                        provider
                            .addMedication(
                          med,
                        );

                      } else {

                        final questionIndex =
                        provider
                            .masterData!
                            .questions
                            .indexOf(q);

                        provider
                            .updateMedication(
                          index,
                          med,
                          questionIndex,
                        );
                      }

                      // ==========================================
                      // CLOSE DIALOG
                      // ==========================================

                      Navigator.of(
                        context,
                      ).pop();
                    },

                    child: const Text(
                      "Save Medication",
                      style:
                      TextStyle(
                        fontSize: 16,
                        fontWeight:
                        FontWeight.bold,
                        color:
                        Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }


  InputDecoration buildInputDecoration({
    required String label,
    String? hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: Colors.grey.shade50,

      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.others,
          width: 2,
        ),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 2,
        ),
      ),

      suffixIcon: suffixIcon,

      labelStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),

      hintStyle: TextStyle(
        color: Colors.grey.shade500,
      ),
    );
  }
  String _formatMedicationDays(Set<int> days) {
    const dayLabels = [
      "S", // 0 Sunday
      "M", // 1 Monday
      "T", // 2 Tuesday
      "W", // 3 Wednesday
      "T", // 4 Thursday
      "F", // 5 Friday
      "S", // 6 Saturday
    ];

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
}
class WeekdaysSelector1 extends StatelessWidget {
  final Set<int> selectedDays;
  final ValueChanged<Set<int>> onChanged;

  const WeekdaysSelector1({
    Key? key,
    required this.selectedDays,
    required this.onChanged,
  }) : super(key: key);

  static const List<String> _dayLabels = [
    "S",
    "M",
    "T",
    "W",
    "T",
    "F",
    "S",
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(
        7,
            (index) => _buildDayItem(index),
      ),
    );
  }

  Widget _buildDayItem(int index) {
    final bool isSelected =
    selectedDays.contains(index);

    return GestureDetector(
      onTap: () {
        final newSelected =
        Set<int>.from(selectedDays);

        if (isSelected) {
          newSelected.remove(index);
        } else {
          newSelected.add(index);
        }

        onChanged(newSelected);
      },
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.d_appbar
              : Colors.white,
          shape: BoxShape.circle,
          border: isSelected
              ? null
              : Border.all(
            color:
            const Color(0xFFE2E8F0),
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: AppColors.d_appbar
                  .withOpacity(0.3),
              blurRadius: 6,
              offset:
              const Offset(0, 3),
            ),
          ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          _dayLabels[index],
          style: Apptextstyle
              .s14wbcothers1
              .copyWith(
            color: isSelected
                ? Colors.white
                : const Color(0xFF94A3B8),
          ),
        ),
      ),
    );
  }
}