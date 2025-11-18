// lib/pages/tasks/task_preview_page.dart
import 'package:flutter/material.dart';

class TaskPreviewPage extends StatelessWidget {
  final Map<String, dynamic> task;
  final String taskId;
  final String uid;

  const TaskPreviewPage({
    required this.task,
    required this.taskId,
    required this.uid,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final hour = (task['hour'] ?? 0) as int;
    final minute = (task['minute'] ?? 0) as int;
    final timeStr = TimeOfDay(hour: hour, minute: minute).format(context);

    return Scaffold(
      appBar: AppBar(title: Text(task['title'] ?? 'Preview')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Title", style: TextStyle(color: Colors.grey[400])),
            const SizedBox(height: 6),
            Text(task['title'] ?? '—', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 16),
            Text("Reminder Time", style: TextStyle(color: Colors.grey[400])),
            const SizedBox(height: 6),
            Text(timeStr, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            Text("Repeat", style: TextStyle(color: Colors.grey[400])),
            const SizedBox(height: 6),
            Text(task['repeat'] ?? 'Daily'),
            const SizedBox(height: 12),
            if (task['repeat'] == 'Custom') ...[
              Text("Days", style: TextStyle(color: Colors.grey[400])),
              const SizedBox(height: 6),
              Text((task['days'] ?? []).join(", ")),
              const SizedBox(height: 12),
            ],
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context, {'edit': true});
                    },
                    child: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
