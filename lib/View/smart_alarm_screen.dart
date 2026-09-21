import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:azpire_new/cling_ble_service.dart';
import 'package:azpire_new/utils/app_color.dart';
import 'package:oktoast/oktoast.dart';

// ==========================================
// SMART ALARM MODEL
// ==========================================
class SmartAlarmModel {
  int hour;
  int minute;
  String name;
  int weekday; // Bitmask: bit0=Sun, bit1=Mon, ..., bit6=Sat
  bool repeatDaily;
  bool isEnable;

  static const int everyday = 127;
  static const int weekdays = 62;
  static const int maxAlarms = 32;

  SmartAlarmModel({
    required this.hour,
    required this.minute,
    this.name = 'Alarm',
    this.weekday = everyday,
    this.repeatDaily = true,
    this.isEnable = true,
  });

  String get repeatLabel {
    if (weekday == everyday) return 'Every day';
    if (weekday == weekdays) return 'Weekdays';
    if (weekday == 0) return 'Once';

    const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final List<String> selected = [];
    for (int i = 0; i < 7; i++) {
      if ((weekday & (1 << i)) != 0) {
        selected.add(days[i]);
      }
    }
    return selected.join(', ');
  }

  String get timeString =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
    'hour': hour,
    'minute': minute,
    'name': name,
    'weekday': weekday,
    'repeatDaily': repeatDaily,
    'isEnable': isEnable,
  };

  factory SmartAlarmModel.fromJson(Map<String, dynamic> json) =>
      SmartAlarmModel(
        hour: json['hour'] ?? 0,
        minute: json['minute'] ?? 0,
        name: json['name'] ?? 'Alarm',
        weekday: json['weekday'] ?? everyday,
        repeatDaily: json['repeatDaily'] ?? true,
        isEnable: json['isEnable'] ?? true,
      );
}

// ==========================================
// MAIN SMART ALARM LIST SCREEN
// ==========================================
class SmartAlarmScreen extends StatefulWidget {
  const SmartAlarmScreen({Key? key}) : super(key: key);

  @override
  State<SmartAlarmScreen> createState() => _SmartAlarmScreenState();
}

class _SmartAlarmScreenState extends State<SmartAlarmScreen> {
  List<SmartAlarmModel> _alarms = [];
  bool _isEditing = false;
  bool _isOclockAlarmOn = true; // For reference/design list display

  @override
  void initState() {
    super.initState();
    _loadAlarms();
  }

  Future<void> _loadAlarms() async {
    try {
      final jsonStr = await ClingBleService.loadAlarmsFromNative();
      final List<dynamic> decoded = jsonDecode(jsonStr);
      setState(() {
        _alarms = decoded.map((e) => SmartAlarmModel.fromJson(e)).toList();
      });
    } catch (e) {
      print("Error loading alarms: $e");
    }
  }

  Future<void> _saveAlarms() async {
    try {
      final jsonStr = jsonEncode(_alarms.map((e) => e.toJson()).toList());
      await ClingBleService.saveAlarmsToNative(jsonStr);
    } catch (e) {
      print("Error saving alarms: $e");
    }
  }

  Future<void> _toggleAlarm(int index, bool value) async {
    setState(() {
      _alarms[index].isEnable = value;
    });
    await _saveAlarms();
    showToast("Alarm updated", duration: const Duration(seconds: 1));
  }

  Future<void> _deleteAlarm(int index) async {
    setState(() {
      _alarms.removeAt(index);
    });
    await _saveAlarms();
    showToast("Alarm deleted", duration: const Duration(seconds: 1));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: AppColors.C_others, // Dark Blue #254a6c
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Reminder",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_alarm, color: Colors.white),
            onPressed: () async {
              if (_alarms.length >= SmartAlarmModel.maxAlarms) {
                showToast("Maximum alarm limit (32) reached");
                return;
              }
              final newAlarm = await Navigator.push<SmartAlarmModel>(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddEditAlarmScreen(),
                ),
              );
              if (newAlarm != null) {
                setState(() {
                  _alarms.add(newAlarm);
                });
                await _saveAlarms();
                showToast("Alarm set", duration: const Duration(seconds: 1));
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // o'clock alarm section (hourly chime)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "o'clock alarm",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87),
                    ),
                    CupertinoSwitch(
                      value: _isOclockAlarmOn,
                      activeColor: Colors.green,
                      onChanged: (val) {
                        setState(() {
                          _isOclockAlarmOn = val;
                        });
                        showToast("Hourly chime toggle not connected to watch hardware");
                      },
                    )
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  "12:00 - 01:00",
                  style: TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                const Text(
                  "Thu",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Edit pill button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _isEditing = !_isEditing;
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.edit, color: Colors.white, size: 14),
                      SizedBox(width: 4),
                      Text("Edit", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Alarms List
          Expanded(
            child: _alarms.isEmpty
                ? const Center(
              child: Text(
                "No alarms configured",
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
            )
                : ListView.separated(
              itemCount: _alarms.length,
              separatorBuilder: (context, index) => const Divider(height: 1, color: Colors.black12),
              itemBuilder: (context, index) {
                final alarm = _alarms[index];
                return Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      if (_isEditing)
                        IconButton(
                          icon: const Icon(Icons.remove_circle, color: Colors.red),
                          onPressed: () => _deleteAlarm(index),
                        ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              alarm.timeString,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w400,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "${alarm.name}, ${alarm.repeatLabel}",
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.blueAccent,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!_isEditing)
                        CupertinoSwitch(
                          value: alarm.isEnable,
                          activeColor: Colors.green,
                          onChanged: (val) => _toggleAlarm(index, val),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          // Bottom outline edit button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    _isEditing = !_isEditing;
                  });
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.C_others, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: Text(
                  _isEditing ? "Done" : "Edit",
                  style: TextStyle(
                    color: AppColors.C_others,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// ADD / EDIT ALARM DETAILS SCREEN
// ==========================================
class AddEditAlarmScreen extends StatefulWidget {
  final SmartAlarmModel? alarmToEdit;

  const AddEditAlarmScreen({Key? key, this.alarmToEdit}) : super(key: key);

  @override
  State<AddEditAlarmScreen> createState() => _AddEditAlarmScreenState();
}

class _AddEditAlarmScreenState extends State<AddEditAlarmScreen> {
  late TextEditingController _nameController;
  late int _selectedHour;
  late int _selectedMinute;
  late int _weekdayBitmask;

  final List<String> _daysOfWeek = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  @override
  void initState() {
    super.initState();
    if (widget.alarmToEdit != null) {
      _nameController = TextEditingController(text: widget.alarmToEdit!.name);
      _selectedHour = widget.alarmToEdit!.hour;
      _selectedMinute = widget.alarmToEdit!.minute;
      _weekdayBitmask = widget.alarmToEdit!.weekday;
    } else {
      _nameController = TextEditingController(text: 'Alarm');
      _selectedHour = 12;
      _selectedMinute = 0;
      _weekdayBitmask = SmartAlarmModel.everyday; // Default to sun-sat everyday (127)
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _isAllSelected => _weekdayBitmask == SmartAlarmModel.everyday;

  void _toggleAllDays() {
    setState(() {
      if (_isAllSelected) {
        _weekdayBitmask = 0; // Clear all
      } else {
        _weekdayBitmask = SmartAlarmModel.everyday; // Set all (127)
      }
    });
  }

  void _toggleDay(int index) {
    setState(() {
      // Toggle the index-th bit
      final bitVal = 1 << index;
      if ((_weekdayBitmask & bitVal) != 0) {
        _weekdayBitmask &= ~bitVal; // unset
      } else {
        _weekdayBitmask |= bitVal; // set
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: AppColors.C_others, // Dark Blue #254a6c
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Reminder",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {
              final createdAlarm = SmartAlarmModel(
                hour: _selectedHour,
                minute: _selectedMinute,
                name: _nameController.text.trim().isEmpty ? 'Alarm' : _nameController.text.trim(),
                weekday: _weekdayBitmask,
                repeatDaily: _weekdayBitmask == SmartAlarmModel.everyday, // ⏰ Only true for Everyday (127) repeating alarms
                isEnable: true,
              );
              Navigator.pop(context, createdAlarm);
            },
            child: const Text(
              "Save",
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Alarm Label input
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Alarm Label',
                  labelStyle: TextStyle(color: Colors.grey, fontSize: 15),
                  border: InputBorder.none,
                ),
                style: const TextStyle(fontSize: 16, color: Colors.black87),
              ),
            ),
            const SizedBox(height: 10),
            // Weekdays section
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Weekdays",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87),
                      ),
                      GestureDetector(
                        onTap: _toggleAllDays,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              "All",
                              style: TextStyle(color: Colors.grey, fontSize: 14),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _isAllSelected ? Colors.green : Colors.transparent,
                                border: Border.all(
                                  color: _isAllSelected ? Colors.green : Colors.grey.shade400,
                                  width: 1.5,
                                ),
                              ),
                              child: _isAllSelected
                                  ? const Icon(Icons.check, color: Colors.white, size: 14)
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Sun-Sat Day badges
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (index) {
                      final isSelected = (_weekdayBitmask & (1 << index)) != 0;
                      return GestureDetector(
                        onTap: () => _toggleDay(index),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? Colors.green : Colors.grey.shade200,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _daysOfWeek[index],
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black87,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // Select Time header
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: const Text(
                "Select Time",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87),
              ),
            ),
            // Cupertino inline picker with select lines and blue highlighted selection
            Container(
              height: 180,
              color: Colors.white,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Separation horizontal lines above and below selected area
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(height: 1, color: Colors.black12, margin: const EdgeInsets.symmetric(horizontal: 80)),
                      const SizedBox(height: 42),
                      Container(height: 1, color: Colors.black12, margin: const EdgeInsets.symmetric(horizontal: 80)),
                    ],
                  ),
                  // Double wheel picker
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Hour wheel
                      SizedBox(
                        width: 70,
                        child: CupertinoPicker(
                          scrollController: FixedExtentScrollController(initialItem: _selectedHour),
                          itemExtent: 40,
                          looping: true,
                          onSelectedItemChanged: (index) {
                            setState(() {
                              _selectedHour = index;
                            });
                          },
                          children: List.generate(24, (index) {
                            final isCurrent = index == _selectedHour;
                            return Center(
                              child: Text(
                                index.toString().padLeft(2, '0'),
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                                  color: isCurrent ? Colors.cyan.shade600 : Colors.black38,
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      const Text(
                        ":",
                        style: TextStyle(fontSize: 22, color: Colors.black54),
                      ),
                      // Minute wheel
                      SizedBox(
                        width: 70,
                        child: CupertinoPicker(
                          scrollController: FixedExtentScrollController(initialItem: _selectedMinute),
                          itemExtent: 40,
                          looping: true,
                          onSelectedItemChanged: (index) {
                            setState(() {
                              _selectedMinute = index;
                            });
                          },
                          children: List.generate(60, (index) {
                            final isCurrent = index == _selectedMinute;
                            return Center(
                              child: Text(
                                index.toString().padLeft(2, '0'),
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                                  color: isCurrent ? Colors.cyan.shade600 : Colors.black38,
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
