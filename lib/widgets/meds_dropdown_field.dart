import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:flutter/material.dart';

// class MedsDropdownField extends StatefulWidget {
//   final String label;
//   final String hintText;
//   final String? value;
//   final List<String> items;
//   final ValueChanged<String?>? onChanged;
//   final FormFieldValidator<String>? validator;
//   final bool isRequired;
//   final EdgeInsetsGeometry? padding;
//
//   const MedsDropdownField({
//     Key? key,
//     required this.label,
//     required this.hintText,
//     required this.value,
//     required this.items,
//     this.onChanged,
//     this.validator,
//     this.isRequired = true,
//     this.padding,
//   }) : super(key: key);
//
//   @override
//   State<MedsDropdownField> createState() => _MedsDropdownFieldState();
// }
//
// class _MedsDropdownFieldState extends State<MedsDropdownField> {
//   late FocusNode _focusNode;
//   bool _isFocused = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _focusNode = FocusNode();
//     _focusNode.addListener(_onFocusChange);
//   }
//
//   @override
//   void dispose() {
//     _focusNode.removeListener(_onFocusChange);
//     _focusNode.dispose();
//     super.dispose();
//   }
//
//   void _onFocusChange() {
//     setState(() {
//       _isFocused = _focusNode.hasFocus;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: widget.padding ?? const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           if (widget.label.isNotEmpty) ...[
//             Text(
//               widget.label,
//               style: Apptextstyle.s14wbcb,
//             ),
//             const SizedBox(height: 6),
//           ],
//           DropdownButtonFormField<String>(
//             value: widget.value,
//             focusNode: _focusNode,
//             items: widget.items.map((String item) {
//               return DropdownMenuItem<String>(
//                 value: item,
//                 child: Text(
//                   item,
//                   style: const TextStyle(
//                     fontSize: 14,
//                     color: Colors.black87,
//                   ),
//                 ),
//               );
//             }).toList(),
//             onChanged: widget.onChanged,
//             icon: const Icon(
//               Icons.keyboard_arrow_down,
//               color: Color(0xFF94A3B8),
//               size: 24,
//             ),
//             decoration: InputDecoration(
//               hintText: widget.hintText,
//               hintStyle: const TextStyle(
//                 color: Color(0xFFC3C6D5),
//                 fontSize: 14,
//               ),
//               filled: true,
//               fillColor: const Color(0xFFF8FAFC),
//               contentPadding: const EdgeInsets.symmetric(
//                 horizontal: 14,
//                 vertical: 12,
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: const BorderSide(
//                   color: Color(0xFFE2E8F0),
//                   width: 1.5,
//                 ),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: const BorderSide(
//                   color: Color(0xFF0F3661),
//                   width: 1.5,
//                 ),
//               ),
//               errorBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: const BorderSide(
//                   color: Colors.red,
//                   width: 1.5,
//                 ),
//               ),
//               focusedErrorBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: const BorderSide(
//                   color: Colors.red,
//                   width: 1.5,
//                 ),
//               ),
//             ),
//             validator: (value) {
//               if (widget.isRequired && (value == null || value.trim().isEmpty)) {
//                 return '${widget.label.isNotEmpty ? widget.label : widget.hintText} is required';
//               }
//               if (widget.validator != null) {
//                 return widget.validator!(value);
//               }
//               return null;
//             },
//           ),
//         ],
//       ),
//     );
//   }
// }
class MedsDropdownField extends StatefulWidget {
  final String label;
  final String hintText;
  final String? value;
  final List<String> items;
  final ValueChanged<String?>? onChanged;
  final FormFieldValidator<String>? validator;
  final bool isRequired;
  final EdgeInsetsGeometry? padding;

  const MedsDropdownField({
    Key? key,
    required this.label,
    required this.hintText,
    required this.value,
    required this.items,
    this.onChanged,
    this.validator,
    this.isRequired = true,
    this.padding,
  }) : super(key: key);

  @override
  State<MedsDropdownField> createState() => _MedsDropdownFieldState();
}

class _MedsDropdownFieldState extends State<MedsDropdownField> {
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();

    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (mounted) {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Remove duplicate values.
    final uniqueItems = widget.items.toSet().toList();

    // Only use the value if it exists exactly once.
    final selectedValue =
    widget.value != null &&
        uniqueItems.where((item) => item == widget.value).length == 1
        ? widget.value
        : null;

    return Padding(
      padding: widget.padding ??
          const EdgeInsets.symmetric(
            vertical: 8.0,
            horizontal: 16.0,
          ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.label.isNotEmpty) ...[
            Text(
              widget.label,
              style: Apptextstyle.s14wbcb,
            ),
            const SizedBox(height: 6),
          ],

          DropdownButtonFormField<String>(
            value: selectedValue,

            focusNode: _focusNode,

            items: uniqueItems.map((String item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
              );
            }).toList(),

            onChanged: widget.onChanged,

            icon: const Icon(
              Icons.keyboard_arrow_down,
              color: Color(0xFF94A3B8),
              size: 24,
            ),

            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: const TextStyle(
                color: Color(0xFFC3C6D5),
                fontSize: 14,
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),

              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),

              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFFE2E8F0),
                  width: 1.5,
                ),
              ),

              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF0F3661),
                  width: 1.5,
                ),
              ),

              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Colors.red,
                  width: 1.5,
                ),
              ),

              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Colors.red,
                  width: 1.5,
                ),
              ),
            ),

            validator: (value) {
              if (widget.isRequired &&
                  (value == null || value.trim().isEmpty)) {
                return '${widget.label.isNotEmpty ? widget.label : widget.hintText} is required';
              }

              if (widget.validator != null) {
                return widget.validator!(value);
              }

              return null;
            },
          ),
        ],
      ),
    );
  }
}