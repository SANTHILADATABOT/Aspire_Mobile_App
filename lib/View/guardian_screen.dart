import 'package:azpire_new/View/meds_alarm_screen.dart';
import 'package:azpire_new/utils/apptext.dart';
import 'package:azpire_new/widgets/appheader.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:azpire_new/Model/meds_models.dart';
import 'package:azpire_new/View/guardian_info_screen.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/widgets/add_guardian_button.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:azpire_new/Controller/guardian_controller.dart';
import '../utils/appimages.dart';
import '../utils/apptextstyle.dart';
import 'package:fluttertoast/fluttertoast.dart';
// Reusable Custom Painter for dashed outline profile circles
class ListDashedCirclePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final int dashes;
  final double gapSize;

  ListDashedCirclePainter({
    this.color = const Color(0xFF0F3661),
    this.strokeWidth = 1.5,
    this.dashes = 25,
    this.gapSize = 3,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final double radius = size.width / 2;
    final Offset center = Offset(size.width / 2, size.height / 2);

    final double totalAngle = 2 * 3.141592653589793;
    final double dashAngle = totalAngle / dashes;
    final double gapAngle = gapSize / radius;

    for (int i = 0; i < dashes; i++) {
      final double startAngle = i * dashAngle;
      final double endAngle = startAngle + dashAngle - gapAngle;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        endAngle - startAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GuardianScreen extends StatefulWidget {
  const GuardianScreen({Key? key}) : super(key: key);

  @override
  State<GuardianScreen> createState() => _GuardianScreenState();
}

class _GuardianScreenState extends State<GuardianScreen> {
  // Local List of guardians loaded from database/API
  final List<GuardianModel> _guardians = [];
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchGuardianData();
  }

  Future<void> _fetchGuardianData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      var userId = prefs.getString('user_id') ?? "";
      print("user_id:$userId");

      final List<GuardianModel> fetchedGuardians = await GuardianController().getGuardianInfo(userId);
      setState(() {
        _guardians.clear();
        _guardians.addAll(fetchedGuardians);
      });
    } catch (e) {
      print("Error fetching guardian data: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _addGuardian() async {
    final result = await Navigator.push<dynamic>(
      context,
      MaterialPageRoute(
        builder: (context) => GuardianInfoScreen(
          isUpdate: false,
        ),
      ),
    );
    if (result == true) {
      _fetchGuardianData();
    }
  }

  Future<void> _editGuardian(int index) async {
    final result = await Navigator.push<dynamic>(
      context,
      MaterialPageRoute(
        builder: (context) => GuardianInfoScreen(
          guardian: _guardians[index],
          isUpdate: true,
        ),
      ),
    );
    if (result == true) {
      _fetchGuardianData();
    }
  }

  Future<bool> _onWillPop() async {
   // Get.to(()=>MedsAlarmScreen());
    Get.back();
    return true;
  }


  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth > 600;
    final themeColor = const Color(0xff275176);
    Size size = MediaQuery
        .of(context)
        .size;
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Colors.white,

        appBar: AppBar(
          title: Text(
            AppText.guardian,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          centerTitle: true,
          leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios),
              onPressed: (){
                //Get.to(()=>MedsAlarmScreen());
                Get.back();
              }
          ),
          backgroundColor: Colors.white,
          foregroundColor: themeColor,
          elevation: 0.5,
        ),// Light bluish-grey background
        body:SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isTablet ? 850 : double.infinity,
              ),
              child:Container(
                color: Color(0xffFAF8FF),
                child:  Column(
                  children: [
                    // AppHeader(
                    //   title: AppText.guardian,
                    //   onBackPressed: _onWillPop,
                    // ),
                    // Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
                    // Main Content Area
                    Expanded(
                      child: _isLoading
                          ?
                      Center(child: Image.asset(
                        Appimages.applogo2,
                        height: size.height * 0.07,
                        fit: BoxFit.contain,
                      ),)
                      // Center(
                      //   child: CircularProgressIndicator(
                      //     color: AppColors.d_appbar,
                      //   ),
                      // )
                          : SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // List of Guardian Cards

                              // "+ Add New Guardian" Pill Outline Button
                              AddGuardianButton(
                                onPressed: _addGuardian,
                                text: AppText.addnew_guardian,
                              ),
                              SizedBox(height: 24),
                              if (_guardians.isNotEmpty)
                                ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: _guardians.length,
                                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final guardian = _guardians[index];
                                    return Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white, // Light greyish-blue container
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      padding: const EdgeInsets.all(16.0),
                                      child: InkWell(
                                        onTap: () => _editGuardian(index),
                                        child: Row(
                                          children: [
                                            // Profile Avatar with Dashed outline
                                            CustomPaint(
                                              size:  Size(54, 54),
                                              painter: ListDashedCirclePainter(
                                                color:  Color(0xFF8A99AD),
                                              ),
                                              child: Container(
                                                width: 54,
                                                height: 54,
                                                alignment: Alignment.center,
                                                child: guardian.guardianImage != null &&
                                                    guardian.guardianImage!.isNotEmpty
                                                    ? ClipOval(
                                                  child: CachedNetworkImage(
                                                    imageUrl: guardian.guardianImage!,
                                                    width: 54,
                                                    height: 54,
                                                    fit: BoxFit.cover,
                                                    placeholder: (context, url) =>  SizedBox(
                                                      width: 20,
                                                      height: 20,
                                                      child: CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        color: AppColors.d_appbar,
                                                      ),
                                                    ),
                                                    errorWidget: (context, url, error) => Icon(
                                                      Icons.error,
                                                      color: AppColors.d_appbar,
                                                      size: 26,
                                                    ),
                                                  ),
                                                )
                                                    : Icon(
                                                  Icons.person,
                                                  color: AppColors.d_appbar,
                                                  size: 26,
                                                ),
                                                // child: guardian.guardianImage.toString().isNotEmpty
                                                //     ? ClipOval(
                                                //   child: Image.network(
                                                //     guardian.guardianImage.toString(),
                                                //     width: 54,
                                                //     height: 54,
                                                //     fit: BoxFit.cover,
                                                //     errorBuilder: (_, __, ___) => Icon(
                                                //       Icons.person,
                                                //       color: AppColors.d_appbar,
                                                //       size: 26,
                                                //     ),
                                                //   ),
                                                // )
                                                //     : Icon(
                                                //   Icons.person,
                                                //   color: AppColors.d_appbar,
                                                //   size: 26,
                                                // ),

                                              )
                                            ),
                                             SizedBox(width: 16),
                                            // Left-aligned Text Content next to Avatar
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    guardian.name,
                                                    style: Apptextstyle.s16wbcB,
                                                  ),
                                                   SizedBox(height: 4),
                                                  Text(
                                                    guardian.phone,
                                                    style: Apptextstyle.s14wncothers,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            // Row(
                                            //   mainAxisSize: MainAxisSize.min,
                                            //   children: [
                                            //     IconButton(
                                            //       icon: const Icon(
                                            //         Icons.delete_outline,
                                            //         color: Colors.red,
                                            //       ),
                                            //       onPressed: () async {
                                            //         final result = await GuardianController().deleteGuardian(guardian.guardian_id!);
                                            //
                                            //         if (result != null && result["status"] == "Success") {
                                            //           print("Guardian deleted successfully");
                                            //           Fluttertoast.showToast(
                                            //             msg:result["message"],
                                            //             backgroundColor: Colors.black,
                                            //             textColor: Colors.white,
                                            //           );
                                            //           setState(() {
                                            //             _guardians.removeAt(index);
                                            //           });
                                            //           //_fetchGuardianData();
                                            //         } else {
                                            //           Fluttertoast.showToast(
                                            //             msg:result?["message"],
                                            //             backgroundColor: Colors.black,
                                            //             textColor: Colors.white,
                                            //           );
                                            //           print(result?["message"] ?? "Delete failed");
                                            //         }
                                            //
                                            //       }
                                            //     ),
                                            //     const Icon(
                                            //       Icons.chevron_right,
                                            //       color: Color(0xFF0F3661),
                                            //     ),
                                            //   ],
                                            // ),
                                             Icon(
                                              Icons.chevron_right,
                                              color: Color(0xFF0F3661),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),

                              const SizedBox(height: 24),
                              // "+ Add New Guardian" Pill Outline Button
                              // AddGuardianButton(
                              //   onPressed: _addGuardian,
                              //   text: AppText.addnew_guardian,
                              // ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
