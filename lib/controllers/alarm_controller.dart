// ==================== ALARM CONTROLLER ====================
// GetX controller for managing medicine reminder alarms
// Handles database operations and notification scheduling

import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/alarm_model.dart';
import '../utils/notification_service.dart';

class AlarmController extends GetxController {
  // ==================== OBSERVABLE STATE ====================

  // Observable list of alarms - UI automatically updates when this changes
  var alarms = <AlarmModel>[].obs;

  // Loading state indicator for showing progress indicators in UI
  var isLoading = false.obs;

  // ==================== DATABASE CONFIGURATION ====================

  // SQLite database instance
  Database? _database;

  // Database configuration constants
  static const String _databaseName = 'medicine_alarms.db';
  static const int _databaseVersion = 1;
  static const String _tableName = 'alarms';

  // ==================== INITIALIZATION ====================

  @override
  void onInit() {
    super.onInit();
    // Initialize database when controller is created
    _initDatabase();
  }

  /// Initialize SQLite database
  /// Creates database and table if they don't exist
  Future<void> _initDatabase() async {
    try {
      isLoading.value = true;

      // Get the default database location for the platform
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, _databaseName);

      // Open database (creates if doesn't exist)
      _database = await openDatabase(
        path,
        version: _databaseVersion,
        onCreate: _createDatabase,  // Called when database is created first time
      );

      // Load all existing alarms from database
      await fetchAlarms();
    } catch (e) {
      Get.snackbar('Database Error', 'Failed to initialize: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Create database table structure
  /// Called automatically when database is first created
  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        dosage TEXT NOT NULL,
        type TEXT NOT NULL,
        times TEXT NOT NULL,
        frequency TEXT NOT NULL,
        pillCount INTEGER NOT NULL,
        instructions TEXT,
        intakeTime TEXT NOT NULL,
        color TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1,
        startDate TEXT NOT NULL,
        endDate TEXT NOT NULL
      )
    ''');
  }

  /// Get database instance
  /// Ensures database is initialized before returning
  Future<Database> get database async {
    if (_database != null) return _database!;
    await _initDatabase();
    return _database!;
  }

  // ==================== CRUD OPERATIONS ====================

  /// CREATE: Add new medicine reminder alarm
  /// Saves to database and schedules iOS/Android notification
  Future<int?> addAlarm(AlarmModel alarm) async {
    try {
      final db = await database;

      // Insert alarm into database and get the generated ID
      final id = await db.insert(_tableName, alarm.toMap());

      // Schedule notification for this alarm
      // Similar to flutterLocalNotificationsPlugin.zonedSchedule()
      await _scheduleNotificationForAlarm(alarm.copyWith(id: id));

      // Refresh alarm list to update UI
      await fetchAlarms();

      Get.snackbar(
        'Success',
        'Medicine reminder added successfully',
        snackPosition: SnackPosition.BOTTOM,
      );

      return id;
    } catch (e) {
      Get.snackbar('Error', 'Failed to add alarm: $e');
      return null;
    }
  }

  /// READ: Fetch all alarms from database
  /// Updates the observable list which automatically updates UI
  Future<void> fetchAlarms() async {
    try {
      isLoading.value = true;
      final db = await database;

      // Query all alarms from database, ordered by ID (newest first)
      final List<Map<String, dynamic>> maps = await db.query(
        _tableName,
        orderBy: 'id DESC',
      );

      // Convert database maps to AlarmModel objects
      alarms.value = maps.map((map) => AlarmModel.fromMap(map)).toList();
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch alarms: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// READ: Get single alarm by ID
  Future<AlarmModel?> getAlarmById(int id) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        _tableName,
        where: 'id = ?',
        whereArgs: [id],
      );

      if (maps.isNotEmpty) {
        return AlarmModel.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      Get.snackbar('Error', 'Failed to get alarm: $e');
      return null;
    }
  }

  /// UPDATE: Modify existing alarm
  /// Updates database and reschedules notification
  Future<bool> updateAlarm(AlarmModel alarm) async {
    try {
      final db = await database;

      // Update alarm in database
      await db.update(
        _tableName,
        alarm.toMap(),
        where: 'id = ?',
        whereArgs: [alarm.id],
      );

      // Cancel old notification and schedule new one if alarm is active
      if (alarm.id != null) {
        await NotificationService.cancelAlarm(alarm.id!);

        if (alarm.isActive == 1) {
          await _scheduleNotificationForAlarm(alarm);
        }
      }

      // Refresh alarm list
      await fetchAlarms();

      Get.snackbar(
        'Success',
        'Medicine reminder updated',
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update alarm: $e');
      return false;
    }
  }

  /// DELETE: Remove alarm from database
  /// Also cancels scheduled notification
  Future<bool> deleteAlarm(int id) async {
    try {
      final db = await database;

      // Delete from database
      await db.delete(
        _tableName,
        where: 'id = ?',
        whereArgs: [id],
      );

      // Cancel the scheduled notification
      await NotificationService.cancelAlarm(id);

      // Refresh alarm list
      await fetchAlarms();

      Get.snackbar(
        'Success',
        'Medicine reminder deleted',
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete alarm: $e');
      return false;
    }
  }

  /// Toggle alarm active/inactive status
  /// When toggled off, cancels notification. When toggled on, reschedules it.
  Future<void> toggleAlarmStatus(AlarmModel alarm) async {
    final updatedAlarm = alarm.copyWith(
      isActive: alarm.isActive == 1 ? 0 : 1,
    );
    await updateAlarm(updatedAlarm);
  }

  // ==================== NOTIFICATION SCHEDULING ====================

  /// Schedule iOS/Android notification for an alarm
  /// Similar to zonedSchedule() in flutter_local_notifications
  Future<void> _scheduleNotificationForAlarm(AlarmModel alarm) async {
    if (alarm.id == null) return;

    // Parse intake time from HH:mm format
    final intakeTimeParts = alarm.intakeTime.split(':');
    if (intakeTimeParts.length != 2) return;

    final now = DateTime.now();

    // Create scheduled DateTime for today at the specified time
    var scheduledTime = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(intakeTimeParts[0]), // hour
      int.parse(intakeTimeParts[1]), // minute
    );

    // If time has already passed today, schedule for tomorrow
    // Similar to the isBefore check in flutter_local_notifications
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    // Schedule the notification
    // This will trigger at the exact scheduled time with custom sound
    await NotificationService.scheduleAlarm(
      id: alarm.id!,
      title: '💊 ${alarm.name}',
      body: _buildNotificationBody(alarm),
      scheduledTime: scheduledTime,
      payload: {
        'alarmId': alarm.id.toString(),
        'name': alarm.name,
        'dosage': alarm.dosage,
      },
    );
  }

  /// Build notification body text with alarm details
  String _buildNotificationBody(AlarmModel alarm) {
    final parts = <String>[
      '${alarm.dosage} - ${alarm.type}',
      if (alarm.instructions.isNotEmpty) alarm.instructions,
    ];
    return parts.join('\n');
  }

  // ==================== UTILITY METHODS ====================

  /// Reschedule all active alarms
  /// Useful after device reboot or app reinstall
  Future<void> rescheduleAllAlarms() async {
    try {
      await fetchAlarms();

      int rescheduled = 0;
      for (var alarm in alarms) {
        if (alarm.isActive == 1 && alarm.id != null) {
          await _scheduleNotificationForAlarm(alarm);
          rescheduled++;
        }
      }

      Get.snackbar(
        'Success',
        '$rescheduled active alarm(s) rescheduled',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to reschedule alarms: $e');
    }
  }

  /// Delete all alarms from database and cancel all notifications
  Future<void> deleteAllAlarms() async {
    try {
      final db = await database;

      // Delete all records
      await db.delete(_tableName);

      // Cancel all scheduled notifications
      await NotificationService.cancelAllAlarms();

      // Clear the list
      alarms.clear();

      Get.snackbar(
        'Success',
        'All medicine reminders deleted',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete all alarms: $e');
    }
  }

  /// Create a test alarm for testing sound and notification
  Future<void> createTestAlarm() async {
    await NotificationService.scheduleTestAlarm();
  }

  @override
  void onClose() {
    // Close database connection when controller is disposed
    _database?.close();
    super.onClose();
  }
}