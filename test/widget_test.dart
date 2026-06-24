import 'package:flutter_test/flutter_test.dart';

import 'package:moohamed_market/core/constants/app_constants.dart';
import 'package:moohamed_market/core/theme/app_colors.dart';

void main() {
  test('AppConstants sanity', () {
    expect(AppConstants.appName, 'MOOHAMED Market');
    expect(AppConstants.pinLength, 6);
    expect(AppConstants.subscriptionDurationDays, 30);
  });

  test('AppColors are correct brand colors', () {
    expect(AppColors.gold.toARGB32(), 0xFFD4AF37);
    expect(AppColors.black.toARGB32(), 0xFF0A0A0A);
    expect(AppColors.electricBlue.toARGB32(), 0xFF00D4FF);
    expect(AppColors.white.toARGB32(), 0xFFFFFFFF);
  });
}