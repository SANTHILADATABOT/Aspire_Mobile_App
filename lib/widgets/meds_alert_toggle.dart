import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class MedsAlertToggle extends StatefulWidget {
  final String title;
  final bool initialValue;
  final ValueChanged<bool> onChanged;

  const MedsAlertToggle({
    Key? key,
    required this.title,
    required this.initialValue,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<MedsAlertToggle> createState() => _MedsAlertToggleState();
}

class _MedsAlertToggleState extends State<MedsAlertToggle> {
  late bool _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  @override
  void didUpdateWidget(covariant MedsAlertToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue) {
      setState(() {
        _value = widget.initialValue;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              widget.title,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              final newValue = !_value;
              setState(() {
                _value = newValue;
              });
              widget.onChanged(newValue);
            },
            child: SizedBox(
              width: 50,
              height: 28,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Thinner Track
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 44,
                    height: 18,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(9),
                      color: _value ? const Color(0xFF365C7F) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  // Larger/Taller Knob
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 200),
                    alignment: _value ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _value ? const Color(0xFF365C7F) : Colors.white,
                        border: Border.all(
                          color: _value ? const Color(0xFF365C7F) : const Color(0xFFCBD5E1),
                          width: 1.5,
                        ),
                        boxShadow: [
                          if (!_value)
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 3,
                              offset: const Offset(0, 1.5),
                            ),
                        ],
                      ),
                      child: _value
                          ? const Center(
                              child: Icon(
                                  Icons.check,
                                  size: 15,
                                  color: Colors.white,
                                ),
                            )
                          : null,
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
}
