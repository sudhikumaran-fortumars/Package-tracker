import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:package_tracker/models/package_model.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions
    await _requestPermissions();
  }

  static Future<void> _requestPermissions() async {
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await _notifications
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
  }

  static void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap
    debugPrint('Notification tapped: ${response.payload}');
  }

  static Future<void> showPackageStatusUpdate(
    String packageName,
    PackageStatus status,
  ) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'package_updates',
      'Package Updates',
      channelDescription: 'Notifications for package status updates',
      importance: Importance.high,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      'Package Update',
      '$packageName status: ${status.displayName}',
      details,
      payload: packageName,
    );
  }

  static Future<void> showDeliveryNotification(String packageName) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'deliveries',
      'Deliveries',
      channelDescription: 'Notifications for package deliveries',
      importance: Importance.high,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      'Package Delivered',
      '$packageName has been delivered',
      details,
      payload: packageName,
    );
  }

  static Future<void> showOutForDeliveryNotification(String packageName) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'out_for_delivery',
      'Out for Delivery',
      channelDescription: 'Notifications for packages out for delivery',
      importance: Importance.high,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      'Out for Delivery',
      '$packageName is out for delivery',
      details,
      payload: packageName,
    );
  }

  static Future<void> showExceptionNotification(
    String packageName,
    String reason,
  ) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'exceptions',
      'Delivery Exceptions',
      channelDescription: 'Notifications for delivery exceptions',
      importance: Importance.high,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      'Delivery Exception',
      '$packageName: $reason',
      details,
      payload: packageName,
    );
  }

  static Future<void> scheduleDeliveryReminder(
    String packageName,
    DateTime deliveryDate,
  ) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'delivery_reminders',
      'Delivery Reminders',
      channelDescription: 'Reminders for upcoming deliveries',
      importance: Importance.high,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      'Delivery Reminder',
      '$packageName is scheduled for delivery today',
      tz.TZDateTime.from(deliveryDate, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: packageName,
    );
  }

  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  static Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }
}

class NotificationHelper {
  static Future<void> handlePackageStatusChange(
    Package package,
    PackageStatus oldStatus,
    PackageStatus newStatus,
  ) async {
    if (oldStatus == newStatus) return;

    switch (newStatus) {
      case PackageStatus.delivered:
        await NotificationService.showDeliveryNotification(package.name);
        break;
      case PackageStatus.outForDelivery:
        await NotificationService.showOutForDeliveryNotification(package.name);
        break;
      case PackageStatus.exception:
        await NotificationService.showExceptionNotification(
          package.name,
          'Delivery exception occurred',
        );
        break;
      default:
        await NotificationService.showPackageStatusUpdate(
          package.name,
          newStatus,
        );
        break;
    }
  }

  static Future<void> setupDeliveryReminders(List<Package> packages) async {
    final now = DateTime.now();
    
    for (final package in packages) {
      if (package.estimatedDelivery != null &&
          package.estimatedDelivery!.isAfter(now) &&
          package.status != PackageStatus.delivered) {
        await NotificationService.scheduleDeliveryReminder(
          package.name,
          package.estimatedDelivery!,
        );
      }
    }
  }
}