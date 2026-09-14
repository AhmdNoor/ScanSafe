// ignore_for_file: file_names

import 'package:flutter/material.dart';
import '../color/text_style.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap; // ✅ Allow null for disabled button state

  const PrimaryButton({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: onTap == null
              ? const Color(0xFFB8DCCD) // Dimmed green for disabled
              : const Color(0xFF14D87A),
          borderRadius: BorderRadius.circular(24),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTextStyles.buttonText.copyWith(
            color: onTap == null ? Colors.white70 : Colors.white,
          ),
        ),
      ),
    );
  }
}
