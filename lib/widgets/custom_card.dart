
// custom_card.dart
// import 'package:azpire_new/utils/app_color.dart';
// import 'package:flutter/material.dart';
//
// import '../utils/apptext.dart';
// import '../utils/apptextstyle.dart';
//
// class CustomCard1 extends StatelessWidget {
//   final String title;
//   final String t1,t2,Bps,Bpd,bpunit;
//   final String datetime;
//   final double t2fontsize;
//   final Widget chart;
//   final VoidCallback press;
//   final Color color1;
//   final Color color2;
//
//   CustomCard1({
//     required this.title,
//     required this.datetime,
//     required this.color1,
//     required this.color2,
//     required this.t1,
//     required this.t2,
//     required this.Bps,
//     required this.Bpd,
//     required this.bpunit,
//     required this.t2fontsize,
//     required this.chart, required this.press,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     Size size = MediaQuery.of(context).size;
//     final screenSize = MediaQuery.of(context).size;
//     final double portraitHeight = screenSize.height > screenSize.width
//         ? screenSize.height
//         : screenSize.width;
//     return GestureDetector(
//       onTap: press,
//       child: Container(
//         height: portraitHeight *0.55,
//         width: double.infinity,
//         child: Card(
//           color: Color(0xFFffffff),
//           // elevation: 5, // Shadow effect for the card
//           margin: EdgeInsets.only(bottom: 24), // Space between cards
//           child: Padding(
//             padding: const EdgeInsets.fromLTRB(12, 20, 12, 4),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       title,
//                       style: Apptextstyle.s16wbcB,
//                     ),
//                     GestureDetector(
//                       onTap: press,
//                       child: Icon(
//                         Icons.arrow_forward_ios,
//                         size: 18,
//                         color: Colors.black,
//                       ),
//                     )
//
//                   ],
//                 ),
//                 Row(
//                   // crossAxisAlignment: CrossAxisAlignment.end,
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     Container(
//                       width: size.width * 0.80,
//                       height:portraitHeight *0.30,
//                       child: chart,
//                     ),
//                   ],
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.only(bottom: 20.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.start,
//                         //crossAxisAlignment: CrossAxisAlignment.center,
//                         children: [
//                           Text(
//                             "$t1",
//                             style: Apptextstyle.s24wbc1
//                           ),
//                           Text(
//                             "/$t2",
//                             style: Apptextstyle.s24wbc2
//                           ),
//                           Text(
//                             "$bpunit",
//                             style: Apptextstyle.s12wncB
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 5,),
//                       RichText(
//                         text: TextSpan(
//                           style: Apptextstyle.s15wb,
//                           children: [
//                             TextSpan(
//                               text: "Avg ",
//                               style: TextStyle(color: Colors.black),
//                             ),
//                             TextSpan(
//                               text: "Sys",
//                               style: TextStyle(color: color1),
//                             ),
//                             TextSpan(
//                               text: "/Dia ",
//                               style: TextStyle(color: color2),
//                             ),
//                             TextSpan(
//                               text: "Blood Pressure",
//                               style: TextStyle(color: Colors.black),
//                             ),
//                           ],
//                         ),
//                       ),
//
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class CustomCard extends StatelessWidget {
//   final String title;
//   final String heading;
//   final String t1;
//   final String t2;
//   final String datetime;
//   final double t2fontsize;
//   final Widget chart;
//   final VoidCallback press;
//   final Color color;
//
//   CustomCard({
//     required this.title,
//     required this.heading,
//     required this.datetime,
//     required this.color,
//     required this.t1,
//     required this.t2,
//     required this.t2fontsize,
//     required this.chart, required this.press,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     Size size = MediaQuery.of(context).size;
//     // final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
//     // final height = isLandscape ? size.height * 0.85 : size.height * 0.45;
//     final screenSize = MediaQuery.of(context).size;
//     final double portraitHeight = screenSize.height > screenSize.width
//         ? screenSize.height
//         : screenSize.width;
//     return GestureDetector(
//       onTap: press,
//       child: Container(
//         //height:portraitHeight * 0.45,
//         height:portraitHeight * 0.48,
//         width: double.infinity,
//         child: Card(
//           color: Color(0xFFffffff),
//           // elevation: 5, // Shadow effect for the card
//           //margin: EdgeInsets.only(bottom: 24), // Space between cards
//           child: Padding(
//             padding: const EdgeInsets.fromLTRB(12, 20, 12, 4),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       title,
//                       style: Apptextstyle.s16wbcB,
//                     ),
//                     GestureDetector(
//                       onTap: press,
//                       child: Icon(
//                         Icons.arrow_forward_ios,
//                         size: 18,
//                         color: Colors.black,
//                       ),
//                     )
//
//                   ],
//                 ),
//                 Row(
//                   // crossAxisAlignment: CrossAxisAlignment.end,
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     Container(
//                       width: size.width * 0.80,
//                       height: portraitHeight *0.28,
//                       child: chart,
//                     ),
//                   ],
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.only(bottom: 20.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.start,
//                         children: [
//                           Text(
//                             t1,
//                             style: heading == "heart" ? Apptextstyle.s12wnchr : heading == "steps" ? Apptextstyle.s12wncsteps :
//                             heading == "weight" ? Apptextstyle.s12wncweight :
//                             TextStyle(
//                                 fontFamily: "Inter",
//                                 fontSize: 24,
//                                 fontWeight: FontWeight.bold,
//                                 color: color
//                             ) ),
//
//                           SizedBox(width: 5,),
//                           Text(
//                             t2,
//                             style: TextStyle(
//                                 fontFamily: "Inter",
//                                 fontSize: 12,
//                                 fontWeight: FontWeight.bold,
//                                 color: color
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 5,),
//                       Text(
//                         datetime,
//                         style: TextStyle(
//                             fontFamily: "Inter",
//                             fontSize: t2fontsize,
//                             fontWeight: FontWeight.bold,
//                             color: color
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
//
// class CustomCardspo2 extends StatelessWidget {
//   final String title;
//   final String t1,t2;
//   final String datetime;
//   final double t2fontsize;
//   final Widget chart;
//   final VoidCallback press;
//   final Color color;
//
//   CustomCardspo2({
//     required this.title,
//     required this.datetime,
//     required this.color,
//     required this.t1,
//     required this.t2,
//     required this.t2fontsize,
//     required this.chart, required this.press,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     Size size = MediaQuery.of(context).size;
//     final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
//     final height = isLandscape ? size.width * 0.65 : size.height * 0.65;
//     return GestureDetector(
//       onTap: press,
//       child: Container(
//         height: height,
//         width: double.infinity,
//         child: Card(
//           color: Color(0xFFffffff),
//           // elevation: 5, // Shadow effect for the card
//          // margin: EdgeInsets.only(bottom: 24), // Space between cards
//           child: Padding(
//             padding: const EdgeInsets.fromLTRB(12, 20, 12, 4),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       title,
//                       style: Apptextstyle.s16wbcB,
//                     ),
//                     GestureDetector(
//                       onTap: press,
//                       child: Icon(
//                         Icons.arrow_forward_ios,
//                         size: 18,
//                         color: Colors.black,
//                       ),
//                     )
//
//                   ],
//                 ),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     Column(
//                       children: [
//                         // Chart aligned to right
//                         Container(
//                           width: size.width * 0.80,
//                         height: isLandscape
//                         ? size.width * 0.30 // scale with width in landscape
//                             : size.height * 0.30,
//                           child: chart,
//                         ),
//                         const SizedBox(height: 5),
//                         // Legend centered within chart width
//                         Center(
//                           child: Container(
//                             width: size.width * 0.55,
//                             child: Column(
//                               children: [
//                                 _buildLegendspo2(
//                                   context,
//                                   AppColors.spo2_n1,
//                                   AppColors.spo2_n2,
//                                   AppText.spo2_n,
//                                   AppText.spo2_np,
//                                 ),
//                                 const SizedBox(height: 5),
//                                 _buildLegendspo2(
//                                   context,
//                                   AppColors.spo2_h1,
//                                   AppColors.spo2_h2,
//                                   AppText.spo2_h,
//                                   AppText.spo2_mp,
//                                 ),
//                                 const SizedBox(height: 5),
//                                 _buildLegendspo2(
//                                   context,
//                                   AppColors.spo2_l1,
//                                   AppColors.spo2_l2,
//                                   AppText.spo2_l,
//                                   AppText.spo2_lp,
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.only(bottom: 20.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.start,
//                         // crossAxisAlignment: CrossAxisAlignment.end,
//                         //crossAxisAlignment: CrossAxisAlignment.center,
//                         children: [
//                           Text(
//                             t1,
//                             style: Apptextstyle.s24wbc4
//                           ),
//
//                           SizedBox(width: 5,),
//                           Text(
//                             t2,
//                               style: Apptextstyle.s12wbc4
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 5,),
//                       Text(
//                         datetime,
//                         style: TextStyle(
//                             fontFamily: "Inter",
//                             fontSize: t2fontsize,
//                             fontWeight: FontWeight.bold,
//                             color: color
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//
//
//
//   }
//
//   Widget _buildLegendspo2(
//       BuildContext context,
//       Color backgroundColor,
//       Color borderColor,
//       String percentage,
//      String label
//      // String label,
//       ) {
//     double width = MediaQuery.of(context).size.width*0.52;
//
//     return Container(
//       width: width,
//       padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: backgroundColor,
//         borderRadius: BorderRadius.circular(5),
//         border: Border.all(color:borderColor,width: 1.0 )
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             percentage,
//             style: Apptextstyle.s11wbcB,
//           ),
//           //SizedBox(width: 10),
//           Text(
//               label,
//               style:Apptextstyle.s11wbcB
//             //overflow: TextOverflow.ellipsis,
//           ),
//         ],
//       ),
//     );
//   }
//
//
// }
//
//
// class CustomCardsleep extends StatelessWidget {
//   final String title;
//   final String t1,t2;
//   final String datetime;
//   final double t2fontsize;
//   final String? deepPercentage;
//   final String? lightPercentage;
//   final String? middlePercentage;
//   final Widget chart;
//   final VoidCallback press;
//   final Color color;
//
//   CustomCardsleep({
//     required this.title,
//     required this.datetime,
//     required this.color,
//     required this.t1,
//     required this.t2,
//     required this.t2fontsize,
//     required this.chart,
//     required this.deepPercentage,
//     required this.middlePercentage,
//     required this.lightPercentage,
//     required this.press,
//   });
//
//
//
//   @override
//   Widget build(BuildContext context) {
//     Size size = MediaQuery.of(context).size;
//     // final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
//     // final height = isLandscape ? size.height * 0.95 : size.height * 0.60;
//     final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
//     final height = isLandscape ? size.width * 0.60 : size.height * 0.60;
//     return GestureDetector(
//       onTap: press,
//       child: Container(
//         height: height,
//         width: double.infinity,
//         child: Card(
//           color: Color(0xFFffffff),
//           // elevation: 5, // Shadow effect for the card
//           margin: EdgeInsets.only(bottom: 24), // Space between cards
//           child: Padding(
//             padding: const EdgeInsets.fromLTRB(12, 20, 12, 4),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       title,
//                       style: Apptextstyle.s16wbcB,
//                     ),
//                     GestureDetector(
//                       onTap: press,
//                       child: Icon(
//                         Icons.arrow_forward_ios,
//                         size: 18,
//                         color: Colors.black,
//                       ),
//                     )
//
//                   ],
//                 ),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     Column(
//                       children: [
//                         Container(
//                           width: size.width * 0.80,
//                           height: isLandscape
//                               ? size.width * 0.30 // scale with width in landscape
//                               : size.height * 0.30,
//                           child: chart,
//                         ),
//                         const SizedBox(height: 5),
//                         Center(
//                           child: Container(
//                             width: size.width * 0.60,
//                             padding: const EdgeInsets.symmetric(horizontal: 5),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.center, // or start
//                               children: [
//                                 _buildLegendPercentageBox(
//                                   context,
//                                   AppColors.others_D,
//                                   deepPercentage ?? '',
//                                   AppText.deep,
//                                 ),
//                                 const SizedBox(height: 5),
//                                 _buildLegendPercentageBox(
//                                   context,
//                                   AppColors.others_M,
//                                   middlePercentage ?? '',
//                                   AppText.middle,
//                                 ),
//                                 const SizedBox(height: 5),
//                                 _buildLegendPercentageBox(
//                                   context,
//                                   AppColors.others_L,
//                                   lightPercentage ?? '',
//                                   AppText.light,
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.only(bottom: 20.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.start,
//                         // crossAxisAlignment: CrossAxisAlignment.end,
//                         //crossAxisAlignment: CrossAxisAlignment.center,
//                         children: [
//                           Text(
//                             t1,
//                             style: Apptextstyle.s24wbc3
//                           ),
//                           SizedBox(width: 5,),
//                           Text(
//                             t2,
//                             style: Apptextstyle.s12wbc3
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 5,),
//                       Text(
//                         datetime,
//                         style: TextStyle(
//                             fontFamily: "Inter",
//                             fontSize: t2fontsize,
//                             fontWeight: FontWeight.bold,
//                             color: color
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildLegendPercentageBox(
//       BuildContext context,
//       Color backgroundColor,
//       String percentage,
//       String label,
//       ) {
//     double width = MediaQuery.of(context).size.width*0.45;
//
//     return Container(
//       width: width,
//       padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: backgroundColor,
//         borderRadius: BorderRadius.circular(5),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             percentage,
//             style: Apptextstyle.s11wbcB,
//           ),
//           //SizedBox(width: 10),
//           Text(
//               label,
//               style:Apptextstyle.s11wbcB
//             //overflow: TextOverflow.ellipsis,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildLegendvalues(Color color, Color Color1,String label) {
//     return Container(
//       decoration: BoxDecoration(
//         color:  color,
//         border: Border.all(
//           color: Color1, // Border color for Deep Sleep
//           width: 1.0,
//         ),
//         borderRadius: BorderRadius.circular(5),
//       ),
//       padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       child: Text(
//           label,
//           overflow: TextOverflow.ellipsis,
//           style:Apptextstyle.s10wbcB
//       ),
//     );
//   }
// }



// custom_card.dart
import 'package:azpire_new/View/meds_alarm_screen.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../Model/Today_medicine_model.dart';
import '../utils/apptext.dart';
import '../utils/apptextstyle.dart';

class CustomCard1 extends StatelessWidget {
  final String title;
  final String t1,t2,Bps,Bpd,bpunit;
  final String datetime;
  final double t2fontsize;
  final Widget chart;
  final VoidCallback press;
  final Color color1;
  final Color color2;

  CustomCard1({
    required this.title,
    required this.datetime,
    required this.color1,
    required this.color2,
    required this.t1,
    required this.t2,
    required this.Bps,
    required this.Bpd,
    required this.bpunit,
    required this.t2fontsize,
    required this.chart, required this.press,
  });

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    final screenSize = MediaQuery.of(context).size;
    final double portraitHeight = screenSize.height > screenSize.width
        ? screenSize.height
        : screenSize.width;
    return GestureDetector(
      onTap: press,
      child: Container(
        // height: portraitHeight *0.55,
        width: double.infinity,
        child: Card(
          color: Color(0xFFffffff),
          // elevation: 5, // Shadow effect for the card
          margin: EdgeInsets.only(bottom: 10), // Space between cards
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 20, 12, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: Apptextstyle.s16wbcB,
                    ),
                    GestureDetector(
                      onTap: press,
                      child: Icon(
                        Icons.arrow_forward_ios,
                        size: 18,
                        color: Colors.black,
                      ),
                    )

                  ],
                ),
                Row(
                  // crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: size.width * 0.80,
                      height:portraitHeight *0.30,
                      child: chart,
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        //crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                              "$t1",
                              style: Apptextstyle.s24wbc1
                          ),
                          Text(
                              "/$t2",
                              style: Apptextstyle.s24wbc2
                          ),
                          Text(
                              "$bpunit",
                              style: Apptextstyle.s12wncB
                          ),
                        ],
                      ),
                      SizedBox(height: 5,),
                      RichText(
                        text: TextSpan(
                          style: Apptextstyle.s15wb,
                          children: [
                            TextSpan(
                              text: "Avg ",
                              style: TextStyle(color: Colors.black),
                            ),
                            TextSpan(
                              text: "Sys",
                              style: TextStyle(color: color1),
                            ),
                            TextSpan(
                              text: "/Dia ",
                              style: TextStyle(color: color2),
                            ),
                            TextSpan(
                              text: "Blood Pressure",
                              style: TextStyle(color: Colors.black),
                            ),
                          ],
                        ),
                      ),

                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CustomCard extends StatelessWidget {
  final String title;
  final String heading;
  final String t1;
  final String t2;
  final String datetime;
  final double t2fontsize;
  final Widget chart;
  final VoidCallback press;
  final Color color;

  CustomCard({
    required this.title,
    required this.heading,
    required this.datetime,
    required this.color,
    required this.t1,
    required this.t2,
    required this.t2fontsize,
    required this.chart, required this.press,
  });

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    // final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    // final height = isLandscape ? size.height * 0.85 : size.height * 0.45;
    final screenSize = MediaQuery.of(context).size;
    final double portraitHeight = screenSize.height > screenSize.width
        ? screenSize.height
        : screenSize.width;
    return GestureDetector(
      onTap: press,
      child: Container(
        //height:portraitHeight * 0.45,
        // height:portraitHeight * 0.48,
        width: double.infinity,
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(15))),
          color: Color(0xFFffffff),
          // elevation: 5, // Shadow effect for the card
          margin: EdgeInsets.only(bottom: 10), // Space between cards
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: Apptextstyle.s16wbcB,
                    ),
                    GestureDetector(
                      onTap: press,
                      child: Icon(
                        Icons.arrow_forward_ios,
                        size: 18,
                        color: Colors.black,
                      ),
                    )

                  ],
                ),
                Row(
                  // crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: size.width * 0.80,
                      height: portraitHeight *0.28,
                      child: chart,
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                              t1,
                              style: heading == "heart" ? Apptextstyle.s12wnchr : heading == "steps" ? Apptextstyle.s12wncsteps :
                              heading == "weight" ? Apptextstyle.s12wncweight :
                              TextStyle(
                                  fontFamily: "Inter",
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: color
                              ) ),

                          SizedBox(width: 5,),
                          Text(
                            t2,
                            style: TextStyle(
                                fontFamily: "Inter",
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: color
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 5,),
                      Text(
                        datetime,
                        style: TextStyle(
                            fontFamily: "Inter",
                            fontSize: t2fontsize,
                            fontWeight: FontWeight.bold,
                            color: color
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


class CustomCardspo2 extends StatelessWidget {
  final String title;
  final String t1,t2;
  final String datetime;
  final double t2fontsize;
  final Widget chart;
  final VoidCallback press;
  final Color color;

  CustomCardspo2({
    required this.title,
    required this.datetime,
    required this.color,
    required this.t1,
    required this.t2,
    required this.t2fontsize,
    required this.chart, required this.press,
  });

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final height = isLandscape ? size.width * 0.65 : size.height * 0.65;
    return GestureDetector(
      onTap: press,
      child: Container(
        // height: height,
        width: double.infinity,
        child: Card(
          color: Color(0xFFffffff),
          // elevation: 5, // Shadow effect for the card
          margin: EdgeInsets.only(bottom: 10), // Space between cards
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: Apptextstyle.s16wbcB,
                    ),
                    GestureDetector(
                      onTap: press,
                      child: Icon(
                        Icons.arrow_forward_ios,
                        size: 18,
                        color: Colors.black,
                      ),
                    )

                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Column(
                      children: [
                        // Chart aligned to right
                        Container(
                          width: size.width * 0.80,
                          height: isLandscape
                              ? size.width * 0.30 // scale with width in landscape
                              : size.height * 0.30,
                          child: chart,
                        ),
                        const SizedBox(height: 20),
                        // Legend centered within chart width
                        Center(
                          child: Container(
                            width: size.width * 0.55,
                            child: Column(
                              children: [
                                _buildLegendspo2(
                                  context,
                                  AppColors.spo2_n1,
                                  AppColors.spo2_n2,
                                  AppText.spo2_n,
                                  AppText.spo2_np,
                                ),
                                const SizedBox(height: 5),
                                _buildLegendspo2(
                                  context,
                                  AppColors.spo2_h1,
                                  AppColors.spo2_h2,
                                  AppText.spo2_h,
                                  AppText.spo2_mp,
                                ),
                                const SizedBox(height: 5),
                                _buildLegendspo2(
                                  context,
                                  AppColors.spo2_l1,
                                  AppColors.spo2_l2,
                                  AppText.spo2_l,
                                  AppText.spo2_lp,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        // crossAxisAlignment: CrossAxisAlignment.end,
                        //crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                              t1,
                              style: Apptextstyle.s24wbc4
                          ),

                          SizedBox(width: 5,),
                          Text(
                              t2,
                              style: Apptextstyle.s12wbc4
                          ),
                        ],
                      ),
                      SizedBox(height: 5,),
                      Text(
                        datetime,
                        style: TextStyle(
                            fontFamily: "Inter",
                            fontSize: t2fontsize,
                            fontWeight: FontWeight.bold,
                            color: color
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );



  }

  Widget _buildLegendspo2(
      BuildContext context,
      Color backgroundColor,
      Color borderColor,
      String percentage,
      String label
      // String label,
      ) {
    double width = MediaQuery.of(context).size.width*0.52;

    return Container(
      width: width,
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color:borderColor,width: 1.0 )
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            percentage,
            style: Apptextstyle.s11wbcB,
          ),
          //SizedBox(width: 10),
          Text(
              label,
              style:Apptextstyle.s11wbcB
            //overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }


}


class CustomCardsleep extends StatelessWidget {
  final String title;
  final String t1,t2;
  final String datetime;
  final double t2fontsize;
  final String? deepPercentage;
  final String? lightPercentage;
  final String? middlePercentage;
  final Widget chart;
  final VoidCallback press;
  final Color color;

  CustomCardsleep({
    required this.title,
    required this.datetime,
    required this.color,
    required this.t1,
    required this.t2,
    required this.t2fontsize,
    required this.chart,
    required this.deepPercentage,
    required this.middlePercentage,
    required this.lightPercentage,
    required this.press,
  });



  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    // final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    // final height = isLandscape ? size.height * 0.95 : size.height * 0.60;
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final height = isLandscape ? size.width * 0.60 : size.height * 0.60;
    return GestureDetector(
      onTap: press,
      child: Container(
        // height: height,
        width: double.infinity,
        child: Card(
          color: Color(0xFFffffff),
          // elevation: 5, // Shadow effect for the card
          margin: EdgeInsets.only(bottom: 10), // Space between cards
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: Apptextstyle.s16wbcB,
                    ),
                    GestureDetector(
                      onTap: press,
                      child: Icon(
                        Icons.arrow_forward_ios,
                        size: 18,
                        color: Colors.black,
                      ),
                    )

                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: size.width * 0.80,
                          height: isLandscape
                              ? size.width * 0.30 // scale with width in landscape
                              : size.height * 0.30,
                          child: chart,
                        ),
                        // const SizedBox(height: 5),
                        Center(
                          child: Container(
                            width: size.width * 0.60,
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center, // or start
                              children: [
                                _buildLegendPercentageBox(
                                  context,
                                  AppColors.others_D,
                                  deepPercentage ?? '',
                                  AppText.deep,
                                ),
                                const SizedBox(height: 5),
                                _buildLegendPercentageBox(
                                  context,
                                  AppColors.others_M,
                                  middlePercentage ?? '',
                                  AppText.middle,
                                ),
                                const SizedBox(height: 5),
                                _buildLegendPercentageBox(
                                  context,
                                  AppColors.others_L,
                                  lightPercentage ?? '',
                                  AppText.light,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        // crossAxisAlignment: CrossAxisAlignment.end,
                        //crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                              t1,
                              style: Apptextstyle.s24wbc3
                          ),
                          SizedBox(width: 5,),
                          Text(
                              t2,
                              style: Apptextstyle.s12wbc3
                          ),
                        ],
                      ),
                      SizedBox(height: 5,),
                      Text(
                        datetime,
                        style: TextStyle(
                            fontFamily: "Inter",
                            fontSize: t2fontsize,
                            fontWeight: FontWeight.bold,
                            color: color
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegendPercentageBox(
      BuildContext context,
      Color backgroundColor,
      String percentage,
      String label,
      ) {
    double width = MediaQuery.of(context).size.width*0.45;

    return Container(
      width: width,
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            percentage,
            style: Apptextstyle.s11wbcB,
          ),
          //SizedBox(width: 10),
          Text(
              label,
              style:Apptextstyle.s11wbcB
            //overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildLegendvalues(Color color, Color Color1,String label) {
    return Container(
      decoration: BoxDecoration(
        color:  color,
        border: Border.all(
          color: Color1, // Border color for Deep Sleep
          width: 1.0,
        ),
        borderRadius: BorderRadius.circular(5),
      ),
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Text(
          label,
          overflow: TextOverflow.ellipsis,
          style:Apptextstyle.s10wbcB
      ),
    );
  }
}

class CustommedicineCard extends StatefulWidget {
  final String title;
  final String heading;
  final double t2fontsize;
  final Color color;
  // TODAY MEDICINES
  final List<TodayMedicine> todayMedicines;

  const CustommedicineCard({
    super.key,
    required this.title,
    required this.heading,
    required this.color,
    required this.t2fontsize,
    this.todayMedicines = const [],
  });

  @override
  State<CustommedicineCard> createState() => _CustommedicineCardState();
}

class _CustommedicineCardState extends State<CustommedicineCard> {
  bool isMedicineExpanded = true;

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    final screenSize = MediaQuery.of(context).size;

    final double portraitHeight =
    screenSize.height > screenSize.width
        ? screenSize.height
        : screenSize.width;

    // ------------------------------------------
    // MEDICINE CARD
    // ------------------------------------------

    // if (widget.heading == "medicine") {
    //   return _buildMedicineCard(size);
    // }

    // ------------------------------------------
    // EXISTING CARDS
    // ------------------------------------------

    return
      _buildMedicineCard(size);
  }

  // =====================================================
  // MEDICINE CARD
  // =====================================================

  Widget _buildMedicineCard(Size size) {
    return Card(
      color: const Color(0xFFFFFFFF),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          12,
          18,
          12,
          18,
        ),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            // ------------------------------------------
            // TITLE + DOWN ARROW
            // ------------------------------------------

            GestureDetector(
              onTap: () {
                setState(() {
                  isMedicineExpanded =
                  !isMedicineExpanded;
                });
              },
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.title,
                    style: Apptextstyle.s20wbcB,
                  ),

                  AnimatedRotation(
                    duration:
                    const Duration(milliseconds: 200),
                    turns:
                    isMedicineExpanded ? 0.5 : 0,
                    child: const Icon(
                      Icons.keyboard_arrow_down,
                      size: 28,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),

            // ------------------------------------------
            // MEDICINE LIST
            // ------------------------------------------

            AnimatedCrossFade(
              duration:
              const Duration(milliseconds: 250),
              crossFadeState: isMedicineExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,

              firstChild:
              const SizedBox.shrink(),

              secondChild:
              _buildMedicineList(),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // MEDICINE LIST
  // =====================================================

  Widget _buildMedicineList() {
    if (widget.todayMedicines.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(
          top: 25,
          bottom: 10,
        ),
        child: Center(
          child: Text(
            "No medicines for today",
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        children: [
          // HEADER
          Row(
            children: [
              Expanded(
                child: Text(
                  "MEDICATION",
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),

              SizedBox(
                width: 60,
                child: Text(
                  "M - A - N",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),



          // MEDICINES
          ...widget.todayMedicines.map(
                (medicine) {
              return _buildMedicineRow(
                medicine,
              );
            },
          ),


        ],
      ),
    );
  }

  // =====================================================
  // MEDICINE ROW
  // =====================================================

  Widget _buildMedicineRow1(
      TodayMedicine medicine,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 12,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    _showMedicineTimeline(
                      context,
                      medicine,
                    );
                  },

                  child: Text(
                    "${medicine.medicineName} - ${medicine.dosage}",
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: "Inter",
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // 1-0-1
              SizedBox(
                width: 60,
                child: Text(
                  getMedicinePattern(
                    medicine.times,
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: widget.color,
                  ),
                ),
              ),

            ],
          ),
          SizedBox(height: 5,),
          Divider(
            height: 1,
            color: Colors.grey.shade300,
          ),
        ],
      ),

    );
  }
  Widget _buildMedicineRow(
      TodayMedicine medicine,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 12,
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Medicine name
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    _showMedicineTimeline(
                      context,
                      medicine,
                    );
                  },
                  child: Text(
                    "${medicine.medicineName} - ${medicine.dosage}",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: "Inter",
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // 1-0-1
              SizedBox(
                width: 60,
                child: Text(
                  getMedicinePattern(
                    medicine.times,
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: widget.color,
                  ),
                ),
              ),

              // const SizedBox(width: 8),

              // Down arrow
              GestureDetector(
                onTap: () {
                  _showMedicineTimeline(
                    context,
                    medicine,
                  );
                },
                child: Icon(
                  Icons.keyboard_arrow_right,
                  size: 24,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),

          const SizedBox(height: 5),

          Divider(
            height: 1,
            color: Colors.grey.shade300,
          ),
        ],
      ),
    );
  }
  // =====================================================
  // 1-0-1 CALCULATION
  // =====================================================
  void _showMedicineTimeline(
      BuildContext context,
      TodayMedicine medicine,
      ) {
    if (medicine.times.isEmpty) {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (_) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: const Text(
              "No medication schedule available.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          );
        },
      );

      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return _buildMedicineTimeline(
          medicine,
        );
      },
    );
  }
  Widget _buildMedicineTimeline(
      TodayMedicine medicine,
      ) {
    final List<String> times = List<String>.from(medicine.times);

    // Sort chronologically
    times.sort((a, b) {
      final timeA = DateFormat("hh:mm a").parse(a);
      final timeB = DateFormat("hh:mm a").parse(b);

      final minutesA = timeA.hour * 60 + timeA.minute;
      final minutesB = timeB.hour * 60 + timeB.minute;

      return minutesA.compareTo(minutesB);
    });

    final now = TimeOfDay.now();
    final int nowMinutes = now.hour * 60 + now.minute;

    final List<_MedicineTimelineItem> timeline = [];

    for (final time in times) {
      final parsedTime = DateFormat("hh:mm a").parse(time);

      final int medicineMinutes =
          parsedTime.hour * 60 + parsedTime.minute;

      String label;

      if (medicineMinutes < nowMinutes) {
        // Already happened
        label = "PREVIOUS";
      } else if (medicineMinutes == nowMinutes) {
        // Exactly current time
        label = "CURRENT";
      } else {
        // Has not happened yet
        label = "NEXT";
      }

      timeline.add(
        _MedicineTimelineItem(
          label: label,
          time: time,
          isCurrent: label == "CURRENT",
          medicineName: medicine.medicineName,
        ),
      );
    }

    return _buildTimelineContainer(
      medicine,
      timeline,
    );
  }


  Widget _buildTimelineContainer(
      TodayMedicine medicine,
      List<_MedicineTimelineItem> timeline,
      ) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      padding: const EdgeInsets.fromLTRB(
        20,
        16,
        20,
        24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            const SizedBox(height: 14),

            // Header
            Row(
              children: [
                const Expanded(
                  child: Text(
                    "Medication Timeline",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),

                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(
                    Icons.close,
                    size: 22,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Medicine name
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "${medicine.medicineName} - ${medicine.dosage}",
                style: const TextStyle(
                  fontFamily: "Inter",
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Scrollable timeline
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: timeline.length,
                itemBuilder: (context, index) {
                  final item = timeline[index];

                  return _buildTimelineRow(
                    item: item,
                    isFirst: index == 0,
                    isLast: index == timeline.length - 1,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildTimelineRow({
    required _MedicineTimelineItem item,
    required bool isFirst,
    required bool isLast,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline indicator
          SizedBox(
            width: 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (!isLast)
                  Positioned(
                    top: 36,
                    bottom: 0,
                    child: Container(
                      width: 1,
                      color: Colors.grey.shade300,
                    ),
                  ),

                if (!isFirst)
                  Positioned(
                    top: 0,
                    height: 36,
                    child: Container(
                      width: 1,
                      color: Colors.grey.shade300,
                    ),
                  ),

                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(
                      color: item.isCurrent
                          ? const Color(0xFF37658D)
                          : Colors.grey.shade500,
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: item.isCurrent
                            ? const Color(0xFF37658D)
                            : Colors.grey.shade500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Content
          Expanded(
            child: Container(
              constraints: const BoxConstraints(
                minHeight: 72,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: item.isCurrent
                    ? const Color(0xFFEAF0F5)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(9),
                border: item.isCurrent
                    ? Border.all(
                  color: const Color(0xFFC8D5E0),
                )
                    : null,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: "Inter",
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: item.isCurrent
                                ? const Color(0xFF37658D)
                                : Colors.grey.shade600,
                          ),
                        ),

                        const SizedBox(height: 3),

                        Text(
                          item.medicineName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: "Inter",
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: item.isCurrent
                                ? const Color(0xFF37658D)
                                : Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  Text(
                    item.time,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontSize: 13,
                      fontWeight: item.isCurrent
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: item.isCurrent
                          ? const Color(0xFF37658D)
                          : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  String getMedicinePattern(
      List<String> times,
      ) {
    bool morning = false;
    bool afternoon = false;
    bool night = false;

    for (String time in times) {
      try {
        final parsedTime =
        DateFormat("hh:mm a").parse(time);

        final int hour =
            parsedTime.hour;

        // Morning
        if (hour >= 5 && hour < 12) {
          morning = true;
        }

        // Afternoon
        else if (hour >= 12 && hour < 17) {
          afternoon = true;
        }

        // Night
        else {
          night = true;
        }
      } catch (e) {
        debugPrint(
          "Invalid medicine time: $time",
        );
      }
    }

    return "${morning ? 1 : 0}-"
        "${afternoon ? 1 : 0}-"
        "${night ? 1 : 0}";
  }
}

class _MedicineTimelineItem {
  final String label;
  final String time;
  final bool isCurrent;
  final String medicineName;

  _MedicineTimelineItem({
    required this.label,
    required this.time,
    required this.isCurrent,
    required this.medicineName,
  });
}

