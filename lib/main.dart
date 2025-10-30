// ==================== FILE 1: main.dart ====================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'controllers/alarm_controller.dart';
import 'screens/alarm_ring_screen.dart';
import 'screens/home_screen.dart';
import 'utils/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Awesome Notifications
  await NotificationService.initialize();

  // Initialize GetX controller
  Get.put(AlarmController());

  runApp(const MedicineReminderApp());
}

class MedicineReminderApp extends StatefulWidget {
  const MedicineReminderApp({Key? key}) : super(key: key);

  @override
  State<MedicineReminderApp> createState() => _MedicineReminderAppState();
}

class _MedicineReminderAppState extends State<MedicineReminderApp> {
  @override
  void initState() {
    super.initState();

    // Listen to notification actions (when user taps notification)
    AwesomeNotifications().setListeners(
      onActionReceivedMethod: NotificationService.onActionReceivedMethod,
      onNotificationCreatedMethod: NotificationService.onNotificationCreatedMethod,
      onNotificationDisplayedMethod: NotificationService.onNotificationDisplayedMethod,
      onDismissActionReceivedMethod: NotificationService.onDismissActionReceivedMethod,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Medicine Reminder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: true,
        ),
      ),
      home: const HomeScreen(),
      // Named routes for navigation
      getPages: [
        GetPage(name: '/home', page: () => const HomeScreen()),
        GetPage(name: '/alarm-ring', page: () => const AlarmRingScreen()),
      ],
    );
  }
}