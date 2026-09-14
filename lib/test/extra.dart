import 'package:flutter/material.dart';
import '../color/text_style.dart';

class ScanButton extends StatelessWidget {
  final VoidCallback? ontap;
  const ScanButton({super.key, this.ontap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF14D87A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        onPressed: ontap, // ✅ FIXED
        child: Text('Scan Ingredient Label', style: AppTextStyles.buttonText),
      ),
    );
  }
}

// 3. UploadButton widget
class UploadButton extends StatelessWidget {
  final VoidCallback? ontap;
  const UploadButton({super.key, this.ontap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEFFCF4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        onPressed: ontap,
        child: Text('Upload from Gallery', style: AppTextStyles.buttonText),
      ),
    );
  }
}
