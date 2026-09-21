// import 'package:azpire_new/utils/apptextstyle.dart';
// import 'package:flutter/material.dart';
//
// class MedsFormField extends StatefulWidget {
//   final String label;
//   final String hintText;
//   final TextEditingController controller;
//   final TextInputType keyboardType;
//   final FormFieldValidator<String>? validator;
//   final bool isRequired;
//   final Widget? suffixIcon;
//   final bool obscureText;
//   final bool enabled;
//   final int maxLines;
//   final VoidCallback? onTap;
//   final bool readOnly;
//   final EdgeInsetsGeometry? padding;
//
//   const MedsFormField({
//     Key? key,
//     required this.label,
//     required this.hintText,
//     required this.controller,
//     this.keyboardType = TextInputType.text,
//     this.validator,
//     this.isRequired = true,
//     this.suffixIcon,
//     this.obscureText = false,
//     this.enabled = true,
//     this.maxLines = 1,
//     this.onTap,
//     this.readOnly = false,
//     this.padding,
//   }) : super(key: key);
//
//   @override
//   State<MedsFormField> createState() => _ReusableFormFieldState();
// }
//
// class _ReusableFormFieldState extends State<MedsFormField> {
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
//               style: Apptextstyle.s14wbcb
//             ),
//             const SizedBox(height: 6),
//           ],
//           Container(
//             decoration: BoxDecoration(
//               color: const Color(0xFFF8FAFC),
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(
//                 color: _isFocused ? const Color(0xFF0F3661) : const Color(0xFFE2E8F0),
//                 width: 1.5,
//               ),
//             ),
//             padding: const EdgeInsets.symmetric(horizontal: 14.0),
//             child: TextFormField(
//               controller: widget.controller,
//               focusNode: _focusNode,
//               keyboardType: widget.keyboardType,
//               obscureText: widget.obscureText,
//               enabled: widget.enabled,
//               maxLines: widget.maxLines,
//               onTap: widget.onTap,
//               readOnly: widget.readOnly,
//               style: const TextStyle(
//                 fontSize: 14,
//                 color: Colors.black87,
//               ),
//               decoration: InputDecoration(
//                 hintText: widget.hintText,
//                 hintStyle: const TextStyle(
//                   color: Color(0xFFC3C6D5),
//                   fontSize: 14,
//                 ),
//                 border: InputBorder.none,
//                 contentPadding: const EdgeInsets.symmetric(vertical: 12.0),
//                 isDense: true,
//                 suffixIcon: widget.suffixIcon,
//                 suffixIconConstraints: const BoxConstraints(
//                   minHeight: 24,
//                   minWidth: 24,
//                 ),
//               ),
//               validator: (value) {
//                 if (widget.isRequired && (value == null || value.trim().isEmpty)) {
//                   return '${widget.label.isNotEmpty ? widget.label : widget.hintText} is required';
//                 }
//                 if (widget.validator != null) {
//                   return widget.validator!(value);
//                 }
//                 return null;
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:flutter/material.dart';

class MedsFormField extends StatefulWidget {
  final String label;
  final String hintText;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final FormFieldValidator<String>? validator;
  final bool isRequired;
  final Widget? suffixIcon;
  final bool obscureText;
  final bool enabled;
  final int maxLines;
  final VoidCallback? onTap;
  final bool readOnly;
  final EdgeInsetsGeometry? padding;

  const MedsFormField({
    Key? key,
    required this.label,
    required this.hintText,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.isRequired = true,
    this.suffixIcon,
    this.obscureText = false,
    this.enabled = true,
    this.maxLines = 1,
    this.onTap,
    this.readOnly = false,
    this.padding,
  }) : super(key: key);

  @override
  State<MedsFormField> createState() => _ReusableFormFieldState();
}

class _ReusableFormFieldState extends State<MedsFormField> {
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
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: widget.padding ?? const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.label.isNotEmpty) ...[
            Text(
                widget.label,
                style: Apptextstyle.s14wbcb
            ),
            const SizedBox(height: 6),
          ],
          TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            keyboardType: widget.keyboardType,
            obscureText: widget.obscureText,
            enabled: widget.enabled,
            maxLines: widget.maxLines,
            onTap: widget.onTap,
            readOnly: widget.readOnly,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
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

              suffixIcon: widget.suffixIcon,
              suffixIconConstraints: const BoxConstraints(
                minHeight: 24,
                minWidth: 24,
              ),
            ),
            validator: (value) {
              if (widget.isRequired && (value == null || value.trim().isEmpty)) {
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
