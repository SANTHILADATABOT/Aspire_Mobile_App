import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/utils/appimages.dart';
import 'package:azpire_new/utils/apptext.dart';
import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:azpire_new/widgets/custom_button/My_Button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import '../cling_ble_service.dart';

class BpCalibrationScreen extends StatefulWidget {
  const BpCalibrationScreen({super.key});

  @override
  State<BpCalibrationScreen> createState() => _BpCalibrationScreenState();
}

class _BpCalibrationScreenState extends State<BpCalibrationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isCalibrating = false;

  final TextEditingController _systolicController = TextEditingController();

  final TextEditingController _diastolicController = TextEditingController();

  final TextEditingController _pulseController = TextEditingController();

  // ------------------------------------------------------------
  // BP LIMITS
  // Change these according to your device/SDK requirements.
  // ------------------------------------------------------------

  static const int minSystolic = 70;
  static const int maxSystolic = 250;

  static const int minDiastolic = 40;
  static const int maxDiastolic = 150;

  // Optional pulse range
  static const int minPulse = 30;
  static const int maxPulse = 220;

  @override
  void dispose() {
    _systolicController.dispose();
    _diastolicController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // SYSTOLIC VALIDATION
  // ------------------------------------------------------------

  String? _validateSystolic(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }

    final int? systolic = int.tryParse(value);

    if (systolic == null) {
      return 'Invalid';
    }

    if (systolic < minSystolic || systolic > maxSystolic) {
      return '$minSystolic-$maxSystolic';
    }

    // Check relationship with diastolic
    final int? diastolic = int.tryParse(_diastolicController.text);

    if (diastolic != null && systolic <= diastolic) {
      return 'Must be > DIA';
    }

    return null;
  }

  // ------------------------------------------------------------
  // DIASTOLIC VALIDATION
  // ------------------------------------------------------------

  String? _validateDiastolic(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }

    final int? diastolic = int.tryParse(value);

    if (diastolic == null) {
      return 'Invalid';
    }

    if (diastolic < minDiastolic || diastolic > maxDiastolic) {
      return '$minDiastolic-$maxDiastolic';
    }

    // Check relationship with systolic
    final int? systolic = int.tryParse(_systolicController.text);

    if (systolic != null && systolic <= diastolic) {
      return 'Must be < SYS';
    }

    return null;
  }

  // ------------------------------------------------------------
  // PULSE VALIDATION
  // ------------------------------------------------------------

  String? _validatePulse(String? value) {
    // Optional field
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final int? pulse = int.tryParse(value);

    if (pulse == null) {
      return 'Invalid';
    }

    if (pulse < minPulse || pulse > maxPulse) {
      return '$minPulse-$maxPulse';
    }

    return null;
  }

  // ------------------------------------------------------------
  // CALIBRATE
  // ------------------------------------------------------------

  void _calibrate() {
    FocusManager.instance.primaryFocus?.unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final int systolic = int.parse(_systolicController.text);

    final int diastolic = int.parse(_diastolicController.text);

    final int? pulse = _pulseController.text.trim().isEmpty
        ? null
        : int.parse(_pulseController.text);

    // ----------------------------------------------------------
    // IMPORTANT:
    // Call your wearable/device calibration method here.
    //
    // Example:
    //
    // ClingBLEModel.sendBPCMessage(
    //   systolic,
    //   lowPressure: diastolic,
    // );
    //
    // ----------------------------------------------------------

    debugPrint('Systolic: $systolic');
    debugPrint('Diastolic: $diastolic');
    debugPrint('Pulse: $pulse');

    _showSuccessDialog(
      systolic: systolic,
      diastolic: diastolic,
      pulse: pulse,
    );
  }

  // ------------------------------------------------------------
  // SUCCESS DIALOG
  // ------------------------------------------------------------

  void _showSuccessDialog({
    required int systolic,
    required int diastolic,
    int? pulse,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.updatedcolor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          title: const Text(
            'Confirm Calibration',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.White,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Please make sure the values match '
                'your reference BP monitor.',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.White,
                ),
              ),
              SizedBox(height: 20.h),
              Row(
                children: [
                  Expanded(
                    child: _dialogValue(
                      title: 'SYS',
                      value: systolic.toString(),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _dialogValue(
                      title: 'DIA',
                      value: diastolic.toString(),
                    ),
                  ),
                ],
              ),
              if (pulse != null) ...[
                SizedBox(height: 12.h),
                _dialogPulseValue(pulse),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.White),
              ),
            ),
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                _performCalibration(systolic, diastolic);
              },
              child: Container(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(4),gradient: AppColors.button),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text('Confirm',style: Apptextstyle.s12wbcb.copyWith(color: AppColors.White),),
                ),
              ),
            ),
            // ElevatedButton(
            //   style: ElevatedButton.styleFrom(
            //     shape: RoundedRectangleBorder(
            //       borderRadius: BorderRadius.circular(10.r),
            //     )
            //   ),
            //   onPressed: () {
            //     Navigator.pop(context);
            //     _performCalibration(systolic, diastolic);
            //   },
            //   child:  Text('Confirm',style: Apptextstyle.s12wbcb),
            // ),
          ],
        );
      },
    );
  }

  Future<void> _performCalibration(int systolic, int diastolic) async {
    setState(() {
      _isCalibrating = true;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return WillPopScope(
          onWillPop: () async => false,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.r),
            ),
            content: Row(
              children: [
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                ),
                SizedBox(width: 20.w),
                const Expanded(
                  child: Text(
                    'Calibrating blood pressure...',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    try {
      final connectionState = await ClingBleService.getConnectionState();
      if (connectionState != 3) {
        if (mounted) Navigator.pop(context);

        _showFinishedDialog(
          title: 'Not Connected',
          message: 'Watch is disconnected. Please connect the watch first.',
          isSuccess: false,
        );
        return;
      }

      final result =
          await ClingBleService.calibrateBloodPressure(systolic, diastolic);
      print("bp_result:$result");

      if (mounted) Navigator.pop(context);

      if (result['success'] == true) {
        _showFinishedDialog(
          title: 'Calibration Succeeded',
          message:
              'Your blood pressure calibration values have been synchronized with your wearable device successfully.',
          isSuccess: true,
        );
      } else {
        final message =
            result['message'] ?? 'An error occurred during calibration.';
        _showFinishedDialog(
          title: 'Calibration Failed',
          message: message,
          isSuccess: false,
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);

      _showFinishedDialog(
        title: 'Calibration Error',
        message: 'An unexpected error occurred: $e',
        isSuccess: false,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCalibrating = false;
        });
      }
    }
  }

  void _showFinishedDialog({
    required String title,
    required String message,
    required bool isSuccess,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.updatedcolor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          title: Row(
            children: [
              Icon(
                isSuccess ? Icons.check_circle_rounded : Icons.error_rounded,
                color: isSuccess ? Colors.white : Colors.white,
                size: 28.sp,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.White,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            message,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.white,
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                if (isSuccess) {
                  Navigator.pop(
                      context); // Go back to the dashboard/previous screen
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isSuccess ? Colors.green : Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Widget _dialogValue({
    required String title,
    required String value,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: 12.h,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6F8),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            'mmHg',
            style: TextStyle(
              fontSize: 11.sp,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _dialogPulseValue(int pulse) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6F8),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.favorite_rounded,
            color: Colors.red.shade400,
            size: 20.sp,
          ),
          SizedBox(width: 10.w),
          Text(
            '$pulse bpm',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColors.updatedcolor,
      appBar: AppBar(
        backgroundColor: AppColors.updatedcolor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Blood Pressure Calibration',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.White,
          ),
        ),
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back_ios,color: AppColors.White,),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    20.w,
                    20.h,
                    20.w,
                    20.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ------------------------------------------------
                      // TITLE
                      // ------------------------------------------------

                      // Text(
                      //   'Blood Pressure',
                      //   style: TextStyle(
                      //     fontSize: 19.sp,
                      //     fontWeight: FontWeight.w600,
                      //     color: const Color(0xFF454A52),
                      //   ),
                      // ),

                      SizedBox(height: 8.h),

                      Text(
                        'Enter the values from your '
                        'blood pressure monitor reading.',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.white,
                          height: 1.4,
                        ),
                      ),

                      SizedBox(height: 18.h),

                      // ------------------------------------------------
                      // BP INPUTS
                      // ------------------------------------------------

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: _buildBpInput(
                              controller: _systolicController,
                              label: 'SYSTOLIC',
                              shortLabel: 'SYS',
                              hint: '120',
                              validator: _validateSystolic,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                            ),
                            child: Text(
                              '/',
                              style: TextStyle(
                                fontSize: 28.sp,
                                fontWeight: FontWeight.w900,
                                color: AppColors.White,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _buildBpInput(
                              controller: _diastolicController,
                              label: 'DIASTOLIC',
                              shortLabel: 'DIA',
                              hint: '80',
                              validator: _validateDiastolic,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 12.h),

                      // ------------------------------------------------
                      // EXAMPLE
                      // ------------------------------------------------

                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 11.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.White,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: const Color(0xFFD7E9FF),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 18.sp,
                              color: AppColors.updatedcolor,
                            ),
                            SizedBox(width: 9.w),
                            Expanded(
                              child: Text(
                                'Example: 120 / 80 mmHg '
                                '→ 120 SYS, 80 DIA',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: AppColors.updatedblack,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 26.h),
                    ],
                  ),
                ),
              ),

              // --------------------------------------------------------
              // BOTTOM BUTTON
              // --------------------------------------------------------
              // _isCalibrating
              //     ? Center(
              //   child: Container(
              //     decoration: BoxDecoration(borderRadius: BorderRadius.circular(10),color: Colors.white,),
              //     child: Padding(
              //       padding: const EdgeInsets.all(4.0),
              //       child: Image.asset(
              //         Appimages.applogo,
              //         height: size.height * 0.07,
              //         fit: BoxFit.contain,
              //       ),
              //     ),
              //   ),
              // )
              //     : Padding(
              //     padding: const EdgeInsets.all(8.0),
              //     child: MyButton(
              //       press: _isCalibrating ? null : _calibrate,
              //       text:  'Calibrate Blood Pressure',
              //     )
              // ),
              Container(
                padding: EdgeInsets.fromLTRB(
                  20.w,
                  12.h,
                  20.w,
                  16.h,
                ),
                decoration: BoxDecoration(
                  color: AppColors.updatedcolor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 50.h,

                  child:Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 300,
                      ),
                      child: SizedBox(
                        height: 50,
                        width: double.infinity,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            gradient: AppColors.button,
                          ),
                          child: MaterialButton(
                            onPressed: _isCalibrating ? null : _calibrate,
                            color: Colors.transparent,
                            elevation: 0,
                            child: Text(
                              'Calibrate Blood Pressure',
                              style: Apptextstyle.s20wbcW,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )

                  // ElevatedButton(
                  //   onPressed: _isCalibrating ? null : _calibrate,
                  //   style: ElevatedButton.styleFrom(
                  //     backgroundColor: AppColors.White,
                  //     foregroundColor: AppColors.White,
                  //     elevation: 0,
                  //     shape: RoundedRectangleBorder(
                  //       borderRadius: BorderRadius.circular(12.r),
                  //     ),
                  //   ),
                  //   child: _isCalibrating
                  //       ? const SizedBox(
                  //           width: 24,
                  //           height: 24,
                  //           child: CircularProgressIndicator(
                  //             strokeWidth: 2.5,
                  //             valueColor:
                  //                 AlwaysStoppedAnimation<Color>(Colors.white),
                  //           ),
                  //         )
                  //       : Text(
                  //           'Calibrate Blood Pressure',
                  //           style: Apptextstyle.s16wbcB,
                  //         ),
                  // ),
                )
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // BP INPUT CARD
  // ------------------------------------------------------------


  Widget _buildBpInput({
    required TextEditingController controller,
    required String label,
    required String shortLabel,
    required String hint,
    required String? Function(String?) validator,
  }) {
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;

    final double bpFontSize = isLandscape ? 22.sp : 32.sp;
    final double inputHeight = isLandscape ? 75.h : 58.h;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: const Color(0xFFE0E3E7),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 8.w,
          vertical: isLandscape ? 6.h : 10.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: isLandscape ? 10.sp : 12.sp,
                letterSpacing: 0.4,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: isLandscape ? 1.h : 2.h),
            Text(
              shortLabel,
              style: TextStyle(
                fontSize: isLandscape ? 9.sp : 10.sp,
                color: Colors.grey.shade400,
                fontWeight: FontWeight.w500,
              ),
            ),

            SizedBox(height: isLandscape ? 1.h : 2.h),

            SizedBox(
              height: inputHeight,
              child: TextFormField(
                controller: controller,
                textAlign: TextAlign.center,
                textAlignVertical: TextAlignVertical.center,
                keyboardType: TextInputType.number,
                autovalidateMode:
                AutovalidateMode.onUserInteraction,

                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],

                style: TextStyle(
                  fontSize: bpFontSize,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF17191C),
                ),

                decoration: InputDecoration(
                  hintText: hint,

                  hintStyle: TextStyle(
                    fontSize: bpFontSize,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade300,
                  ),

                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,

                  contentPadding: EdgeInsets.zero,

                  errorStyle: TextStyle(
                    fontSize: isLandscape ? 10.sp : 12.sp,
                    height: 0.9,
                    color: Colors.red,
                  ),
                ),

                validator: validator,

                onChanged: (_) {
                  setState(() {});
                },
              ),
            ),

            SizedBox(height: isLandscape ? 1.h : 2.h),

            Text(
              'mmHg',
              style: TextStyle(
                fontSize: isLandscape ? 10.sp : 12.sp,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }


// Widget _buildBpInput({
  //   required TextEditingController controller,
  //   required String label,
  //   required String shortLabel,
  //   required String hint,
  //   required String? Function(String?) validator,
  // }) {
  //   return Container(
  //     width: double.infinity,
  //     height: 155.h,
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(18.r),
  //       border: Border.all(
  //         color: const Color(0xFFE0E3E7),
  //       ),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.black.withOpacity(0.025),
  //           blurRadius: 8,
  //           offset: const Offset(0, 2),
  //         ),
  //       ],
  //     ),
  //     child: Padding(
  //       padding: EdgeInsets.symmetric(
  //         horizontal: 8.w,
  //         vertical: 10.h,
  //       ),
  //       child: Column(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         children: [
  //           Text(
  //             label,
  //             style: TextStyle(
  //               fontSize: 12.sp,
  //               letterSpacing: 0.4,
  //               color: Colors.grey.shade600,
  //               fontWeight: FontWeight.w600,
  //             ),
  //           ),
  //           SizedBox(height: 2.h),
  //           Text(
  //             shortLabel,
  //             style: TextStyle(
  //               fontSize: 10.sp,
  //               color: Colors.grey.shade400,
  //               fontWeight: FontWeight.w500,
  //             ),
  //           ),
  //           SizedBox(height: 2.h),
  //           SizedBox(
  //             height: 58.h,
  //             child: TextFormField(
  //               controller: controller,
  //               textAlign: TextAlign.center,
  //               keyboardType: TextInputType.number,
  //               autovalidateMode: AutovalidateMode.onUserInteraction,
  //               inputFormatters: [
  //                 FilteringTextInputFormatter.digitsOnly,
  //                 LengthLimitingTextInputFormatter(3),
  //               ],
  //               style: TextStyle(
  //                 fontSize: 32.sp,
  //                 fontWeight: FontWeight.w700,
  //                 color: const Color(0xFF17191C),
  //               ),
  //               decoration: InputDecoration(
  //                 hintText: hint,
  //                 hintStyle: TextStyle(
  //                   fontSize: 32.sp,
  //                   fontWeight: FontWeight.w700,
  //                   color: Colors.grey.shade300,
  //                 ),
  //                 border: InputBorder.none,
  //                 enabledBorder: InputBorder.none,
  //                 focusedBorder: InputBorder.none,
  //                 errorBorder: InputBorder.none,
  //                 focusedErrorBorder: InputBorder.none,
  //                 contentPadding: EdgeInsets.zero,
  //
  //                 // Keep validation compact
  //                 errorStyle: TextStyle(
  //                   fontSize: 10.sp,
  //                   height: 0.9,
  //                   color: Colors.red,
  //                 ),
  //               ),
  //               validator: validator,
  //               onChanged: (_) {
  //                 setState(() {});
  //               },
  //             ),
  //           ),
  //           SizedBox(height: 2.h),
  //           Text(
  //             'mmHg',
  //             style: TextStyle(
  //               fontSize: 12.sp,
  //               color: Colors.grey.shade600,
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // ------------------------------------------------------------
  // PULSE INPUT
  // ------------------------------------------------------------
}
