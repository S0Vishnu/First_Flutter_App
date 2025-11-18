// lib/pages/tasks/task_create_page.dart
import 'package:flutter/material.dart';

class TaskCreatePage extends StatefulWidget {
  final String? taskId;
  final Map<String, dynamic>? initialData;

  const TaskCreatePage({this.taskId, this.initialData, super.key});

  @override
  State<TaskCreatePage> createState() => _TaskCreatePageState();
}

class _TaskCreatePageState extends State<TaskCreatePage> {
  final TextEditingController _titleController = TextEditingController();
  TimeOfDay? _selectedTime;
  String _repeat = 'Daily';
  List<int> _selectedDays = []; // 1=Mon .. 7=Sun
  final List<String> repeatOptions = [
    'Daily',
    'Weekdays',
    'Weekends',
    'Custom',
  ];

  @override
  void initState() {
    super.initState();

    if (widget.initialData != null) {
      final d = widget.initialData!;
      _titleController.text = d['title'] ?? '';
      _selectedTime = TimeOfDay(
        hour: (d['hour'] ?? 9) as int,
        minute: (d['minute'] ?? 0) as int,
      );
      _repeat = d['repeat'] ?? 'Daily';
      _selectedDays = List<int>.from(d['days'] ?? []);
    }
  }

  Future<void> pickTime() async {
    final now = TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? now,
      builder: (context, child) {
        return Theme(data: ThemeData.dark(), child: child!);
      },
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void saveTask() {
    if (_titleController.text.trim().isEmpty || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter title & time")),
      );
      return;
    }

    final payload = {
      'title': _titleController.text.trim(),
      'hour': _selectedTime!.hour,
      'minute': _selectedTime!.minute,
      'repeat': _repeat,
      'days': _selectedDays,
      'createdAt': DateTime.now(),
    };

    Navigator.pop(context, payload);
  }

  Widget buildDaySelector() {
    final labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(7, (index) {
        final dayNum = index + 1;
        final selected = _selectedDays.contains(dayNum);
        return GestureDetector(
          onTap: () {
            setState(() {
              if (selected) {
                _selectedDays.remove(dayNum);
              } else {
                _selectedDays.add(dayNum);
              }
            });
          },
          child: Container(
            margin: const EdgeInsets.all(6),
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? Colors.blueAccent : Colors.grey[850],
              shape: BoxShape.circle,
            ),
            child: Text(
              labels[index],
              style: TextStyle(
                color: selected ? Colors.white : Colors.grey[400],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titleText = widget.taskId == null ? 'Create Task' : 'Edit Task';
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(titleText),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: "Task Name",
                labelStyle: const TextStyle(color: Colors.grey),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Colors.grey),
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Colors.blueAccent),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              tileColor: Colors.grey[900],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: const Text(
                "Reminder Time",
                style: TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                _selectedTime == null
                    ? "Not selected"
                    : _selectedTime!.format(context),
                style: const TextStyle(color: Colors.grey),
              ),
              trailing: const Icon(Icons.timer, color: Colors.white),
              onTap: pickTime,
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButton<String>(
                value: _repeat,
                isExpanded: true,
                dropdownColor: Colors.grey[900],
                underline: const SizedBox(),
                style: const TextStyle(color: Colors.white),
                items: repeatOptions
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) => setState(() => _repeat = v!),
              ),
            ),
            if (_repeat == 'Custom') ...[
              const SizedBox(height: 12),
              Center(
                child: Text(
                  "Select Days",
                  style: TextStyle(color: Colors.grey[400]),
                ),
              ),
              const SizedBox(height: 8),
              buildDaySelector(),
            ],
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveTask,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Save Task",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
