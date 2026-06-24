import 'package:flutter/material.dart';

/// MOOHAMED Market Brand Colors
/// Golden (#D4AF37), Black (#0A0A0A), Electric Blue (#00D4FF), White (#FFFFFF)
class AppColors {
  AppColors._();

  // Primary brand colors
  static const Color gold = Color(0xFFD4AF37);
  static const Color goldLight = Color(0xFFE5C158);
  static const Color goldDark = Color(0xFFB8941F);

  static const Color black = Color(0xFF0A0A0A);
  static const Color blackLight = Color(0xFF1A1A1A);
  static const Color blackLighter = Color(0xFF2A2A2A);

  static const Color electricBlue = Color(0xFF00D4FF);
  static const Color electricBlueDark = Color(0xFF00A8CC);

  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF5F5F5);

  // Semantic colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFA726);
  static const Color error = Color(0xFFE53935);
  static const Color info = Color(0xFF29B6F6);

  // Subscription status colors
  static const Color activeSubscription = Color(0xFF4CAF50);
  static const Color expiredSubscription = Color(0xFFE53935);
  static const Color suspendedSubscription = Color(0xFFFFA726);

  // Gradients
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldLight, gold, goldDark],
  );

  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [black, blackLight],
  );

  static const LinearGradient blueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [electricBlue, electricBlueDark],
  );
}