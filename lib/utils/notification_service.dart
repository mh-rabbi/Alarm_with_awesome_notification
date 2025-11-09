// ==================== NOTIFICATION SERVICE ====================
// Handles all notification operations for iOS and Android
// Configured to match flutter_local_notifications DarwinNotificationDetails behavior

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotificationService {
  // Channel key identifier for medicine alarms
  static const String _alarmChannelKey = 'medicine_alarm_channel';

  /// Initialize Awesome Notifications
  /// This is equivalent to flutter_local_notifications initialize() with DarwinInitializationSettings
  static Future<void> initialize() async {
    await AwesomeNotifications().initialize(
      // App icon (null uses default app icon)
      null,

      // Notification channels configuration
      // This is similar to DarwinNotificationDetails in flutter_local_notifications
      [
        NotificationChannel(
          channelKey: _alarmChannelKey,
          channelName: 'Medicine Alarms',
          channelDescription: 'Notifications for medicine reminders',

          // iOS: Maximum importance for alarm-style notifications
          // Equivalent to presentAlert: true
          importance: NotificationImportance.Max,

          // iOS: Enable sound playback
          // Equivalent to presentSound: true in DarwinNotificationDetails
          playSound: true,

          // iOS: Custom sound file configuration
          // Similar to: sound: 'alarm_sound.aiff'
          // Uses alarm_sound.caf for iOS (must be in Xcode Runner folder)
          // Uses alarm_sound.wav for Android (must be in res/raw folder)
          soundSource: 'resource://raw/alarm_sound',

          // iOS: Use alarm ringtone type for proper sound behavior
          defaultRingtoneType: DefaultRingtoneType.Alarm,

          // iOS: Show app badge
          // Equivalent to presentBadge in DarwinNotificationDetails
          channelShowBadge: true,

          // Additional settings for better alarm behavior
          enableVibration: true,
          vibrationPattern: highVibrationPattern,

          // iOS: Make notification persistent (harder to dismiss accidentally)
          locked: true,

          // iOS: Show notification even when app is in foreground
          onlyAlertOnce: false,

          // Default notification color
          defaultColor: const Color(0xFF9D50DD),
          ledColor: Colors.white,
        ),
      ],

      // Debug mode (disable in production)
      debug: true,
    );

    // Request notification permissions from user
    // This shows the system permission dialog on first launch
    await requestPermissions();
  }

  /// Request notification permissions from iOS/Android
  /// Shows system permission dialog if not already granted
  static Future<bool> requestPermissions() async {
    // Check if notifications are already allowed
    bool isAllowed = await AwesomeNotifications().isNotificationAllowed();

    if (!isAllowed) {
      // Request permission with all notification types
      isAllowed = await AwesomeNotifications().requestPermissionToSendNotifications(
        permissions: [
          NotificationPermission.Alert,      // Show alerts/banners
          NotificationPermission.Sound,      // Play sounds
          NotificationPermission.Badge,      // Update app badge
          NotificationPermission.Vibration,  // Vibrate device
          NotificationPermission.Light,      // LED notification light
        ],
      );
    }

    return isAllowed;
  }

  /// Schedule a medicine reminder alarm
  /// Similar to flutterLocalNotificationsPlugin.zonedSchedule()
  ///
  /// Parameters:
  /// - [id]: Unique identifier for the alarm
  /// - [title]: Notification title
  /// - [body]: Notification body text
  /// - [scheduledTime]: When the notification should trigger
  /// - [payload]: Optional data to pass with notification
  static Future<void> scheduleAlarm({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    Map<String, String>? payload,
  }) async {
    // Ensure notification permissions are granted
    bool isAllowed = await AwesomeNotifications().isNotificationAllowed();
    if (!isAllowed) {
      isAllowed = await requestPermissions();
      if (!isAllowed) {
        Get.snackbar(
          'Permission Required',
          'Please enable notifications in Settings',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
    }

    // Prepare payload with alarm metadata
    final Map<String, String> notificationPayload = {
      'alarmId': id.toString(),
      'action': 'ALARM',
      ...?payload,
    };

    // Create and schedule the notification
    // This is equivalent to zonedSchedule() in flutter_local_notifications
    await AwesomeNotifications().createNotification(
      // Notification content configuration
      content: NotificationContent(
        id: id,                                   // Notification ID
        channelKey: _alarmChannelKey,            // Channel to use
        title: title,                            // Notification title
        body: body,                              // Notification body
        category: NotificationCategory.Alarm,    // iOS: Categorize as alarm
        wakeUpScreen: true,                      // iOS: Wake up screen when triggered
        fullScreenIntent: true,                  // iOS: Show as full screen on lock screen
        autoDismissible: false,                  // iOS: Prevent auto-dismiss
        backgroundColor: const Color(0xFF9D50DD),
        payload: notificationPayload,            // Data passed with notification

        // iOS: Critical alert settings (bypasses Do Not Disturb)
        // Note: Requires special entitlement from Apple
        criticalAlert: true,

        // Show notification in foreground
        displayOnForeground: true,
        displayOnBackground: true,
      ),

      // Action buttons on notification
      // These appear when notification is expanded
      actionButtons: [
        NotificationActionButton(
          key: 'STOP',
          label: 'Stop Alarm',
          color: Colors.red,
          actionType: ActionType.Default,
        ),
        NotificationActionButton(
          key: 'SNOOZE',
          label: 'Snooze 5 min',
          color: Colors.orange,
          actionType: ActionType.Default,
        ),
      ],

      // Schedule configuration
      // Equivalent to zonedSchedule parameters in flutter_local_notifications
      schedule: NotificationCalendar.fromDate(
        date: scheduledTime,
        allowWhileIdle: true,    // Allow notification while device is idle (battery saver)
        preciseAlarm: true,      // Use precise alarm timing (required for exact time)
      ),
    );

    debugPrint('✅ Alarm scheduled for: $scheduledTime with ID: $id');
  }

  /// Cancel a specific alarm by ID
  static Future<void> cancelAlarm(int id) async {
    await AwesomeNotifications().cancel(id);
    debugPrint('🗑️ Alarm cancelled: $id');
  }

  /// Cancel all scheduled alarms
  static Future<void> cancelAllAlarms() async {
    await AwesomeNotifications().cancelAll();
    debugPrint('🗑️ All alarms cancelled');
  }

  /// Get list of all scheduled notifications
  static Future<List<NotificationModel>> getAllScheduled() async {
    return await AwesomeNotifications().listScheduledNotifications();
  }

  // ==================== NOTIFICATION CALLBACKS ====================

  /// Callback when notification is created (scheduled)
  @pragma('vm:entry-point')
  static Future<void> onNotificationCreatedMethod(
      ReceivedNotification receivedNotification) async {
    debugPrint('📅 Notification created: ${receivedNotification.id}');
  }

  /// Callback when notification is displayed to user
  /// This is when the alarm actually triggers and shows on screen
  @pragma('vm:entry-point')
  static Future<void> onNotificationDisplayedMethod(
      ReceivedNotification receivedNotification) async {
    debugPrint('📱 Notification displayed: ${receivedNotification.id}');
    debugPrint('🔊 Sound should be playing now');
  }

  /// Callback when notification is dismissed
  @pragma('vm:entry-point')
  static Future<void> onDismissActionReceivedMethod(
      ReceivedAction receivedAction) async {
    debugPrint('❌ Notification dismissed: ${receivedAction.id}');
  }

  /// Main callback when user interacts with notification
  /// Equivalent to onDidReceiveNotificationResponse in flutter_local_notifications
  /// Handles notification taps and action button presses
  @pragma('vm:entry-point')
  static Future<void> onActionReceivedMethod(
      ReceivedAction receivedAction) async {
    debugPrint('🔔 Action received: ${receivedAction.buttonKeyPressed}');

    // Extract alarm data from payload
    final String? alarmId = receivedAction.payload?['alarmId'];
    final String title = receivedAction.title ?? 'Medicine Reminder';
    final String body = receivedAction.body ?? 'Time to take your medicine';

    // Handle different actions
    if (receivedAction.buttonKeyPressed == 'STOP') {
      // STOP button pressed - cancel the alarm
      debugPrint('🛑 Stop button pressed');

      if (alarmId != null) {
        await cancelAlarm(int.parse(alarmId));
      }

      Get.snackbar(
        '✅ Alarm Stopped',
        'Medicine reminder has been stopped',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );
    }
    else if (receivedAction.buttonKeyPressed == 'SNOOZE') {
      // SNOOZE button pressed - reschedule for 5 minutes later
      debugPrint('😴 Snooze button pressed');

      if (alarmId != null) {
        final snoozeTime = DateTime.now().add(const Duration(minutes: 5));

        await scheduleAlarm(
          id: int.parse(alarmId),
          title: title,
          body: '$body (Snoozed)',
          scheduledTime: snoozeTime,
        );

        Get.snackbar(
          '😴 Alarm Snoozed',
          'Reminder will ring again in 5 minutes',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 2),
        );
      }
    }
    else {
      // Notification body tapped - navigate to alarm ring screen
      // This is equivalent to checking payload == 'ALARM' in flutter_local_notifications
      debugPrint('👆 Notification tapped');

      Get.toNamed(
        '/alarm-ring',
        arguments: {
          'alarmId': alarmId,
          'title': title,
          'body': body,
        },
      );
    }
  }

  /// Schedule a test alarm (triggers in 5 seconds)
  /// Useful for testing sound and notification behavior
  static Future<void> scheduleTestAlarm() async {
    final testTime = DateTime.now().add(const Duration(seconds: 5));

    await scheduleAlarm(
      id: 999999,
      title: '🧪 Test Alarm',
      body: 'Testing custom sound and notification',
      scheduledTime: testTime,
    );

    Get.snackbar(
      'Test Alarm Scheduled',
      'Will trigger in 5 seconds',
      backgroundColor: Colors.blue,
      colorText: Colors.white,
    );
  }
}