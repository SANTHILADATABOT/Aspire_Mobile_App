import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../Controller/medication_history_controller.dart';
import '../Controller/medication_history_provider.dart';
import '../Model/medication_history_model.dart';

// class MedicationHistoryDetailScreen extends StatelessWidget {
//   final MedicationHistoryModel item;
//
//   const MedicationHistoryDetailScreen({Key? key, required this.item})
//       : super(key: key);
//
//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'taken':
//         return const Color(0xFF22A45D);
//       case 'missed':
//         return const Color(0xFFE0392B);
//       case 'skipped':
//         return const Color(0xFFF5A623);
//       default:
//         return Colors.blueGrey;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final themeColor = const Color(0xff275176);
//     final statusColor = _getStatusColor(item.status);
//     final bool isTaken = item.status.toLowerCase() == 'taken';
//
//     return Scaffold(
//       backgroundColor: const Color(0xFFEEF2F6),
//       appBar: AppBar(
//         title: const Text(
//           "Detail",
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
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               // Status banner: time on left, status on right
//               Container(
//                 padding:
//                 const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//                 decoration: BoxDecoration(
//                   color: statusColor,
//                   borderRadius: BorderRadius.circular(14),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       item.takenTime,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 16,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     Text(
//                       item.status.toUpperCase(),
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 13,
//                         fontWeight: FontWeight.bold,
//                         letterSpacing: 0.5,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 12),
//
//               // Medicine info card
//               Container(
//                 padding:
//                 const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(14),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.03),
//                       blurRadius: 8,
//                       offset: const Offset(0, 3),
//                     ),
//                   ],
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Expanded(
//                       child: Text(
//                         "${item.medicineName} ${item.dosage}",
//                         style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w600,
//                           color: Color(0xFF1E293B),
//                         ),
//                       ),
//                     ),
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 10, vertical: 4),
//                       decoration: BoxDecoration(
//                         color: const Color(0xFFEDF2F7),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Text(
//                         "x${item.quantity}",
//                         style: const TextStyle(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                           color: Color(0xFF475569),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//
//               if (item.rxNumber != null && item.rxNumber!.isNotEmpty) ...[
//                 const SizedBox(height: 8),
//                 Text(
//                   "Rx: ${item.rxNumber}",
//                   style: const TextStyle(fontSize: 12, color: Colors.grey),
//                 ),
//               ],
//
//               const SizedBox(height: 20),
//
//               // "MARK as Taken" action — only offered when not already taken
//               if (!isTaken)
//                 OutlinedButton.icon(
//                   onPressed: () {
//                     // TODO: wire this to your provider's "mark as taken" call
//                     // e.g. Provider.of<MedicationHistoryProvider>(context, listen: false)
//                     //        .markAsTaken(item.id);
//                   },
//                   icon: const Icon(Icons.check_circle, size: 20),
//                   label: const Text(
//                     "MARK as Taken",
//                     style: TextStyle(fontWeight: FontWeight.w600),
//                   ),
//                   style: OutlinedButton.styleFrom(
//                     foregroundColor: themeColor,
//                     side: BorderSide(color: themeColor.withOpacity(0.5)),
//                     padding: const EdgeInsets.symmetric(vertical: 14),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(30),
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/appimages.dart';
import '../widgets/add_guardian_button.dart';
import 'history_screen.dart';
import 'package:fluttertoast/fluttertoast.dart';

class MedicationHistoryDetailScreen extends StatefulWidget {
  final MedicationHistoryModel item;

  const MedicationHistoryDetailScreen({
    Key? key,
    required this.item,
  }) : super(key: key);

  @override
  State<MedicationHistoryDetailScreen> createState() =>
      _MedicationHistoryDetailScreenState();
}

class _MedicationHistoryDetailScreenState
    extends State<MedicationHistoryDetailScreen> {

  bool isLoadingTaken = false;

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'taken':
        return const Color(0xFF22A45D);
      case 'missed':
        return const Color(0xFFE0392B);
      case 'skipped':
        return const Color(0xFFF5A623);
      default:
        return Colors.blueGrey;
    }
  }
//   Future<void> _markAsTaken() async {
//     final response = await MedicationHistoryController().updateMedicationTakenStatus(
//       historyId: item.id.toString(),
//       takenStatus: 1,
//     );
//     if (response != null && response['status'] == true) {
//       print(response['message']);
//       Fluttertoast.showToast(
//         msg: response['message'],
//         backgroundColor: Colors.black,
//         textColor: Colors.white,
//       );
//       Get.back();
//     }
// else{
//       Fluttertoast.showToast(
//         msg: response?['message'],
//         backgroundColor: Colors.red,
//         textColor: Colors.white,
//       );
//     }
//
//   }
  Future<void> _markAsTaken() async {
    setState(() {
      isLoadingTaken = true;
    });

    try {
      final response =
      await MedicationHistoryController().updateMedicationTakenStatus(
        historyId: widget.item.id.toString(),
        takenStatus: 1,
      );

      if (response != null && response['status'] == true) {
        Fluttertoast.showToast(
          msg: response['message'],
          backgroundColor: Colors.black,
          textColor: Colors.white,
        );

        Get.off(() => HistoryScreen());
      } else {
        Fluttertoast.showToast(
          msg: response?['message'] ?? "Something went wrong",
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Something went wrong",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoadingTaken = false;
        });
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    final themeColor = const Color(0xff275176);
    final statusColor = _getStatusColor(widget.item.status);
    final bool isTaken = widget.item.status.toLowerCase() == 'taken';

    Size size = MediaQuery
        .of(context)
        .size;

    return Scaffold(
      backgroundColor: const Color(0xFFEEF2F6),
      appBar: AppBar(
        title: const Text(
          "Detail",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Get.back(),
        ),
        backgroundColor: Colors.white,
        foregroundColor: themeColor,
        elevation: 0.5,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Status banner: time on left, status on right
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.item.takenTime,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      widget.item.status.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Medicine info card
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        "${widget.item.medicineName}",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                     SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2FC),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        "x ${widget.item.quantity.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF4A6D93),
                        ),
                      ),
                    ),
                  ],
                ),
              ),


              const SizedBox(height: 20),
              if (!isTaken)
                isLoadingTaken
                    ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Image.asset(
                    Appimages.applogo,
                    height: size.height * 0.07,
                    fit: BoxFit.contain,
                  )
                )
                    : SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _markAsTaken,
                    icon: const Icon(Icons.check_circle, size: 20),
                    label: const Text(
                      "MARK as Taken",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: themeColor,
                      side: BorderSide(color: themeColor.withOpacity(0.5)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              // if (!isTaken)
              //   isLoadingTaken
              //       ?  Center(child: Image.asset(
              //     Appimages.applogo2,
              //     height: size.height * 0.07,
              //     fit: BoxFit.contain,
              //   ),)
              //       :
              //   SizedBox(
              //     width: double.infinity,
              //     child: OutlinedButton.icon(
              //       onPressed: _markAsTaken,
              //       icon: const Icon(Icons.check_circle, size: 20),
              //       label: const Text(
              //         "MARK as Taken",
              //         style: TextStyle(fontWeight: FontWeight.w600),
              //       ),
              //       style: OutlinedButton.styleFrom(
              //         foregroundColor: themeColor,
              //         side: BorderSide(color: themeColor.withOpacity(0.5)),
              //         padding: const EdgeInsets.symmetric(vertical: 14),
              //         shape: RoundedRectangleBorder(
              //           borderRadius: BorderRadius.circular(12),
              //         ),
              //       ),
              //     ),
              //   ),
              // "MARK as Taken" action — only offered when not already taken
              // if (!isTaken)
              //   OutlinedButton.icon(
              //     onPressed: () {
              //       _markAsTaken();
              //       // TODO: wire this to your provider's "mark as taken" call
              //       // e.g. Provider.of<MedicationHistoryProvider>(context, listen: false)
              //       //        .markAsTaken(item.id);
              //     },
              //     icon: const Icon(Icons.check_circle, size: 20),
              //     label: const Text(
              //       "MARK as Taken",
              //       style: TextStyle(fontWeight: FontWeight.w600),
              //     ),
              //     style: OutlinedButton.styleFrom(
              //       foregroundColor: themeColor,
              //       side: BorderSide(color: themeColor.withOpacity(0.5)),
              //       padding: const EdgeInsets.symmetric(vertical: 14),
              //       shape: RoundedRectangleBorder(
              //         borderRadius: BorderRadius.circular(30),
              //       ),
              //     ),
              //   ),
            ],
          ),
        ),
      ),
    );
  }
}
