// import 'package:flutter/material.dart';
// import 'dashboard_splash_content.dart';
//
// class DashboardSplashBottomSheet extends StatelessWidget {
//   final VoidCallback? onClose;
//
//   const DashboardSplashBottomSheet({
//     super.key,
//     this.onClose,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return DraggableScrollableSheet(
//       // initialChildSize: 0.07,
//       // minChildSize: 0.05,
//       // maxChildSize: 0.95,
//       // snap: true,
//       // snapSizes: const [0.07, 0.95],
//       // initialChildSize: 0.035,
//       // minChildSize: 0.02,
//       // maxChildSize: 0.82,
//       // snap: true,
//       // snapSizes: const [0.035, 0.82],
//       initialChildSize: 0.07,
//       minChildSize: 0.05,
//       maxChildSize: 1.0,
//       snap: true,
//       snapSizes: const [0.07, 1.0],
//       builder: (BuildContext context, ScrollController scrollController) {
//         return Container(
//           decoration: BoxDecoration(
//             color: const Color(0xFF1A3856),
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.3),
//                 blurRadius: 16,
//                 offset: const Offset(0, -4),
//               ),
//             ],
//           ),
//           child: SingleChildScrollView(
//             controller: scrollController,
//             physics: const BouncingScrollPhysics(),
//             child: DashboardSplashContent(
//               onClose: onClose,
//             ),
//           ),
//         );
//       },
//     );
//   }
// }


import 'package:azpire_new/utils/appimages.dart';
import 'package:flutter/material.dart';
import 'dashboard_splash_content.dart';

class DashboardSplashBottomSheet extends StatefulWidget {
  final VoidCallback? onClose;
  final DraggableScrollableController? controller;
  final double? initialChildSize;
  final double collapsedHeight;
  final Map<String, dynamic>? recentData;
  final dynamic email, profile, noti_count, name;
  static const double collapsedSize = 0.065;

  const DashboardSplashBottomSheet({
    super.key,
    this.onClose,
    this.controller,
    this.initialChildSize,
    this.collapsedHeight = 85.0,
    this.recentData,
    required this.name,
    required this.email,
    required this.profile,
    required this.noti_count,
  });

  @override
  State<DashboardSplashBottomSheet> createState() =>
      _DashboardSplashBottomSheetState();
}

class _DashboardSplashBottomSheetState
    extends State<DashboardSplashBottomSheet> {
  late bool _isSheetExpanded;

  // @override
  // void initState() {
  //   super.initState();
  //   _isSheetExpanded = (widget.initialChildSize ?? DashboardSplashBottomSheet.collapsedSize) > 0.5;
  // }

  @override
  void initState() {
    super.initState();

    _isSheetExpanded =
        (widget.initialChildSize ??
            DashboardSplashBottomSheet.collapsedSize) >
            0.5;

    widget.controller?.addListener(_sheetListener);
  }

  void _sheetListener() {
    if (widget.controller == null ||
        !widget.controller!.isAttached) {
      return;
    }

    final size = widget.controller!.size;

    if (size <= DashboardSplashBottomSheet.collapsedSize + 0.01) {
      if (_isSheetExpanded) {
        setState(() {
          _isSheetExpanded = false;
        });
      }
    }
  }

  // void _closeSheet() {
  //   setState(() {
  //     _isSheetExpanded = false;
  //   });
  //   if (widget.controller != null && widget.controller!.isAttached) {
  //     widget.controller!.animateTo(
  //       DashboardSplashBottomSheet.collapsedSize,
  //       duration: const Duration(milliseconds: 300),
  //       curve: Curves.easeInOut,
  //     );
  //   }
  //   widget.onClose?.call();
  // }

  Future<void> _closeSheet() async {
    if (widget.controller != null &&
        widget.controller!.isAttached) {
      await widget.controller!.animateTo(
        DashboardSplashBottomSheet.collapsedSize,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }

    if (!mounted) return;

    setState(() {
      _isSheetExpanded = false;
    });

    widget.onClose?.call();
  }

  // void _openSheet() {
  //   setState(() {
  //     _isSheetExpanded = true;
  //   });
  //   if (widget.controller != null && widget.controller!.isAttached) {
  //     widget.controller!.animateTo(
  //       1.0,
  //       duration: const Duration(milliseconds: 300),
  //       curve: Curves.easeOut,
  //     );
  //   }
  // }

  Future<void> _openSheet() async {
    setState(() {
      _isSheetExpanded = true;
    });

    // Wait until DraggableScrollableSheet is attached
    await Future.delayed(const Duration(milliseconds: 50));

    if (!mounted) return;

    if (widget.controller != null &&
        widget.controller!.isAttached) {
      await widget.controller!.animateTo(
        1.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_sheetListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isSheetExpanded) {
      return Align(
        alignment: Alignment.bottomCenter,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _openSheet,
          child: Container(
            width: double.infinity,
            height: widget.collapsedHeight,
            decoration: const BoxDecoration(
              color: Color(0xFF1A3856),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Tap to View Your Health Glance",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Image.asset(
                  Appimages.tap,
                  width: 28,
                  height: 28,
                  fit: BoxFit.contain,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      );
    }

    // return DraggableScrollableSheet(
    //   controller: widget.controller,
    //   initialChildSize: 1.0,
    //   minChildSize: DashboardSplashBottomSheet.collapsedSize,
    //   maxChildSize: 1.0,
    //   expand: false,
    //   builder: (
    //     BuildContext context,
    //     ScrollController scrollController,
    //   ) {
    //     return Container(
    //       width: double.infinity,
    //       height: double.infinity,
    //       decoration: const BoxDecoration(
    //         color: Color(0xFF1A3856),
    //         borderRadius: BorderRadius.vertical(
    //           top: Radius.circular(24),
    //         ),
    //       ),
    //       child: SingleChildScrollView(
    //         controller: scrollController,
    //         physics: const ClampingScrollPhysics(),
    //         //physics: const NeverScrollableScrollPhysics(),
    //         child: Align(
    //           alignment: Alignment.topCenter,
    //           child: ConstrainedBox(
    //             constraints: const BoxConstraints(
    //               maxWidth: 650,
    //             ),
    //             child: DashboardSplashContent(
    //               recentData: widget.recentData,
    //               onClose: _closeSheet,
    //             ),
    //           ),
    //         ),
    //       ),
    //     );
    //   },
    // );
    return DraggableScrollableSheet(
      controller: widget.controller,
      initialChildSize: 1.0,
      minChildSize: DashboardSplashBottomSheet.collapsedSize,
      maxChildSize: 1.0,
      expand: false,

      // Important: snap completely to collapsed state
      snap: true,
      snapSizes: const [
        DashboardSplashBottomSheet.collapsedSize,
        1.0,
      ],
      snapAnimationDuration: const Duration(milliseconds: 300),

      builder: (
          BuildContext context,
          ScrollController scrollController,
          ) {
        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            color: Color(0xFF1A3856),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            physics: const ClampingScrollPhysics(),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 650,
                ),
                child: DashboardSplashContent(
                  recentData: widget.recentData,
                  onClose: _closeSheet, name: widget.name, email: widget.email, profile: widget.profile, noti_count: widget.noti_count,

                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// class DashboardSplashBottomSheet extends StatefulWidget {
//   final VoidCallback? onClose;
//   final DraggableScrollableController? controller;
//   final double? initialChildSize;
//   final double collapsedHeight;
//   final Map<String, dynamic>? recentData;
//
//   const DashboardSplashBottomSheet({
//     super.key,
//     this.onClose,
//     this.controller,
//     this.initialChildSize,
//     this.collapsedHeight = 50.0,
//     this.recentData,
//   });
//
//   @override
//   State<DashboardSplashBottomSheet> createState() => _DashboardSplashBottomSheetState();
// }
//
// class _DashboardSplashBottomSheetState extends State<DashboardSplashBottomSheet> {
//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final totalHeight = constraints.maxHeight;
//
//         final collapsedFraction = totalHeight > 0
//             ? (widget.collapsedHeight / totalHeight).clamp(0.025, 0.08)
//             : 0.05;
//
//         final startSize =
//         (widget.initialChildSize ?? collapsedFraction)
//             .clamp(collapsedFraction, 1.0);
//
//         return DraggableScrollableSheet(
//           controller: widget.controller,
//           initialChildSize: startSize,
//           minChildSize: collapsedFraction,
//           maxChildSize: 1.0,
//           snap: true,
//           snapSizes: [collapsedFraction, 1.0],
//             builder: (
//                 BuildContext context,
//                 ScrollController scrollController,
//                 ) {
//               return Stack(
//                 children: [
//                   // Main bottom sheet
//                   Container(
//                     width: double.infinity,
//                     height: double.infinity,
//                     decoration: const BoxDecoration(
//                       color: Color(0xFF1A3856),
//                       borderRadius: BorderRadius.vertical(
//                         top: Radius.circular(24),
//                       ),
//                     ),
//                     child: SingleChildScrollView(
//                       controller: scrollController,
//                       physics: const BouncingScrollPhysics(),
//                       child: Align(
//                         alignment: Alignment.topCenter,
//                         child: ConstrainedBox(
//                           constraints: const BoxConstraints(
//                             maxWidth: 650,
//                           ),
//                           child: DashboardSplashContent(
//                             recentData: widget.recentData,
//                             onClose: () async {
//                               if (scrollController.hasClients) {
//                                 scrollController.jumpTo(0);
//                               }
//
//                               if (widget.controller != null &&
//                                   widget.controller!.isAttached) {
//                                 await widget.controller!.animateTo(
//                                   collapsedFraction,
//                                   duration: const Duration(milliseconds: 250),
//                                   curve: Curves.easeOut,
//                                 );
//                               }
//
//                               widget.onClose?.call();
//                             },
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//
//                   //Collapsed bottom text
//                   Positioned(
//                     left: 0,
//                     right: 0,
//                     bottom: 1,
//                     child: GestureDetector(
//                       //behavior: HitTestBehavior.opaque,
//                       onTap: () {
//                         if (widget.controller != null &&
//                             widget.controller!.isAttached) {
//                           widget.controller!.animateTo(
//                             1.0,
//                             duration: const Duration(milliseconds: 350),
//                             curve: Curves.easeOut,
//                           );
//                         }
//                       },
//                       child: Container(
//                         width: double.infinity,
//                         height: 40,
//                         alignment: Alignment.center,
//                         child: const Text(
//                           "Tap to View Your Health Glance",
//                           textAlign: TextAlign.center,
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 14,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               );
//             },
//           // builder: (
//           //     BuildContext context,
//           //     ScrollController scrollController,
//           //     ) {
//             // return Container(
//             //   width: double.infinity,
//             //   height: double.infinity,
//             //   decoration: const BoxDecoration(
//             //     color: Color(0xFF1A3856),
//             //     borderRadius: BorderRadius.vertical(
//             //       top: Radius.circular(24),
//             //     ),
//             //   ),
//             //   child: SingleChildScrollView(
//             //     controller: scrollController,
//             //     physics: const BouncingScrollPhysics(),
//             //     child: Align(
//             //       alignment: Alignment.topCenter,
//             //       child: ConstrainedBox(
//             //         constraints: const BoxConstraints(
//             //           maxWidth: 650,
//             //         ),
//             //         child: DashboardSplashContent(
//             //           recentData: widget.recentData,
//             //
//             //           // Important:
//             //           // Close the sheet itself instead of only
//             //           // executing the parent's callback.
//             //           onClose: () async {
//             //             // First scroll the content back to the top.
//             //             if (scrollController.hasClients) {
//             //               scrollController.jumpTo(0);
//             //             }
//             //
//             //             // Then collapse the bottom sheet completely.
//             //             if (widget.controller != null &&
//             //                 widget.controller!.isAttached) {
//             //               await widget.controller!.animateTo(
//             //                 collapsedFraction,
//             //                 duration: const Duration(milliseconds: 250),
//             //                 curve: Curves.easeOut,
//             //               );
//             //             }
//             //
//             //             // Finally notify the parent if needed.
//             //             widget.onClose?.call();
//             //           },
//             //         ),
//             //       ),
//             //     ),
//             //   ),
//             // );
//
//             // return Stack(
//             //   children: [
//             //     GestureDetector(
//             //       behavior: HitTestBehavior.translucent,
//             //       onTap: () {
//             //         if (widget.controller != null &&
//             //             widget.controller!.isAttached) {
//             //           widget.controller!.animateTo(
//             //             1.0,
//             //             duration: const Duration(milliseconds: 350),
//             //             curve: Curves.easeOut,
//             //           );
//             //         }
//             //       },
//             //       child: Container(
//             //         width: double.infinity,
//             //         height: double.infinity,
//             //         decoration: const BoxDecoration(
//             //           color: Color(0xFF1A3856),
//             //           borderRadius: BorderRadius.vertical(
//             //             top: Radius.circular(24),
//             //           ),
//             //         ),
//             //         child: SingleChildScrollView(
//             //           controller: scrollController,
//             //           physics: const BouncingScrollPhysics(),
//             //           child: Align(
//             //             alignment: Alignment.topCenter,
//             //             child: ConstrainedBox(
//             //               constraints: const BoxConstraints(
//             //                 maxWidth: 650,
//             //               ),
//             //               child: DashboardSplashContent(
//             //                 recentData: widget.recentData,
//             //                 onClose: () async {
//             //                   if (scrollController.hasClients) {
//             //                     scrollController.jumpTo(0);
//             //                   }
//             //
//             //                   if (widget.controller != null &&
//             //                       widget.controller!.isAttached) {
//             //                     await widget.controller!.animateTo(
//             //                       collapsedFraction,
//             //                       duration: const Duration(milliseconds: 250),
//             //                       curve: Curves.easeOut,
//             //                     );
//             //                   }
//             //
//             //                   widget.onClose?.call();
//             //                 },
//             //               ),
//             //             ),
//             //           ),
//             //         ),
//             //       ),
//             //     ),
//             //
//             //     // Bottom text
//             //     if (startSize <= collapsedFraction + 0.01)
//             //       Positioned(
//             //         left: 0,
//             //         right: 0,
//             //         bottom: 12,
//             //         child: Center(
//             //           child: GestureDetector(
//             //             onTap: () {
//             //               if (widget.controller != null &&
//             //                   widget.controller!.isAttached) {
//             //                 widget.controller!.animateTo(
//             //                   1.0,
//             //                   duration: const Duration(milliseconds: 350),
//             //                   curve: Curves.easeOut,
//             //                 );
//             //               }
//             //             },
//             //             child: const Text(
//             //               "Tap to View Your Health Glance",
//             //               textAlign: TextAlign.center,
//             //               style: TextStyle(
//             //                 color: Colors.white,
//             //                 fontSize: 13,
//             //                 fontWeight: FontWeight.w600,
//             //               ),
//             //             ),
//             //           ),
//             //         ),
//             //       ),
//             //   ],
//             // );
//         );
//       },
//     );
//   }
// }




