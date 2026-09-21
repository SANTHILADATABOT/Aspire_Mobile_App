import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';

import '../provider/questionnaire_provider.dart';
import 'questionnaire_screen.dart';
import '../../View/Dashboard_screen.dart';
import '../../View/bluetoothscreen.dart';
import '../../utils/app_color.dart';
import '../../utils/apptextstyle.dart';

class QuestionnaireCheckLoadingScreen extends StatefulWidget {
  final String deviceId;
  final bool replaceAll;

  const QuestionnaireCheckLoadingScreen({
    super.key,
    required this.deviceId,
    required this.replaceAll,
  });

  @override
  State<QuestionnaireCheckLoadingScreen> createState() =>
      _QuestionnaireCheckLoadingScreenState();
}

class _QuestionnaireCheckLoadingScreenState
    extends State<QuestionnaireCheckLoadingScreen> {
  bool _hasFailed = false;
  String _errorMsg = '';
  String _userId = '';

  @override
  void initState() {
    super.initState();
    _startCheck();
  }

  Future<void> _startCheck() async {
    setState(() {
      _hasFailed = false;
      _errorMsg = '';
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      _userId = prefs.getString('user_id') ?? '';
      if (_userId.isEmpty) {
        // Fallback: If no user is logged in, redirect to login
        Get.offAllNamed('/login'); // We will let the app route naturally
        return;
      }

      final provider =
          Provider.of<QuestionnaireProvider>(context, listen: false);
      final exists = await provider.checkIfQuestionnaireExists(_userId);

      if (exists) {
        String savedDevice = prefs.getString('DeviceId') ?? '';
        String finalDevice = widget.deviceId.isNotEmpty ? widget.deviceId : savedDevice;

        print("finalDevice123: $finalDevice");
        if (finalDevice.isNotEmpty) {
          if (widget.replaceAll) {
            Get.offAll(() => DashboardScreen(deviceID: finalDevice));
          } else {
            Get.off(() => DashboardScreen(deviceID: finalDevice));
          }
        } else {
          // If user hasn't paired device yet under creation flow
          if (widget.replaceAll) {
            Get.offAll(() => BluetoothPair());
          } else {
            Get.off(() => BluetoothPair());
          }
        }
      } else {
        // Mandatory questionnaire missing, route user to creation screen
        if (widget.replaceAll) {
          Get.offAll(() => QuestionnaireScreen(isEditMode: false));
        } else {
          Get.off(() => QuestionnaireScreen(isEditMode: false));
        }
      }
    } catch (e) {
      if (mounted) {
        String msg = e.toString().trim();
        if (msg.startsWith("Exception: ")) {
          msg = msg.substring("Exception: ".length).trim();
        }
        setState(() {
          _hasFailed = true;
          _errorMsg = msg;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.updatedcolor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Container(

            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.white,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!_hasFailed) ...[
                    const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation(AppColors.others)),
                    const SizedBox(height: 24),
                    // Text(
                    //   "Verifying profile status...",
                    //   style: Apptextstyle.s14w500cothers.copyWith(color: AppColors.White),
                    //   textAlign: TextAlign.center,
                    // ),
                    Text(
                      "Verifying profile status...",
                      style: Apptextstyle.s14w500cothers.copyWith(color: Colors.black),
                      textAlign: TextAlign.center,
                    ),
                  ] else ...[
                    const Icon(Icons.cloud_off, color: Colors.orange, size: 54),
                    const SizedBox(height: 16),
                    Text(
                      "Unable to verify questionnaire status",
                      style: Apptextstyle.s16wbcB,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _errorMsg.isNotEmpty
                          ? _errorMsg
                          : "Please check your network connection and try again.",
                      style: Apptextstyle.s13wncg,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: 140,
                      height: 40,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.others,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: _startCheck,
                        child: const Text("Retry",
                            style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
