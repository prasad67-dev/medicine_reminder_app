import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    // ❌ REMOVED: Duplicate timezone initialization (already done in main.dart)
    
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: android,
      iOS: ios,
    );

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
      onDidReceiveBackgroundNotificationResponse: _onNotificationTap,
    );

    // Request permissions for Android 13+
    await _plugin
        .resolvePlatformSpecificImplementation
            <AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    // Create notification channel for foreground notifications
    await _createNotificationChannel();
    
    // Verify timezone is correctly set
    final now = tz.TZDateTime.now(tz.local);
    print("✅ NotificationService initialized successfully");
    print("📍 Local timezone: ${tz.local.name}");
    print("📍 Current local time: $now");
  }

  /// Create notification channel (for Android)
  static Future<void> _createNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'medicine_channel', // id
      'Medicine Reminder', // name
      description: 'Medicine reminder notifications',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      showBadge: true,
      enableLights: true,
    );

    await _plugin
        .resolvePlatformSpecificImplementation
           <AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  /// Handle notification tap
  static void _onNotificationTap(NotificationResponse response) {
    print('🔔 Notification tapped: ${response.payload}');
    // You can navigate to specific screen here if needed
    // Example: Get.to(() => MedicineDetailScreen());
  }

  /// 🔔 Schedule medicine notification for specific day (repeating weekly)
  static Future<void> scheduleMedicineNotification({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
  }) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'medicine_channel',
        'Medicine Reminder',
        channelDescription: 'Medicine reminder notifications',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        showWhen: true,
        visibility: NotificationVisibility.public,
        ticker: 'Medicine Reminder',
        icon: '@mipmap/ic_launcher',
        largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        color: const Color(0xFF00BCD4),
        enableLights: true,
        ledColor: const Color(0xFF00BCD4),
        ledOnMs: 1000,
        ledOffMs: 500,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: 'default',
      ),
    );

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );

    print("✅ Notification scheduled:");
    print("   ID: $id");
    print("   Title: $title");
    print("   Time: $scheduledDate");
  }

  /// 🔔 Show instant notification (appears immediately)
  static Future<void> showNow({
    required int id,
    required String title,
    required String body,
  }) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'medicine_channel',
        'Medicine Reminder',
        channelDescription: 'Medicine reminder notifications',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        visibility: NotificationVisibility.public,
        icon: '@mipmap/ic_launcher',
        color: const Color(0xFF00BCD4),
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _plugin.show(id, title, body, details);
    print("✅ Instant notification shown: $title");
  }

  /// 🔔 Schedule notification for specific time (one-time, non-repeating)
  static Future<void> scheduleOneTime({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
  }) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'medicine_channel',
        'Medicine Reminder',
        channelDescription: 'Medicine reminder notifications',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        visibility: NotificationVisibility.public,
        icon: '@mipmap/ic_launcher',
        color: const Color(0xFF00BCD4),
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );

    print("✅ One-time notification scheduled:");
    print("   ID: $id");
    print("   Title: $title");
    print("   Time: $scheduledDate");
  }

  /// 🔔 Quick alarm - Set alarm for X minutes from now
  static Future<void> setQuickAlarm({
    required int minutes,
    required String title,
    required String body,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    final alarmTime = now.add(Duration(minutes: minutes));
    
    final id = DateTime.now().millisecondsSinceEpoch.remainder(100000);
    
    await scheduleOneTime(
      id: id,
      title: title,
      body: body,
      scheduledDate: alarmTime,
    );
    
    print("⏰ Quick alarm set:");
    print("   Minutes from now: $minutes");
    print("   Will trigger at: ${alarmTime.hour}:${alarmTime.minute.toString().padLeft(2, '0')}");
  }

  /// ❌ Cancel specific notification
  static Future<void> cancel(int id) async {
    await _plugin.cancel(id);
    print("🗑️ Cancelled notification ID: $id");
  }

  /// ❌ Cancel all notifications for a medicine (all 7 days)
  static Future<void> cancelMedicineNotifications(int medicineId) async {
    print("🗑️ Cancelling all notifications for medicine ID: $medicineId");
    // Cancel all 7 day notifications for this medicine
    for (int i = 0; i < 7; i++) {
      final notificationId = medicineId * 10 + i;
      await _plugin.cancel(notificationId);
      print("   Cancelled ID: $notificationId");
    }
  }

  /// ❌ Cancel all notifications
  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
    print("🗑️ All notifications cancelled");
  }

  /// 📋 Get all pending notifications
  static Future<List<PendingNotificationRequest>> getPending() async {
    final pending = await _plugin.pendingNotificationRequests();
    return pending;
  }

  /// 📋 Get pending notifications count
  static Future<int> getPendingCount() async {
    final pending = await _plugin.pendingNotificationRequests();
    return pending.length;
  }

  /// 📋 Print all pending notifications (for debugging)
  static Future<void> printPendingNotifications() async {
    final pending = await _plugin.pendingNotificationRequests();
    print("📋 Total pending notifications: ${pending.length}");
    
    if (pending.isEmpty) {
      print("   No pending notifications");
    } else {
      for (var notif in pending) {
        print("   ─────────────────────");
        print("   ID: ${notif.id}");
        print("   Title: ${notif.title}");
        print("   Body: ${notif.body}");
      }
      print("   ─────────────────────");
    }
  }

  /// 🔔 Test notification (for debugging)
  static Future<void> testNotification() async {
    await showNow(
      id: 99999,
      title: "Test Notification 🔔",
      body: "If you see this, notifications are working perfectly!",
    );
    print("🧪 Test notification sent");
  }

  /// ⏰ Set test alarm (for debugging)
  static Future<void> setTestAlarm({int minutes = 1}) async {
    await setQuickAlarm(
      minutes: minutes,
      title: "Test Alarm ⏰",
      body: "This is a test alarm set for $minutes minute(s) from now",
    );
    print("🧪 Test alarm scheduled for $minutes minute(s) from now");
  }
}
