import 'package:flutter/material.dart';

class AppTextStyles {
  static const String _fontFamily = 'Manrope';

  /// Title used for large sections like "Ingredient Analysis"
  static const TextStyle title = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: Color(0xFF0C1C14),
    fontFamily: _fontFamily,
  );

  /// Subtitle for screen headers or card titles
  static const TextStyle subtitle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: Color(0xFF0C1C14),
    fontFamily: _fontFamily,
    height: 1.3,
  );

  /// Medium title for sub-section headers
  static const TextStyle titleMedium = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: Color(0xFF0C1C14),
    fontFamily: _fontFamily,
    height: 1.3,
  );

  /// Standard body text
  static const TextStyle body = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: Color(0xFF0C1C14),
    fontFamily: _fontFamily,
    height: 1.5,
  );

  /// Hint or input placeholder text
  static const TextStyle inputHint = TextStyle(
    fontSize: 16,
    color: Color(0xFF4C9972),
    fontFamily: _fontFamily,
  );

  /// Button text (e.g., Save, Scan, Upload)
  static const TextStyle buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Color(0xFF0C1C14),
    fontFamily: _fontFamily,
    height: 1.3,
  );

  /// Label inside chips or small UI elements
  static const TextStyle label = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: Color(0xFF0C1C14),
    fontFamily: _fontFamily,
    height: 1.4,
  );

  /// Less important text (used for helper notes or secondary content)
  static const TextStyle secondary = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: Color(0xFF7A8C85),
    fontFamily: _fontFamily,
    height: 1.4,
  );

  /// Risk score rating (like 10/15)
  static const TextStyle riskScore = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: Color(0xFF0C1C14),
    fontFamily: _fontFamily,
    height: 1.4,
  );

  /// Link or actionable inline text
  static const TextStyle linkText = TextStyle(
    fontSize: 14,
    color: Color(0xFF4C9972),
    fontFamily: _fontFamily,
  );
}
