import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotificationService {
  // Initialize Awesome Notifications with channel configuration
  static Future<void> initialize() async {
    await AwesomeNotifications().initialize(
      // App icon (you can use null for default)
      null,
      [
        NotificationChannel(
          channelKey: 'alarm_channel',
          channelName: 'Medicine Alarms',
          channelDescription: 'Channel for medicine reminder alarms',
          defaultColor: const Color(0xFF9D50DD),
          ledColor: Colors.white,
          importance: NotificationImportance.Max,
          channelShowBadge: true,
          locked: true, // Non-dismissible notification
          defaultRingtoneType: DefaultRingtoneType.Alarm,
          // Enable vibration pattern
          enableVibration: true,
          vibrationPattern: highVibrationPattern,
          // Play sound
          playSound: true,
          soundSource: 'resource://raw/alarm_sound', // Custom sound (place in android/app/src/main/res/raw/)
          // Full-screen intent for showing when locked
          criticalAlerts: true,
        ),
      ],
      debug: true,
    );

    // Request permissions
    await requestPermissions();
  }

  // Request notification permissions
  static Future<bool> requestPermissions() async {
    bool isAllowed = await AwesomeNotifications().isNotificationAllowed();
    if (!isAllowed) {
      isAllowed = await AwesomeNotifications().requestPermissionToSendNotifications();
    }

    // Request exact alarm permission for Android 12+
    if (isAllowed) {
      await AwesomeNotifications().isNotificationAllowed();
    }

    return isAllowed;
  }

  // Schedule a medicine reminder notification
  static Future<void> scheduleAlarm({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    // Ensure notification permission
    bool isAllowed = await AwesomeNotifications().isNotificationAllowed();
    if (!isAllowed) {
      isAllowed = await requestPermissions();
      if (!isAllowed) return;
    }

    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: id,
        channelKey: 'alarm_channel',
        title: title,
        body: body,
        category: NotificationCategory.Alarm,
        notificationLayout: NotificationLayout.Default,
        wakeUpScreen: true,
        fullScreenIntent: true,
        autoDismissible: false,
        backgroundColor: const Color(0xFF9D50DD),
        payload: {'alarmId': id.toString(), 'action': 'ring'},
        criticalAlert: true,
      ),
      actionButtons: [
        NotificationActionButton(
          key: 'STOP',
          label: 'Stop Alarm',
          actionType: ActionType.Default,
          color: Colors.red,
        ),
        NotificationActionButton(
          key: 'SNOOZE',
          label: 'Snooze 5 min',
          actionType: ActionType.Default,
          color: Colors.orange,
        ),
      ],
      schedule: NotificationCalendar.fromDate(
        date: scheduledTime,
        allowWhileIdle: true,
        preciseAlarm: true,
      ),
    );
  }

  // Cancel a specific alarm
  static Future<void> cancelAlarm(int id) async {
    await AwesomeNotifications().cancel(id);
  }

  // Cancel all alarms
  static Future<void> cancelAllAlarms() async {
    await AwesomeNotifications().cancelAll();
  }

  // Get list of all scheduled notifications
  static Future<List<NotificationModel>> getAllScheduled() async {
    return await AwesomeNotifications().listScheduledNotifications();
  }

  // Callback when notification is created
  @pragma('vm:entry-point')
  static Future<void> onNotificationCreatedMethod(
      ReceivedNotification receivedNotification) async {
    debugPrint('Notification Created: ${receivedNotification.id}');
  }

  // Callback when notification is displayed
  @pragma('vm:entry-point')
  static Future<void> onNotificationDisplayedMethod(
      ReceivedNotification receivedNotification) async {
    debugPrint('Notification Displayed: ${receivedNotification.id}');
  }

  // Callback when notification is dismissed
  @pragma('vm:entry-point')
  static Future<void> onDismissActionReceivedMethod(
      ReceivedAction receivedAction) async {
    debugPrint('Notification Dismissed: ${receivedAction.id}');
  }

  // Main callback when user interacts with notification
  @pragma('vm:entry-point')
  static Future<void> onActionReceivedMethod(
      ReceivedAction receivedAction) async {
    debugPrint('Action Received: ${receivedAction.buttonKeyPressed}');

    // Get the alarm ID from payload
    final String? alarmId = receivedAction.payload?['alarmId'];

    // Handle different button actions
    if (receivedAction.buttonKeyPressed == 'STOP') {
      // Stop the alarm
      if (alarmId != null) {
        await cancelAlarm(int.parse(alarmId));
      }
      Get.snackbar(
        'Alarm Stopped',
        'Medicine reminder has been stopped',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } else if (receivedAction.buttonKeyPressed == 'SNOOZE') {
      // Snooze for 5 minutes
      if (alarmId != null) {
        final snoozeTime = DateTime.now().add(const Duration(minutes: 5));
        await scheduleAlarm(
          id: int.parse(alarmId),
          title: receivedAction.title ?? 'Medicine Reminder',
          body: receivedAction.body ?? 'Time to take your medicine (Snoozed)',
          scheduledTime: snoozeTime,
        );
        Get.snackbar(
          'Alarm Snoozed',
          'Reminder will ring again in 5 minutes',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
      }
    } else {
      // User tapped the notification body - navigate to alarm ring screen
      Get.toNamed(
        '/alarm-ring',
        arguments: {
          'alarmId': alarmId,
          'title': receivedAction.title ?? 'Medicine Reminder',
          'body': receivedAction.body ?? 'Time to take your medicine',
        },
      );
    }
  }
}