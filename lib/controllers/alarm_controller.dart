import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/alarm_model.dart';
import '../utils/notification_service.dart';


class AlarmController extends GetxController {
  // Observable list of alarms (reactive)
  var alarms = <AlarmModel>[].obs;
  var isLoading = false.obs;

  // Database instance
  Database? _database;

  // Database name and version
  static const String _databaseName = 'medicine_alarms.db';
  static const int _databaseVersion = 1;
  static const String _tableName = 'alarms';

  @override
  void onInit() {
    super.onInit();
    _initDatabase();
  }

  // Initialize SQLite database
  Future<void> _initDatabase() async {
    try {
      isLoading.value = true;
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, _databaseName);

      _database = await openDatabase(
        path,
        version: _databaseVersion,
        onCreate: _createDatabase,
      );

      // Load all alarms after database initialization
      await fetchAlarms();
    } catch (e) {
      Get.snackbar('Error', 'Failed to initialize database: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Create database table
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

  // Get database instance
  Future<Database> get database async {
    if (_database != null) return _database!;
    await _initDatabase();
    return _database!;
  }

  // CRUD Operations

  // Create: Add new alarm
  Future<int?> addAlarm(AlarmModel alarm) async {
    try {
      final db = await database;
      final id = await db.insert(_tableName, alarm.toMap());

      // Schedule notification
      await _scheduleNotificationForAlarm(alarm.copyWith(id: id));

      // Refresh alarm list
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

  // Read: Fetch all alarms from database
  Future<void> fetchAlarms() async {
    try {
      isLoading.value = true;
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        _tableName,
        orderBy: 'id DESC',
      );

      alarms.value = maps.map((map) => AlarmModel.fromMap(map)).toList();
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch alarms: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Read: Get single alarm by ID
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

  // Update: Modify existing alarm
  Future<bool> updateAlarm(AlarmModel alarm) async {
    try {
      final db = await database;
      await db.update(
        _tableName,
        alarm.toMap(),
        where: 'id = ?',
        whereArgs: [alarm.id],
      );

      // Cancel old notification and schedule new one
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

  // Delete: Remove alarm
  Future<bool> deleteAlarm(int id) async {
    try {
      final db = await database;
      await db.delete(
        _tableName,
        where: 'id = ?',
        whereArgs: [id],
      );

      // Cancel the notification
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

  // Toggle alarm active status
  Future<void> toggleAlarmStatus(AlarmModel alarm) async {
    final updatedAlarm = alarm.copyWith(
      isActive: alarm.isActive == 1 ? 0 : 1,
    );
    await updateAlarm(updatedAlarm);
  }

  // Schedule notification for an alarm
  Future<void> _scheduleNotificationForAlarm(AlarmModel alarm) async {
    if (alarm.id == null) return;

    // Parse intake time to DateTime
    final intakeTimeParts = alarm.intakeTime.split(':');
    if (intakeTimeParts.length != 2) return;

    final now = DateTime.now();
    var scheduledTime = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(intakeTimeParts[0]),
      int.parse(intakeTimeParts[1]),
    );

    // If the time has passed today, schedule for tomorrow
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    await NotificationService.scheduleAlarm(
      id: alarm.id!,
      title: '💊 ${alarm.name}',
      body: '${alarm.dosage} - ${alarm.type}\n${alarm.instructions}',
      scheduledTime: scheduledTime,
    );
  }

  // Reschedule all active alarms (useful after reboot)
  Future<void> rescheduleAllAlarms() async {
    try {
      await fetchAlarms();
      for (var alarm in alarms) {
        if (alarm.isActive == 1 && alarm.id != null) {
          await _scheduleNotificationForAlarm(alarm);
        }
      }
      Get.snackbar('Success', 'All active alarms rescheduled');
    } catch (e) {
      Get.snackbar('Error', 'Failed to reschedule alarms: $e');
    }
  }

  // Delete all alarms
  Future<void> deleteAllAlarms() async {
    try {
      final db = await database;
      await db.delete(_tableName);
      await NotificationService.cancelAllAlarms();
      alarms.clear();
      Get.snackbar('Success', 'All medicine reminders deleted');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete all alarms: $e');
    }
  }

  @override
  void onClose() {
    _database?.close();
    super.onClose();
  }
}