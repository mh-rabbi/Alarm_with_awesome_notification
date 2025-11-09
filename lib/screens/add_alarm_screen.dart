

// ==================== FILE 6: add_alarm_screen.dart ====================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/alarm_controller.dart';
import '../models/alarm_model.dart';

class AddAlarmScreen extends StatefulWidget {
  const AddAlarmScreen({Key? key}) : super(key: key);

  @override
  State<AddAlarmScreen> createState() => _AddAlarmScreenState();
}

class _AddAlarmScreenState extends State<AddAlarmScreen> {
  final _formKey = GlobalKey<FormState>();
  final AlarmController controller = Get.find();

  // Form fields
  final TextEditingController nameController = TextEditingController();
  final TextEditingController dosageController = TextEditingController();
  final TextEditingController instructionsController = TextEditingController();
  final TextEditingController pillCountController = TextEditingController(text: '10');

  String selectedType = 'Tablet';
  String selectedTimes = '1';
  String selectedFrequency = 'Daily';
  TimeOfDay selectedTime = TimeOfDay.now();
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now().add(const Duration(days: 30));
  Color selectedColor = Colors.blue;

  // Available options
  final List<String> medicineTypes = ['Tablet', 'Capsule', 'Syrup', 'Injection', 'Drops', 'Inhaler'];
  final List<String> timesOptions = ['1', '2', '3', '4'];
  final List<String> frequencyOptions = ['Daily', 'Weekly', 'Monthly', 'needed'];
  final List<Color> colorOptions = [
    Colors.blue,
    Colors.red,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
    Colors.pink,
    Colors.amber,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Medicine Reminder'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Get.back(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Medicine Name
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Medicine Name *',
                prefixIcon: Icon(Icons.medication),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter medicine name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Dosage
            TextFormField(
              controller: dosageController,
              decoration: const InputDecoration(
                labelText: 'Dosage *',
                hintText: 'e.g., 500mg, 1 tablet, 5ml',
                prefixIcon: Icon(Icons.local_pharmacy),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter dosage';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Medicine Type
            DropdownButtonFormField<String>(
              value: selectedType,
              decoration: const InputDecoration(
                labelText: 'Medicine Type',
                prefixIcon: Icon(Icons.medical_services),
                border: OutlineInputBorder(),
              ),
              items: medicineTypes.map((type) {
                return DropdownMenuItem(value: type, child: Text(type));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedType = value!;
                });
              },
            ),
            const SizedBox(height: 16),

            // Times per day and Frequency
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    alignment: Alignment.centerLeft,
                    value: selectedTimes,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.all(10),
                      labelText: 'Times/Day',
                      prefixIcon: Icon(Icons.repeat,size: 16,),
                      border: OutlineInputBorder(),

                    ),
                    items: timesOptions.map((times) {
                      return DropdownMenuItem(value: times, child: Text(times));
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedTimes = value!;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(

                    value: selectedFrequency,
                    decoration: const InputDecoration(
                      labelText: 'Frequency',
                      prefixIcon: Icon(Icons.calendar_today),
                      border: OutlineInputBorder(),
                    ),
                    items: frequencyOptions.map((freq) {
                      return DropdownMenuItem(value: freq, child: Text(freq));
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedFrequency = value!;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Pill Count
            TextFormField(
              controller: pillCountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Pill Count',
                prefixIcon: Icon(Icons.confirmation_number),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Intake Time
            ListTile(
              title: const Text('Intake Time'),
              subtitle: Text(selectedTime.format(context)),
              leading: const Icon(Icons.access_time),
              trailing: const Icon(Icons.chevron_right),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: Colors.grey[300]!),
              ),
              onTap: () async {
                final TimeOfDay? picked = await showTimePicker(
                  context: context,
                  initialTime: selectedTime,
                );
                if (picked != null) {
                  setState(() {
                    selectedTime = picked;
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            // Start Date
            ListTile(
              title: const Text('Start Date'),
              subtitle: Text(_formatDate(startDate)),
              leading: const Icon(Icons.calendar_today),
              trailing: const Icon(Icons.chevron_right),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: Colors.grey[300]!),
              ),
              onTap: () async {
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: startDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (picked != null) {
                  setState(() {
                    startDate = picked;
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            // End Date
            ListTile(
              title: const Text('End Date'),
              subtitle: Text(_formatDate(endDate)),
              leading: const Icon(Icons.event),
              trailing: const Icon(Icons.chevron_right),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: Colors.grey[300]!),
              ),
              onTap: () async {
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: endDate,
                  firstDate: startDate,
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (picked != null) {
                  setState(() {
                    endDate = picked;
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            // Color Picker
            const Text(
              'Reminder Color',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: colorOptions.map((color) {
                final isSelected = color == selectedColor;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedColor = color;
                    });
                  },
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? Colors.black : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Instructions
            TextFormField(
              controller: instructionsController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Instructions (Optional)',
                hintText: 'e.g., Take after meal, Avoid alcohol',
                prefixIcon: Icon(Icons.note),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),

            // Save Button
            ElevatedButton(
              onPressed: _saveAlarm,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Save Reminder',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Save alarm to database
  void _saveAlarm() async {
    if (_formKey.currentState!.validate()) {
      final alarm = AlarmModel(
        name: nameController.text.trim(),
        dosage: dosageController.text.trim(),
        type: selectedType,
        times: selectedTimes,
        frequency: selectedFrequency,
        pillCount: int.tryParse(pillCountController.text) ?? 10,
        instructions: instructionsController.text.trim(),
        intakeTime: '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
        color: _colorToHex(selectedColor),
        isActive: 1,
        startDate: _formatDate(startDate),
        endDate: _formatDate(endDate),
      );

      final result = await controller.addAlarm(alarm);

      if (result != null) {
        Get.back(); // Return to home screen
      }
    }
  }

  // Format date
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // Convert Color to hex string
  String _colorToHex(Color color) {
    return color.value.toRadixString(16).substring(2).toUpperCase();
  }

  @override
  void dispose() {
    nameController.dispose();
    dosageController.dispose();
    instructionsController.dispose();
    pillCountController.dispose();
    super.dispose();
  }
}