// TimePicker layout with solid blue box, dashed inner outline, and AM/PM toggle
import 'dart:ui';

import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class TimeToRemindPicker extends StatefulWidget {
  final int initialHour;
  final int initialMinute;
  final bool initialIsAm;
  final Function(int hour, int minute, bool isAm) onChanged;

  const TimeToRemindPicker({
    Key? key,
    required this.initialHour,
    required this.initialMinute,
    required this.initialIsAm,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<TimeToRemindPicker> createState() => _TimeToRemindPickerState();
}

class _TimeToRemindPickerState extends State<TimeToRemindPicker> {
  late int _selectedHour;
  late int _selectedMinute;
  late bool _isAm;

  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;

  @override
  void initState() {
    super.initState();


    _selectedHour = widget.initialHour;
    _selectedMinute = widget.initialMinute;
    _isAm = widget.initialIsAm;

    _hourController = FixedExtentScrollController(initialItem: _selectedHour - 1);
    _minuteController = FixedExtentScrollController(initialItem: _selectedMinute);
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  void _notifyChange() {
    widget.onChanged(_selectedHour, _selectedMinute, _isAm);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding:  EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color:  Colors.white, width: 2),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset:  Offset(0, 4),
          ),
        ],
      ),

      child: Row(
        children: [
          // Dashed border container containing hours, colon, minutes
          Expanded(
            child: Container(
              height: 100,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  // Hours Picker
                  Expanded(
                    child: CupertinoTheme(
                      data: const CupertinoThemeData(
                        brightness: Brightness.light,
                      ),
                      child: CupertinoPicker(
                        scrollController: _hourController,
                        itemExtent: 35,
                        selectionOverlay: PickerSelectionOverlay(),
                        // onSelectedItemChanged: (index) {
                        //   setState(() {
                        //     _selectedHour = index + 1;
                        //   });
                        //   _notifyChange();
                        // },
                        // children: List.generate(12, (index) {
                        //   final h = index + 1;
                        //   final isSelected = h == _selectedHour;
                        //   return Center(
                        //     child: Text(
                        //       h.toString().padLeft(2, '0'),
                        //       style: TextStyle(
                        //         fontFamily: "Inter",
                        //         fontSize: isSelected ? 28 : 20,
                        //         fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        //         color: isSelected ? AppColors.d_appbar : const Color(0xFF94A3B8),
                        //       ),
                        //     ),
                        //   );
                        // }),
                        onSelectedItemChanged: (index) {
                          setState(() {
                            _selectedHour = (index % 12) + 1;
                          });
                          _notifyChange();
                        },
                        children: List.generate(12000, (index) {
                          final hour = (index % 12) + 1;
                          final isSelected = hour == _selectedHour;
                          return Center(
                            child: Text(
                              hour.toString().padLeft(2, '0'),
                              style: TextStyle(
                                fontFamily: "Inter",
                                fontSize: isSelected ? 28 : 20,
                                fontWeight:
                                isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected
                                    ? AppColors.d_appbar
                                    : const Color(0xFF94A3B8),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                  // Colon
                  const Text(
                    ":",
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.d_appbar,
                    ),
                  ),
                  // Minutes Picker
                  Expanded(
                    child: CupertinoTheme(
                      data: const CupertinoThemeData(
                        brightness: Brightness.light,
                      ),
                      child: CupertinoPicker(
                        scrollController: _minuteController,
                        itemExtent: 35,
                        selectionOverlay: PickerSelectionOverlay(),
                        onSelectedItemChanged: (index) {
                          setState(() {
                            _selectedMinute = index % 60;
                          });
                          _notifyChange();
                        },
                        // onSelectedItemChanged: (index) {
                        //   setState(() {
                        //     _selectedMinute = index;
                        //   });
                        //   _notifyChange();
                        // },
                        // children: List.generate(60, (index) {
                        //   final isSelected = index == _selectedMinute;
                        //   return Center(
                        //     child: Text(
                        //       index.toString().padLeft(2, '0'),
                        //       style: TextStyle(
                        //         fontFamily: "Inter",
                        //         fontSize: isSelected ? 28 : 20,
                        //         fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        //         color: isSelected ?  AppColors.d_appbar :  Color(0xFF94A3B8),
                        //       ),
                        //     ),
                        //   );
                        // }),
                        children: List.generate(60000, (index) {
                          final minute = index % 60;
                          final isSelected = minute == _selectedMinute;

                          return Center(
                            child: Text(
                              minute.toString().padLeft(2, '0'),
                              style: TextStyle(
                                fontFamily: "Inter",
                                fontSize: isSelected ? 28 : 20,
                                fontWeight:
                                isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected
                                    ? AppColors.d_appbar
                                    : const Color(0xFF94A3B8),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          // AM/PM Switch
          AmPmToggle(
            isAm: _isAm,
            onChanged: (val) {
              setState(() {
                _isAm = val;
              });
              _notifyChange();
            },
          ),
        ],
      ),
    );
  }
}


// Vertical AM/PM capsule selector
class AmPmToggle extends StatefulWidget {
  final bool isAm;
  final ValueChanged<bool> onChanged;

  const AmPmToggle({
    Key? key,
    required this.isAm,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<AmPmToggle> createState() => _AmPmToggleState();
}

class _AmPmToggleState extends State<AmPmToggle> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFD1D5DB),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          _item(
            title: "AM",
            selected: widget.isAm,
            onTap: () => widget.onChanged(true),
            top: true,
          ),

          const Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFFE5E7EB),
          ),
          _item(
            title: "PM",
            selected: !widget.isAm,
            onTap: () => widget.onChanged(false),
            top: false,
          ),
        ],
      ),
    );
  }

  Widget _item({
    required String title,
    required bool selected,
    required VoidCallback onTap,
    required bool top,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(top ? 9 : 0),
          topRight: Radius.circular(top ? 9 : 0),
          bottomLeft: Radius.circular(top ? 0 : 9),
          bottomRight: Radius.circular(top ? 0 : 9),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: selected
                ? AppColors.d_appbar
                : Colors.transparent,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(top ? 8 : 0),
              topRight: Radius.circular(top ? 8 : 0),
              bottomLeft: Radius.circular(top ? 0 : 8),
              bottomRight: Radius.circular(top ? 0 : 8),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: Apptextstyle.s12w700cT.copyWith(
              color: selected
                  ? Colors.white
                  : AppColors.d_appbar,
            ),
            // style: TextStyle(
            //   fontFamily: "Inter",
            //   fontSize: 12,
            //   fontWeight: FontWeight.w700,
            //   color: selected
            //       ? Colors.white
            //       : AppColors.d_appbar,
            // ),
          ),
        ),
      ),
    );
  }
}


// Dash-rect custom painter for Cupertino picker selection border
class DashedRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashGap;
  final double borderRadius;

  DashedRectPainter({
    required this.color,
    this.strokeWidth = 1.5,
    this.dashWidth = 4.0,
    this.dashGap = 4.0,
    this.borderRadius = 8.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(borderRadius),
    );

    final Path path = Path()..addRRect(rrect);
    final Path dashedPath = Path();

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      bool draw = true;
      while (distance < metric.length) {
        final double len = draw ? dashWidth : dashGap;
        if (draw) {
          dashedPath.addPath(
            metric.extractPath(distance, distance + len),
            Offset.zero,
          );
        }
        distance += len;
        draw = !draw;
      }
    }

    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(covariant DashedRectPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dashWidth != dashWidth ||
        oldDelegate.dashGap != dashGap ||
        oldDelegate.borderRadius != borderRadius;
  }
}

class PickerSelectionOverlay extends StatelessWidget {
  const PickerSelectionOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children:  [
          Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFFE2E8F0),
          ),
          SizedBox(height: 33), // itemExtent - 2
          Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFFE2E8F0),
          ),
        ],
      ),
    );
  }
}