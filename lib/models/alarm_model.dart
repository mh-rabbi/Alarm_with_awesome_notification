// ==================== ALARM MODEL ====================
// Data model for medicine reminder alarms
// Handles conversion between Dart objects and SQLite database

class AlarmModel {
  // Database ID (null for new alarms not yet saved)
  final int? id;

  // Medicine information
  final String name;           // Medicine name (e.g., "Aspirin")
  final String dosage;         // Dosage amount (e.g., "500mg", "1 tablet")
  final String type;           // Medicine type (e.g., "Tablet", "Syrup")

  // Schedule information
  final String times;          // Times per day (e.g., "1", "2", "3")
  final String frequency;      // Frequency (e.g., "Daily", "Weekly")
  final String intakeTime;     // Time to take medicine (HH:mm format)
  final String startDate;      // Start date (DD/MM/YYYY format)
  final String endDate;        // End date (DD/MM/YYYY format)

  // Additional information
  final int pillCount;         // Number of pills remaining
  final String instructions;   // Special instructions (e.g., "Take after meal")
  final String color;          // Color code for UI (hex without #)
  final int isActive;          // Active status (1 = active, 0 = inactive)

  /// Constructor with required and optional parameters
  AlarmModel({
    this.id,
    required this.name,
    required this.dosage,
    required this.type,
    required this.times,
    required this.frequency,
    required this.pillCount,
    required this.instructions,
    required this.intakeTime,
    required this.color,
    required this.isActive,
    required this.startDate,
    required this.endDate,
  });

  /// Convert AlarmModel to Map for SQLite database storage
  /// Used when inserting or updating records in database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'type': type,
      'times': times,
      'frequency': frequency,
      'pillCount': pillCount,
      'instructions': instructions,
      'intakeTime': intakeTime,
      'color': color,
      'isActive': isActive,
      'startDate': startDate,
      'endDate': endDate,
    };
  }

  /// Create AlarmModel from Map (from SQLite database)
  /// Used when reading records from database
  factory AlarmModel.fromMap(Map<String, dynamic> map) {
    return AlarmModel(
      id: map['id'],
      name: map['name'],
      dosage: map['dosage'],
      type: map['type'],
      times: map['times'],
      frequency: map['frequency'],
      pillCount: map['pillCount'],
      instructions: map['instructions'],
      intakeTime: map['intakeTime'],
      color: map['color'],
      isActive: map['isActive'],
      startDate: map['startDate'],
      endDate: map['endDate'],
    );
  }

  /// Create a copy of this alarm with modified fields
  /// Used for updating specific fields without recreating entire object
  AlarmModel copyWith({
    int? id,
    String? name,
    String? dosage,
    String? type,
    String? times,
    String? frequency,
    int? pillCount,
    String? instructions,
    String? intakeTime,
    String? color,
    int? isActive,
    String? startDate,
    String? endDate,
  }) {
    return AlarmModel(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      type: type ?? this.type,
      times: times ?? this.times,
      frequency: frequency ?? this.frequency,
      pillCount: pillCount ?? this.pillCount,
      instructions: instructions ?? this.instructions,
      intakeTime: intakeTime ?? this.intakeTime,
      color: color ?? this.color,
      isActive: isActive ?? this.isActive,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }

  /// Convert alarm to readable string (for debugging)
  @override
  String toString() {
    return 'AlarmModel(id: $id, name: $name, time: $intakeTime, active: ${isActive == 1})';
  }
}