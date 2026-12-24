import 'package:flutter/material.dart';

class AppColors {
  static const ink = Color(0xFF10222B);
  static const ocean = Color(0xFF123F50);
  static const laterite = Color(0xFFA8462A);
  static const lateriteSoft = Color(0xFFF0DDD5);
  static const ochre = Color(0xFFE5BE78);
  static const sage = Color(0xFF4F6B4B);
  static const muted = Color(0xFF566870);
  static const line = Color(0xFFD9E1E2);
  static const field = Color(0xFFFFFFFF);
  static const chip = Color(0xFFE8EEEE);
  static const background = Color(0xFFF5F8F8);
  static const card = Color(0xFFFFFFFF);

  static const placeholders = [ocean, sage, Color(0xFF7D4A35), Color(0xFF3F6473), Color(0xFF6B6242)];

  static Color placeholderFor(Object? seed) {
    final sum = (seed?.toString() ?? "").codeUnits.fold<int>(0, (a, b) => a + b);
    return placeholders[sum % placeholders.length];
  }
}
