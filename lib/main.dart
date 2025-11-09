// ==================== MAIN ENTRY POINT ====================
// This is the starting point of the Flutter application
// Initializes all services before running the app

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:medicine_notifier/utils/notification_service.dart';

// Import screens
import 'screens/home_screen.dart';
import 'screens/add_alarm_screen.dart';
import 'screens/alarm_ring_screen.dart';

// Import controllers
import 'controllers/alarm_controller.dart';

// Import services

/// Main function - Entry point of the application
/// Runs before the app starts to initialize required services
void main() async {
  // Ensure Flutter binding is initialized before using platform channels
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Awesome Notifications (similar to flutter_local_notifications initialize)
  // This sets up notification channels with iOS sound configuration
  await NotificationService.initialize();

  // Initialize GetX AlarmController as a permanent service
  // This ensures the controller stays in memory throughout app lifecycle
  Get.put(AlarmController(), permanent: true);

  // Run the application
  runApp(const MedicineReminderApp());
}

/// Root widget of the application
/// Sets up GetX navigation and notification listeners
class MedicineReminderApp extends StatefulWidget {
  const MedicineReminderApp({Key? key}) : super(key: key);

  @override
  State<MedicineReminderApp> createState() => _MedicineReminderAppState();
}

class _MedicineReminderAppState extends State<MedicineReminderApp> {
  @override
  void initState() {
    super.initState();

    // Setup Awesome Notifications listeners
    // This is equivalent to onDidReceiveNotificationResponse in flutter_local_notifications
    // Handles notification taps and action button presses
    AwesomeNotifications().setListeners(
      // Called when user taps notification or action button
      onActionReceivedMethod: NotificationService.onActionReceivedMethod,

      // Called when notification is created (scheduled)
      onNotificationCreatedMethod: NotificationService.onNotificationCreatedMethod,

      // Called when notification is displayed on screen
      onNotificationDisplayedMethod: NotificationService.onNotificationDisplayedMethod,

      // Called when notification is dismissed
      onDismissActionReceivedMethod: NotificationService.onDismissActionReceivedMethod,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      // App configuration
      title: 'Medicine Reminder',
      debugShowCheckedModeBanner: false,

      // App theme
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: true,
        ),
      ),

      // Initial route (home screen)
      home: const HomeScreen(),

      // Named routes for navigation using GetX
      getPages: [
        GetPage(name: '/home', page: () => const HomeScreen()),
        GetPage(name: '/add-alarm', page: () => const AddAlarmScreen()),
        GetPage(name: '/alarm-ring', page: () => const AlarmRingScreen()),
      ],
    );
  }
}