class AlarmModel {
  final int? id;
  final String name;
  final String dosage;
  final String type;
  final String times;
  final String frequency;
  final int pillCount;
  final String instructions;
  final String intakeTime;
  final String color;
  final int isActive;
  final String startDate;
  final String endDate;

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

  // Convert AlarmModel to Map for SQLite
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

  // Convert Map to AlarmModel from SQLite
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

  // Copy with method for updating fields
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
}