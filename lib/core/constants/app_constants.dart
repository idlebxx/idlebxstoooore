/// App-wide constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'MOOHAMED Market';
  static const String appTagline = 'حل كاشير متكامل بـ 5 دولار شهرياً';
  static const String appVersion = '1.0.0';
  static const String appNamePlaceholder = 'MOOHAMED Market';

  // Developer Contact
  static const String developerWhatsApp = '+201234567890'; // TODO: استبدل برقمك
  static const String developerEmail = 'dev@moohamed-market.com';
  static const String developerWhatsAppLink = 'https://wa.me/201234567890';

  // Pricing
  static const double monthlySubscriptionPrice = 5.0; // USD
  static const String subscriptionCurrency = 'USD';

  // Developer Dashboard
  static const String defaultDeveloperPin = '123456'; // غيّره قبل الـ release
  static const int pinLength = 6;

  // Subscription
  static const int subscriptionDurationDays = 30;
  static const int reminderDaysBeforeExpiry = 3;

  // Invoice
  static const String invoicePrefix = 'INV';

  // Share Links
  static const String shareBaseUrl = 'https://moohamed-market.com/store';

  // Storage Keys
  static const String secureStorageDeveloperPin = 'developer_pin_hash';
  static const String secureStorageAccessToken = 'access_token';
  static const String secureStorageRefreshToken = 'refresh_token';
  static const String prefsCurrentTenantId = 'current_tenant_id';
  static const String prefsCurrentUserId = 'current_user_id';
  static const String prefsIsDarkMode = 'is_dark_mode';
  static const String prefsLanguage = 'language';

  // Hive Boxes
  static const String hiveProductsBox = 'products_box';
  static const String hiveInvoicesBox = 'invoices_box';
  static const String hiveDebtsBox = 'debts_box';
  static const String hivePendingSyncBox = 'pending_sync_box';

  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 300);
  static const Duration mediumAnimation = Duration(milliseconds: 600);
  static const Duration longAnimation = Duration(milliseconds: 1500);
  static const Duration splashDuration = Duration(seconds: 3);

  // Limits
  static const int maxCartItems = 200;
  static const int maxImageSizeKB = 500;
  static const int maxProductsPerTenant = 10000;
}