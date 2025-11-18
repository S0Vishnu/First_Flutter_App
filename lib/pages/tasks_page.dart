// lib/pages/tasks_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:flutter_application_1/components/glass_container.dart';
import 'package:flutter_application_1/components/glass_fab.dart';
import 'package:flutter_application_1/pages/tasks/task_create_page.dart';
import 'package:flutter_application_1/pages/tasks/task_preview_page.dart';
import 'package:flutter_application_1/services/notification_service.dart';
import 'package:flutter_application_1/services/task_service.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    if (user != null) {
      // Run auto-advance to create today's occurrences for repeating tasks
      TaskService.checkAutoAdvanceForUser(user!.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Please sign in")),
      );
    }

    final uid = user!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Daily Tasks"),
      ),
      floatingActionButton: GlassFab(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TaskCreatePage()),
          );

          if (result == null) return;

          // Save to Firestore
          final taskId = await TaskService.addTask(uid, result);

          // Schedule notifications only on mobile platforms
          if (!kIsWeb) {
            final time = TimeOfDay(hour: result['hour'], minute: result['minute']);
            final repeat = result['repeat'];

            if (repeat == 'Daily') {
              await NotificationService.scheduleDaily(
                id: taskId.hashCode,
                title: result['title'],
                body: 'Reminder: ${result['title']}',
                time: time,
              );
            } else if (repeat == 'Weekdays') {
              await NotificationService.scheduleWeekly(
                id: taskId.hashCode,
                title: result['title'],
                body: 'Reminder: ${result['title']}',
                time: time,
                weekdays: const [1, 2, 3, 4, 5],
              );
            } else if (repeat == 'Weekends') {
              await NotificationService.scheduleWeekly(
                id: taskId.hashCode,
                title: result['title'],
                body: 'Reminder: ${result['title']}',
                time: time,
                weekdays: const [6, 7],
              );
            } else if (repeat == 'Custom') {
              await NotificationService.scheduleWeekly(
                id: taskId.hashCode,
                title: result['title'],
                body: 'Reminder: ${result['title']}',
                time: time,
                weekdays: List<int>.from(result['days'] ?? []),
              );
            }
          }
        },
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: TaskService.streamTasksForUser(uid),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                "No tasks yet.\nTap + to add one.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final doc = docs[i];
              final task = doc.data() as Map<String, dynamic>;
              final title = task['title'] ?? 'Untitled';
              final hour = (task['hour'] ?? 0) as int;
              final minute = (task['minute'] ?? 0) as int;

              final timeStr = TimeOfDay(hour: hour, minute: minute).format(context);

              // compute if done today
              final today = DateTime.now();
              final todayKey = "${today.year}-${today.month}-${today.day}";
              final doneDates = List<String>.from(task['doneDates'] ?? []);
              final isDoneToday = doneDates.contains(todayKey);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GlassContainer(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () async {
                          // toggle done today
                          await TaskService.toggleDoneForDate(uid, doc.id, todayKey);
                        },
                        child: Icon(
                          isDoneToday ? Icons.check_circle : Icons.circle_outlined,
                          color: isDoneToday ? Colors.greenAccent : Colors.white70,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            // Preview page (and possibly edit)
                            final res = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TaskPreviewPage(
                                  task: task,
                                  taskId: doc.id,
                                  uid: uid,
                                ),
                              ),
                            );

                            // If preview asked to edit
                            if (res is Map && res['edit'] == true) {
                              final updated = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TaskCreatePage(
                                    taskId: doc.id,
                                    initialData: task,
                                  ),
                                ),
                              );

                              if (updated != null) {
                                // Save update
                                await TaskService.updateTask(uid, doc.id, updated);

                                // Re-schedule notifications (cancel then create) — simple approach:
                                if (!kIsWeb) {
                                  await NotificationService.cancel(doc.id.hashCode);
                                  final time = TimeOfDay(hour: updated['hour'], minute: updated['minute']);
                                  final repeat = updated['repeat'];
                                  if (repeat == 'Daily') {
                                    await NotificationService.scheduleDaily(
                                      id: doc.id.hashCode,
                                      title: updated['title'],
                                      body: 'Reminder: ${updated['title']}',
                                      time: time,
                                    );
                                  } else if (repeat == 'Weekdays') {
                                    await NotificationService.scheduleWeekly(
                                      id: doc.id.hashCode,
                                      title: updated['title'],
                                      body: 'Reminder: ${updated['title']}',
                                      time: time,
                                      weekdays: const [1, 2, 3, 4, 5],
                                    );
                                  } else if (repeat == 'Weekends') {
                                    await NotificationService.scheduleWeekly(
                                      id: doc.id.hashCode,
                                      title: updated['title'],
                                      body: 'Reminder: ${updated['title']}',
                                      time: time,
                                      weekdays: const [6, 7],
                                    );
                                  } else if (repeat == 'Custom') {
                                    await NotificationService.scheduleWeekly(
                                      id: doc.id.hashCode,
                                      title: updated['title'],
                                      body: 'Reminder: ${updated['title']}',
                                      time: time,
                                      weekdays: List<int>.from(updated['days'] ?? []),
                                    );
                                  }
                                }
                              }
                            }
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(fontSize: 16, color: Colors.white),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                timeStr,
                                style: const TextStyle(color: Colors.white54, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          // quick delete with confirmation
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (c) => AlertDialog(
                              title: const Text("Delete task?"),
                              content: const Text("This will remove the task permanently."),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(c, false), child: const Text("Cancel")),
                                TextButton(onPressed: () => Navigator.pop(c, true), child: const Text("Delete")),
                              ],
                            ),
                          );

                          if (ok == true) {
                            await TaskService.deleteTask(uid, doc.id);
                            // cancel notifications
                            if (!kIsWeb) {
                              await NotificationService.cancel(doc.id.hashCode);
                            }
                          }
                        },
                        icon: const Icon(Icons.delete_outline, color: Colors.white54),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
