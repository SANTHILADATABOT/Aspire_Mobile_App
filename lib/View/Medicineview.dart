import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Controller/medicine_controller.dart';
import '../Model/medicine_model.dart';
import '../utils/appimages.dart';
import '../utils/apptextstyle.dart';
import 'add_new_meds_screen.dart';
import 'package:fluttertoast/fluttertoast.dart';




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

    final double radius =
        (size.shortestSide - strokeWidth) / 2;

    final Offset center = Offset(
      size.width / 2,
      size.height / 2,
    );

    const double totalAngle =
        2 * 3.141592653589793;

    final double dashAngle =
        totalAngle / dashes;

    final double gapAngle =
        gapSize / radius;

    for (int i = 0; i < dashes; i++) {
      final double startAngle =
          i * dashAngle;

      final double sweepAngle =
          dashAngle - gapAngle;

      if (sweepAngle > 0) {
        canvas.drawArc(
          Rect.fromCircle(
            center: center,
            radius: radius,
          ),
          startAngle,
          sweepAngle,
          false,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(
      covariant ListDashedCirclePainter oldDelegate,
      ) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dashes != dashes ||
        oldDelegate.gapSize != gapSize;
  }
}

class MedicineScreen extends StatefulWidget {
  const MedicineScreen({
    Key? key,
    this.isUpdate = false,
  }) : super(key: key);

  final bool isUpdate;

  @override
  State<MedicineScreen> createState() =>
      _MedicineScreenState();
}

class _MedicineScreenState
    extends State<MedicineScreen> {

  // ==========================================================
  // MEDICINE LIST
  // ==========================================================

  List<MedicinelistModel> _medicines = [];

  bool isLoadinghistory = false;
  bool isLoadingdelete = false;

  // ==========================================================
  // INIT
  // ==========================================================

  @override
  void initState() {
    super.initState();
    _fetchMedicineData();
  }

  // ==========================================================
  // FETCH MEDICINES
  // ==========================================================

  Future<void> _fetchMedicineData() async {
    if (!mounted) return;

    setState(() {
      isLoadinghistory = true;
    });

    try {
      final SharedPreferences prefs =
      await SharedPreferences.getInstance();

      final String userId =
          prefs.getString("user_id") ?? "";

      print(
        "======================================",
      );
      print(
        "Fetching medicines",
      );
      print(
        "user_id: $userId",
      );

      final List<MedicinelistModel> medicines =
      await MedicineController()
          .getAllMedicines(userId);

      print(
        "Medicine API returned: ${medicines.length}",
      );

      for (final medicine in medicines) {
        print(
          "Medicine name: ${medicine.medsName}",
        );

        print(
          "Medicine image: ${medicine.medicineImage}",
        );
      }

      if (!mounted) return;

      setState(() {
        _medicines = medicines;
      });

      print(
        "Medicine list count: ${_medicines.length}",
      );

      print(
        "======================================",
      );
    } catch (e) {
      print(
        "Error fetching medicine data: $e",
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoadinghistory = false;
        });
      }
    }
  }

  // ==========================================================
  // DELETE MEDICINE
  // ==========================================================

  Future<void> _deleteMedicine(int index) async {
    if (index < 0 || index >= _medicines.length) {
      return;
    }

    final MedicinelistModel medicine = _medicines[index];

    // Get medicine ID from the selected medicine
    final dynamic medicineId = medicine.id;

    print("======================================");
    print("Delete Medicine");
    print("Medicine name: ${medicine.medsName}");
    print("Medicine ID: $medicineId");
    print("======================================");

    if (medicineId == null) {
      Fluttertoast.showToast(
        msg: "Medicine ID not found",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    // ==========================================================
    // CONFIRM DELETE
    // ==========================================================

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            "Delete Medicine",
          ),
          content: Text(
            "Are you sure you want to delete "
                "${medicine.medsName ?? "this medicine"}?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text(
                "Cancel",
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child: const Text(
                "Delete",
                style: TextStyle(
                  color: Colors.red,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    // ==========================================================
    // DELETE LOADING
    // ==========================================================

    setState(() {
      isLoadingdelete = true;
    });

    try {
      print(
        "Calling deleteMedicine with ID: $medicineId",
      );

      // ========================================================
      // DELETE API
      // ========================================================

      final result = await MedicineController()
          .deleteMedicine(medicineId);

      print(
        "Delete API result: $result",
      );

      // ========================================================
      // SUCCESS
      // ========================================================

      if (result != null &&
          result["status"] == true) {

        Fluttertoast.showToast(
          msg: result["message"] ??
              "Medicine deleted successfully",
          backgroundColor: Colors.black,
          textColor: Colors.white,
        );

        // ======================================================
        // REFRESH MEDICINE LIST
        // ======================================================

        await _fetchMedicineData();

      } else {

        // ======================================================
        // DELETE FAILED
        // ======================================================

        Fluttertoast.showToast(
          msg: result?["message"] ??
              "Delete failed",
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (e) {

      print(
        "Delete medicine exception: $e",
      );

      Fluttertoast.showToast(
        msg: "Something went wrong",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );

    } finally {

      if (mounted) {
        setState(() {
          isLoadingdelete = false;
        });
      }
    }
  }

  // ==========================================================
  // BACK
  // ==========================================================

  Future<bool> _onWillPop() async {
    // Get.to(
    //       () => AddNewMedsScreen(
    //     isUpdate: false,
    //     alarmgroupid: "",
    //   ),
    // );
    Get.back();
    return true;
  }

  // ==========================================================
  // MEDICINE IMAGE
  // ==========================================================

  Widget _buildMedicineImage(
      MedicinelistModel medicine,
      ) {

    final String imageUrl =
        medicine.medicineImage
            ?.trim() ??
            "";

    return CustomPaint(
      size: const Size(
        54,
        54,
      ),

      painter: ListDashedCirclePainter(
        color: const Color(
          0xFF8A99AD,
        ),
      ),

      child: Container(
        width: 54,
        height: 54,
        alignment: Alignment.center,

        child: ClipOval(
          child: imageUrl.isNotEmpty

          // =================================================
          // API IMAGE
          // =================================================
              ? CachedNetworkImage(
            imageUrl: imageUrl,
            width: 54,
            height: 54,
            fit: BoxFit.cover,

            placeholder:
                (context, url) {
              return const SizedBox(
                width: 20,
                height: 20,
                child: Center(
                  child:
                  CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                ),
              );
            },

            errorWidget:
                (context, url, error) {
              return const Icon(
                Icons.medication,
                color: Color(
                  0xFF0F3661,
                ),
                size: 26,
              );
            },
          )

          // =================================================
          // DEFAULT IMAGE
          // =================================================
              : const Icon(
            Icons.medication,
            color: Color(
              0xFF0F3661,
            ),
            size: 26,
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // MEDICINE CARD
  // ==========================================================

  Widget _buildMedicineCard(
      MedicinelistModel medicine,
      int index,
      ) {

    return Container(

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(16),
      ),

      padding:
      const EdgeInsets.all(16),

      child: Row(
        children: [

          // ==================================================
          // MEDICINE IMAGE
          // ==================================================

          _buildMedicineImage(
            medicine,
          ),

          const SizedBox(
            width: 16,
          ),

          // ==================================================
          // MEDICINE NAME + DOSAGE
          // ==================================================

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [

                // =================================================
                // MEDICINE NAME
                // =================================================

                Text(
                  medicine.medsName ??
                      "",

                  style:
                  Apptextstyle.s14wncothers,

                  maxLines: 1,

                  overflow:
                  TextOverflow.ellipsis,
                ),

                const SizedBox(
                  height: 4,
                ),

                // =================================================
                // DOSAGE
                // =================================================

                if (medicine.dosage != null &&
                    medicine.dosage!
                        .trim()
                        .isNotEmpty)

                  Text(
                    medicine.dosage!,

                    style:
                    const TextStyle(
                      fontSize: 14,
                      color: Color(
                        0xFF8A99AD,
                      ),
                    ),

                    maxLines: 1,

                    overflow:
                    TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),

          const SizedBox(
            width: 8,
          ),
          IconButton(
            padding: EdgeInsets.zero,

            constraints: const BoxConstraints(
              minWidth: 40,
              minHeight: 40,
            ),

            icon: const Icon(
              Icons.edit_outlined,
              color: Color(0xff275176),
              size: 22,
            ),

            onPressed: () {
              Get.to(
                    () => AddNewMedsScreen(
                  isUpdate: true,
                  id: medicine.id,
                  alarmgroupid: "",
                ),
              );
            },
          ),

          // ==================================================
          // DELETE ICON
          // ==================================================

          IconButton(
            padding:
            EdgeInsets.zero,

            constraints:
            const BoxConstraints(
              minWidth: 40,
              minHeight: 40,
            ),

            icon: const Icon(
              Icons.delete_outline,
              color: Color(0xff275176),
              size: 24,
            ),

            onPressed:
            isLoadingdelete
                ? null
                : () {
              _deleteMedicine(
                index,
              );
            },
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // EMPTY STATE
  // ==========================================================

  Widget _buildEmptyState() {
    return Padding(
      padding:
      const EdgeInsets.only(
        top: 60,
      ),

      child: Column(
        children: [

          const Icon(
            Icons.medication_outlined,
            size: 55,
            color: Color(
              0xFF8A99AD,
            ),
          ),

          const SizedBox(
            height: 12,
          ),

          Text(
            "No medicines added",

            style: TextStyle(
              fontSize: 15,
              color:
              Colors.grey.shade600,
              fontWeight:
              FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // MEDICINE LIST
  // ==========================================================

  Widget _buildMedicineList() {

    if (_medicines.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.separated(

      shrinkWrap: true,

      physics:
      const NeverScrollableScrollPhysics(),

      itemCount:
      _medicines.length,

      separatorBuilder:
          (context, index) {
        return const SizedBox(
          height: 12,
        );
      },

      itemBuilder:
          (context, index) {

        final MedicinelistModel medicine =
        _medicines[index];

        return _buildMedicineCard(
          medicine,
          index,
        );
      },
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(
      BuildContext context,
      ) {

    final double screenWidth =
        MediaQuery.of(context)
            .size
            .width;

    final bool isTablet =
        screenWidth > 600;

    final Size size =
        MediaQuery.of(context)
            .size;

    const Color themeColor =
    Color(0xff275176);

    return WillPopScope(

      onWillPop:
      _onWillPop,

      child: Scaffold(

        // ====================================================
        // APP BAR
        // ====================================================

        appBar: AppBar(

          title: const Text(
            "Medicine",
            style: TextStyle(
              fontSize: 18,
              fontWeight:
              FontWeight.w600,
            ),
          ),

          centerTitle: true,

          leading: IconButton(

            icon: const Icon(
              Icons.arrow_back_ios,
            ),

            onPressed: () {
              Get.back();
              // Get.to(
              //       () => AddNewMedsScreen(
              //     isUpdate: false,
              //     alarmgroupid: "",
              //   ),
              // );
            },
          ),

          backgroundColor:
          Colors.white,

          foregroundColor:
          themeColor,

          elevation: 0.5,
        ),

        // ====================================================
        // BACKGROUND
        // ====================================================

        backgroundColor:
        const Color(
          0xFFEEF2F6,
        ),

        // ====================================================
        // BODY
        // ====================================================

        body: SafeArea(

          child: Center(

            child: ConstrainedBox(

              constraints:
              BoxConstraints(
                maxWidth: isTablet
                    ? 850
                    : double.infinity,
              ),

              child: Container(

                color: const Color(
                  0xffFAF8FF,
                ),

                child: Column(

                  children: [

                    // ========================================
                    // CONTENT
                    // ========================================

                    Expanded(

                      child:
                      isLoadinghistory

                      // =================================
                      // LOADING
                      // =================================
                          ? Center(
                        child:
                        Image.asset(
                          Appimages
                              .applogo2,

                          height:
                          size.height *
                              0.07,

                          fit: BoxFit
                              .contain,
                        ),
                      )

                      // =================================
                      // CONTENT
                      // =================================
                          : SingleChildScrollView(

                        child: Padding(

                          padding:
                          const EdgeInsets
                              .all(
                            16.0,
                          ),

                          child:
                          Column(

                            crossAxisAlignment:
                            CrossAxisAlignment
                                .stretch,

                            children: [

                              // ====================================
                              // MEDICINE LIST
                              // ====================================

                              _buildMedicineList(),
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