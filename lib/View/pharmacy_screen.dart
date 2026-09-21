import 'package:azpire_new/Controller/pharmacy_controller.dart';
import 'package:azpire_new/View/meds_alarm_screen.dart';
import 'package:azpire_new/View/pharmacy_info_screen.dart';
import 'package:azpire_new/utils/appimages.dart';
import 'package:azpire_new/utils/apptext.dart';
import 'package:azpire_new/widgets/appheader.dart';
import 'package:azpire_new/widgets/text_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:azpire_new/Model/meds_models.dart';
import 'package:azpire_new/View/guardian_info_screen.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/widgets/add_guardian_button.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';


import '../utils/apptextstyle.dart';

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

class PharmacyScreen extends StatefulWidget {
  const PharmacyScreen({Key? key}) : super(key: key);

  @override
  State<PharmacyScreen> createState() => _PharmacyScreenState();
}

class _PharmacyScreenState extends State<PharmacyScreen> {

  final List<PharmacyModel> _pharmacy = [];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchPharmacyData();
  }

  Future<void> _fetchPharmacyData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      var userId = prefs.getString('user_id') ?? "";
      print("user_id:$userId");

      final List<PharmacyModel> fetchedPharmacies = await PharmacyController().getPharmacy(userId);
      setState(() {
        _pharmacy.clear();
        _pharmacy.addAll(fetchedPharmacies);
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

  Future<void> _addPharmacy() async {
    final result = await Navigator.push<dynamic>(
      context,
      MaterialPageRoute(
        builder: (context) => PharmacyInfoScreen(
          isUpdate: false,
        ),
      ),
    );
    if (result == true) {
      _fetchPharmacyData();
    }
  }

  Future<void> _editPharmacy(int index) async {
    final result = await Navigator.push<dynamic>(
      context,
      MaterialPageRoute(
        builder: (context) => PharmacyInfoScreen(
         pharmacy : _pharmacy[index],
          isUpdate: true,
        ),
      ),
    );
    if (result == true) {
      _fetchPharmacyData();
    }
  }

  Future<bool> _onWillPop() async {
    //Get.to(()=>MedsAlarmScreen());
    Get.back();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = const Color(0xff275176);
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth > 600;
    Size size = MediaQuery
        .of(context)
        .size;
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            AppText.pharmacy,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            //onPressed: () => Get.to(()=>MedsAlarmScreen()),
            onPressed: Get.back,
          ),
          backgroundColor: Colors.white,
          foregroundColor: themeColor,
          elevation: 0.5,
        ),
        backgroundColor: Colors.white, // Light bluish-grey background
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
                    Expanded(
                      child: _isLoading
                          ?  Center(child: Image.asset(
                        Appimages.applogo2,
                        height: size.height * 0.07,
                        fit: BoxFit.contain,
                      ),)
                          : SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [

                              // "+ Add New Guardian" Pill Outline Button
                              AddGuardianButton(
                                onPressed: _addPharmacy,
                                text: AppText.addnew_pharmacy,

                              ),
                              const SizedBox(height: 24),
                              // List of Guardian Cards
                              if (_pharmacy.isNotEmpty)
                                ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: _pharmacy.length,
                                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final pharmacy = _pharmacy[index];
                                    return Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white, // Light greyish-blue container
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      padding: const EdgeInsets.all(16.0),
                                      child: InkWell(
                                        onTap: () => _editPharmacy(index),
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
                                                      child: pharmacy.pharmacy_image == null || pharmacy.pharmacy_image.isEmpty ? Icon(
                                                    Icons.person,
                                                    color: AppColors.d_appbar,
                                                    size: 26,
                                                  ): ClipOval(
                                                    child: CachedNetworkImage(imageUrl: pharmacy.pharmacy_image,width: 76,
                                                          height: 76,
                                                          fit: BoxFit.cover,
                                                          placeholder: (context, url) => const Center(
                                                            child: CircularProgressIndicator(),
                                                          ),
                                                          errorWidget: (context, url, error) => const Icon(
                                                            Icons.local_pharmacy,
                                                            color: AppColors.d_appbar,
                                                            size: 32,
                                                          ),
                                                        ),
                                                  ),

                                                )
                                            ),
                                            SizedBox(width: 16),
                                            // Left-aligned Text Content next to Avatar
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    pharmacy.pharmacyName,
                                                    style: Apptextstyle.s16wbcB,
                                                  ),
                                                  SizedBox(height: 4),
                                                  Text(
                                                    pharmacy.phone,
                                                    style: Apptextstyle.s14wncothers,
                                                  ),
                                                ],
                                              ),
                                            ),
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
