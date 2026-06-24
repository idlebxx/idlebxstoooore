import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../core/constants/app_constants.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    const androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(
        android: androidInit,
        iOS: iosInit,
      ),
    );

    _initialized = true;
  }

  Future<void> showSubscriptionExpiring(int daysLeft) async {
    await _plugin.show(
      1,
      'اشتراكك قرب ينتهي',
      'باقي $daysLeft يوم على انتهاء الاشتراك. جدد دلوقتي!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'subscription',
          'Subscription',
          channelDescription: 'Subscription reminders',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> showSubscriptionExpired() async {
    await _plugin.show(
      2,
      'انتهى اشتراكك',
      'جدد اشتراكك عشان تقدر تستمر في استخدام التطبيق.',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'subscription',
          'Subscription',
          channelDescription: 'Subscription reminders',
          importance: Importance.max,
          priority: Priority.max,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> showWelcome(String storeName) async {
    await _plugin.show(
      3,
      'أهلاً بك في MOOHAMED Market',
      'محل $storeName جاهز للاستخدام!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'welcome',
          'Welcome',
          channelDescription: 'Welcome messages',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> showInvoiceCreated(String invoiceNumber, double total) async {
    await _plugin.show(
      4,
      'فاتورة جديدة',
      'فاتورة $invoiceNumber - ${total.toStringAsFixed(2)} ج',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'invoices',
          'Invoices',
          channelDescription: 'Invoice notifications',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}