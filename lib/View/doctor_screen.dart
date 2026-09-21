import 'package:azpire_new/Controller/doctor_controller.dart';
import 'package:azpire_new/View/doctor_info_screen.dart';
import 'package:azpire_new/View/meds_alarm_screen.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/utils/apptext.dart';
import 'package:azpire_new/widgets/appheader.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:azpire_new/Model/meds_models.dart';
import 'package:azpire_new/View/guardian_info_screen.dart';
import 'package:azpire_new/widgets/add_guardian_button.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

class DoctorScreen extends StatefulWidget {
  const DoctorScreen({Key? key}) : super(key: key);

  @override
  State<DoctorScreen> createState() => _DoctorScreenState();
}

class _DoctorScreenState extends State<DoctorScreen> {
  // Local Mock List of guardians for visual display and state flow
  // final List<DoctorModel> _doctors = [
  //   // Pre-populating a mock guardian as shown in the Figma mockup
  //   DoctorModel(
  //     userId: "288",
  //     name: "Srinivasan",
  //     phone: "9292928867",
  //     email: "srinivasan@email.com",
  //     country: "Canada",
  //     state: "BC",
  //     city: "Vancouver",
  //     address: "453 W 12th Ave",
  //     postcode: "V5Y 1V4",
  //     fax: '25475225',
  //
  //   ),
  // ];

  final List<DoctorModel> _doctors = [];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchDoctorData();
  }

  Future<void> _fetchDoctorData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      var userId = prefs.getString('user_id') ?? "";
      print("user_id:$userId");

      final List<DoctorModel> fetchedDoctor = await DoctorController().getDoctorInfo(userId);
      setState(() {
        _doctors.clear();
        _doctors.addAll(fetchedDoctor);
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

  Future<void> _addDoctor() async {
    final result = await Navigator.push<dynamic>(
      context,
      MaterialPageRoute(
        builder: (context) => DoctorInfoScreen(
          isUpdate: false,
        ),
      ),
    );
    if (result == true) {
      _fetchDoctorData();
    }
  }

  Future<void> _editDoctor(int index) async {
    final result = await Navigator.push<dynamic>(
      context,
      MaterialPageRoute(
        builder: (context) => DoctorInfoScreen(
          doctor: _doctors[index],
          isUpdate: true,
        ),
      ),
    );
    if (result == true) {
      _fetchDoctorData();
    }
  }

  Future<bool> _onWillPop() async {
    //Get.to(()=>MedsAlarmScreen());
    Get.back();
    return true;
  }


  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth > 600;
    Size size = MediaQuery
        .of(context)
        .size;
    final themeColor = const Color(0xff275176);
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
              AppText.doctor,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: ()
            {
              //Get.to(()=>MedsAlarmScreen());
              Get.back();
            }
          ),
          backgroundColor: Colors.white,
          foregroundColor: themeColor,
          elevation: 0.5,
        ),
        backgroundColor:  Color(0xFFEEF2F6), // Light bluish-grey background
        body: SafeArea(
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
                    //   title: AppText.doctor,
                    //   onBackPressed: _onWillPop,
                    // ),
                    // Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
                    // Main Content Area
                    Expanded(
                      child: _isLoading
                          ?  Center(child: Image.asset(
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
                          padding:  EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [

                               //SizedBox(height: 24),
                              // "+ Add New Guardian" Pill Outline Button
                              AddGuardianButton(
                                onPressed: _addDoctor,
                                text: AppText.addnew_doctor,
                              ),
                              SizedBox(height: 24),
                              // List of Guardian Cards
                              if (_doctors.isNotEmpty)
                                ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: _doctors.length,
                                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final doctor = _doctors[index];
                                    return Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white, // Light greyish-blue container
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      padding: const EdgeInsets.all(16.0),
                                      child: InkWell(
                                        onTap: () => _editDoctor(index),
                                        child: Row(
                                          children: [
                                            // Profile Avatar with Dashed outline
                                            // CustomPaint(
                                            //   size: const Size(54, 54),
                                            //   painter: ListDashedCirclePainter(
                                            //     color: const Color(0xFF8A99AD),
                                            //   ),
                                            //   child: Container(
                                            //     width: 54,
                                            //     height: 54,
                                            //     alignment: Alignment.center,
                                            //     child: const Icon(
                                            //       Icons.person,
                                            //       color: Color(0xFF0F3661),
                                            //       size: 26,
                                            //     ),
                                            //   ),
                                            // ),
                                            CustomPaint(
                                              size: const Size(54, 54),
                                              painter: ListDashedCirclePainter(
                                                color: const Color(0xFF8A99AD),
                                              ),
                                              child: Container(
                                                width: 54,
                                                height: 54,
                                                alignment: Alignment.center,
                                                child: ClipOval(
                                                  child: (doctor.doctorImage != null &&
                                                      doctor.doctorImage!.trim().isNotEmpty)
                                                      ? CachedNetworkImage(
                                                    imageUrl: doctor.doctorImage!,
                                                    width: 54,
                                                    height: 54,
                                                    fit: BoxFit.cover,
                                                    placeholder: (context, url) => const SizedBox(
                                                      width: 20,
                                                      height: 20,
                                                      child: Center(
                                                        child: CircularProgressIndicator(strokeWidth: 2),
                                                      ),
                                                    ),
                                                    errorWidget: (context, url, error) => const Icon(
                                                      Icons.person,
                                                      color: Color(0xFF0F3661),
                                                      size: 26,
                                                    ),
                                                  )
                                                      : const Icon(
                                                    Icons.person,
                                                    color: Color(0xFF0F3661),
                                                    size: 26,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            // Left-aligned Text Content next to Avatar
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    doctor.name,
                                                    style: Apptextstyle.s14wncothers,
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    doctor.phone,
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                      color: Color(0xFF8A99AD),
                                                    ),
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
                                            //         final result = await DoctorController()
                                            //             .deleteDoctor(doctor.doctor_id!);
                                            //        // int.parse(doctor.doctor_id as String)
                                            //         if (result != null && result["status"] == "Success") {
                                            //           Fluttertoast.showToast(
                                            //             msg:result["message"],
                                            //             backgroundColor: Colors.black,
                                            //             textColor: Colors.white,
                                            //           );
                                            //
                                            //           setState(() {
                                            //             _doctors.removeAt(index);
                                            //           });
                                            //         } else {
                                            //           Fluttertoast.showToast(
                                            //             msg:result?["message"] ?? "Delete failed",
                                            //             backgroundColor: Colors.red,
                                            //             textColor: Colors.white,
                                            //           );
                                            //
                                            //         }
                                            //         //_fetchDoctorData();
                                            //       },
                                            //     ),
                                            //     const Icon(
                                            //       Icons.chevron_right,
                                            //       color: Color(0xFF0F3661),
                                            //     ),
                                            //   ],
                                            // ),
                                            const Icon(
                                              Icons.chevron_right,
                                              color: Color(0xFF0F3661),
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
  // Widget build(BuildContext context) {
  //   final themeColor = const Color(0xff275176);
  //   final double screenWidth = MediaQuery.of(context).size.width;
  //   final bool isTablet = screenWidth > 600;
  //   return WillPopScope(
  //     onWillPop: _onWillPop,
  //     child: Scaffold(
  //       appBar: AppBar(
  //         title: Text(
  //           AppText.pharmacy,
  //           style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
  //         ),
  //         centerTitle: true,
  //         leading: IconButton(
  //           icon: const Icon(Icons.arrow_back_ios),
  //           onPressed: () => Get.back(),
  //         ),
  //         backgroundColor: Colors.white,
  //         foregroundColor: themeColor,
  //         elevation: 0.5,
  //       ),
  //       backgroundColor: Colors.white, // Light bluish-grey background
  //       body:SafeArea(
  //         child: Center(
  //           child: ConstrainedBox(
  //             constraints: BoxConstraints(
  //               maxWidth: isTablet ? 850 : double.infinity,
  //             ),
  //             child:Container(
  //               color: Color(0xffFAF8FF),
  //               child:  Column(
  //                 children: [
  //                   Expanded(
  //                     child: _isLoading
  //                         ?  Center(
  //                       child: CircularProgressIndicator(
  //                         color: AppColors.d_appbar,
  //                       ),
  //                     )
  //                         : SingleChildScrollView(
  //                       child: Padding(
  //                         padding: const EdgeInsets.all(16.0),
  //                         child: Column(
  //                           crossAxisAlignment: CrossAxisAlignment.stretch,
  //                           children: [
  //
  //                             // "+ Add New Guardian" Pill Outline Button
  //                             AddGuardianButton(
  //                               onPressed: _addDoctor,
  //                               text: AppText.addnew_doctor,
  //                             ),
  //                             const SizedBox(height: 24),
  //                             // List of Guardian Cards
  //                             if (_doctors.isNotEmpty)
  //                               ListView.separated(
  //                                 shrinkWrap: true,
  //                                 physics: const NeverScrollableScrollPhysics(),
  //                                 itemCount: _doctors.length,
  //                                 separatorBuilder: (context, index) => const SizedBox(height: 12),
  //                                 itemBuilder: (context, index) {
  //                                   final pharmacy = _doctors[index];
  //                                   return Container(
  //                                     decoration: BoxDecoration(
  //                                       color: Colors.white, // Light greyish-blue container
  //                                       borderRadius: BorderRadius.circular(16),
  //                                     ),
  //                                     padding: const EdgeInsets.all(16.0),
  //                                     child: InkWell(
  //                                       onTap: () => _editDoctor(index),
  //                                       child: Row(
  //                                         children: [
  //                                           // Profile Avatar with Dashed outline
  //                                           CustomPaint(
  //                                             size: const Size(54, 54),
  //                                             painter: ListDashedCirclePainter(
  //                                               color: const Color(0xFF8A99AD),
  //                                             ),
  //                                             child: Container(
  //                                               width: 54,
  //                                               height: 54,
  //                                               alignment: Alignment.center,
  //                                               child: ClipOval(
  //                                                 child: (doctor.doctorImage != null &&
  //                                                     doctor.doctorImage!.trim().isNotEmpty)
  //                                                     ? CachedNetworkImage(
  //                                                   imageUrl: doctor.doctorImage!,
  //                                                   width: 54,
  //                                                   height: 54,
  //                                                   fit: BoxFit.cover,
  //                                                   placeholder: (context, url) => const SizedBox(
  //                                                     width: 20,
  //                                                     height: 20,
  //                                                     child: Center(
  //                                                       child: CircularProgressIndicator(strokeWidth: 2),
  //                                                     ),
  //                                                   ),
  //                                                   errorWidget: (context, url, error) => const Icon(
  //                                                     Icons.person,
  //                                                     color: Color(0xFF0F3661),
  //                                                     size: 26,
  //                                                   ),
  //                                                 )
  //                                                     : const Icon(
  //                                                   Icons.person,
  //                                                   color: Color(0xFF0F3661),
  //                                                   size: 26,
  //                                                 ),
  //                                               ),
  //                                             ),
  //                                           ),
  //                                           const SizedBox(width: 16),
  //                                           // Left-aligned Text Content next to Avatar
  //                                           Expanded(
  //                                             child: Column(
  //                                               crossAxisAlignment: CrossAxisAlignment.start,
  //                                               children: [
  //                                                 Text(
  //                                                   doctor.name,
  //                                                   style: Apptextstyle.s14wncothers,
  //                                                 ),
  //                                                 const SizedBox(height: 4),
  //                                                 Text(
  //                                                   doctor.phone,
  //                                                   style: const TextStyle(
  //                                                     fontSize: 14,
  //                                                     color: Color(0xFF8A99AD),
  //                                                   ),
  //                                                 ),
  //                                               ],
  //                                             ),
  //                                           ),
  //                                           Row(
  //                                             mainAxisSize: MainAxisSize.min,
  //                                             children: [
  //                                               IconButton(
  //                                                 icon: const Icon(
  //                                                   Icons.delete_outline,
  //                                                   color: Colors.red,
  //                                                 ),
  //                                                 onPressed: () async {
  //                                                   final result = await DoctorController()
  //                                                       .deleteDoctor(doctor.doctor_id!);
  //                                                   // int.parse(doctor.doctor_id as String)
  //                                                   if (result != null && result["status"] == "Success") {
  //                                                     Fluttertoast.showToast(
  //                                                       msg:result["message"],
  //                                                       backgroundColor: Colors.black,
  //                                                       textColor: Colors.white,
  //                                                     );
  //
  //                                                     setState(() {
  //                                                       _doctors.removeAt(index);
  //                                                     });
  //                                                   } else {
  //                                                     Fluttertoast.showToast(
  //                                                       msg:result?["message"] ?? "Delete failed",
  //                                                       backgroundColor: Colors.red,
  //                                                       textColor: Colors.white,
  //                                                     );
  //
  //                                                   }
  //                                                   //_fetchDoctorData();
  //                                                 },
  //                                               ),
  //                                               const Icon(
  //                                                 Icons.chevron_right,
  //                                                 color: Color(0xFF0F3661),
  //                                               ),
  //                                             ],
  //                                           ),
  //                                         ],
  //                                       ),
  //                                     ),
  //                                   );
  //                                 },
  //                               ),
  //                           ],
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  //
  // }

}
