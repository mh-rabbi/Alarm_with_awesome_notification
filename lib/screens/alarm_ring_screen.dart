// ==================== FILE 7: alarm_ring_screen.dart ====================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/notification_service.dart';


class AlarmRingScreen extends StatefulWidget {
  const AlarmRingScreen({Key? key}) : super(key: key);

  @override
  State<AlarmRingScreen> createState() => _AlarmRingScreenState();
}

class _AlarmRingScreenState extends State<AlarmRingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  String alarmId = '';
  String title = 'Medicine Reminder';
  String body = 'Time to take your medicine';

  @override
  void initState() {
    super.initState();

    // Get arguments passed from notification
    final arguments = Get.arguments as Map<String, dynamic>?;
    if (arguments != null) {
      alarmId = arguments['alarmId'] ?? '';
      title = arguments['title'] ?? 'Medicine Reminder';
      body = arguments['body'] ?? 'Time to take your medicine';
    }

    // Setup pulsing animation for alarm
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red[50],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Pulsing alarm icon
              ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.5),
                        blurRadius: 30,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.alarm,
                    size: 80,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Alarm title
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),

              // Alarm body/details
              Text(
                body,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 60),

              // Stop Alarm Button
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: _stopAlarm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 5,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.stop_circle, size: 30),
                      SizedBox(width: 12),
                      Text(
                        'Stop Alarm',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Snooze Button
              SizedBox(
                width: double.infinity,
                height: 60,
                child: OutlinedButton(
                  onPressed: _snoozeAlarm,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.orange,
                    side: const BorderSide(color: Colors.orange, width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.snooze, size: 30),
                      SizedBox(width: 12),
                      Text(
                        'Snooze 5 Minutes',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Stop the alarm and dismiss notification
  void _stopAlarm() async {
    if (alarmId.isNotEmpty) {
      await NotificationService.cancelAlarm(int.parse(alarmId));
    }

    Get.snackbar(
      'Alarm Stopped',
      'Medicine reminder has been stopped',
      backgroundColor: Colors.green,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 2),
    );

    // Navigate back to home
    Get.offAllNamed('/home');
  }

  // Snooze the alarm for 5 minutes
  void _snoozeAlarm() async {
    if (alarmId.isNotEmpty) {
      final snoozeTime = DateTime.now().add(const Duration(minutes: 5));

      await NotificationService.scheduleAlarm(
        id: int.parse(alarmId),
        title: title,
        body: '$body (Snoozed)',
        scheduledTime: snoozeTime,
      );

      Get.snackbar(
        'Alarm Snoozed',
        'Reminder will ring again in 5 minutes',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );
    }

    // Navigate back to home
    Get.offAllNamed('/home');
  }
}