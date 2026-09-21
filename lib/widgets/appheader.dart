

import 'package:azpire_new/utils/app_color.dart';
import 'package:azpire_new/utils/apptextstyle.dart';
import 'package:flutter/material.dart';

class AppHeader extends StatefulWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.onBackPressed,
  });

  final String title;
  final VoidCallback? onBackPressed;

  @override
  State<AppHeader> createState() => _AppHeaderState();
}

class _AppHeaderState extends State<AppHeader> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_ios
              // Icons.chevron_left_rounded,
              // color: Color(0xFF0F3661),
              // size: 28,
            ),
            onPressed:widget.onBackPressed
          ),
          Expanded(
            child: Center(
              child: Text(
                widget.title,
                style: Apptextstyle.s18wbctitle,
                // style:  TextStyle(
                //   fontFamily: "Inter",
                //   fontSize: 18,
                //   fontWeight: FontWeight.bold,
                //   color: AppColors.d_appbar,
                // ),
              ),
            ),
          ),
          const SizedBox(width: 48), // Keeps title perfectly centered
        ],
      ),
    );
  }
}

