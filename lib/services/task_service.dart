// lib/services/task_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class TaskService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Add a new task under users/{uid}/tasks
  static Future<String> addTask(String uid, Map<String, dynamic> task) async {
    final docRef = await _db
        .collection('users')
        .doc(uid)
        .collection('tasks')
        .add({
          ...task,
          'doneDates': task['doneDates'] ?? [],
          'lastActiveDate': task['lastActiveDate'] ?? null,
        });
    return docRef.id;
  }

  /// Update an existing task
  static Future<void> updateTask(
    String uid,
    String taskId,
    Map<String, dynamic> data,
  ) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('tasks')
        .doc(taskId)
        .update(data);
  }

  /// Delete a task
  static Future<void> deleteTask(String uid, String taskId) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('tasks')
        .doc(taskId)
        .delete();
  }

  /// Stream tasks
  static Stream<QuerySnapshot> streamTasksForUser(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('tasks')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Toggle done/un-done for a specific dateKey "YYYY-M-D"
  static Future<void> toggleDoneForDate(
    String uid,
    String taskId,
    String dateKey,
  ) async {
    final docRef = _db
        .collection('users')
        .doc(uid)
        .collection('tasks')
        .doc(taskId);
    final snapshot = await docRef.get();
    if (!snapshot.exists) return;

    final data = snapshot.data()!;
    final List<dynamic> raw = data['doneDates'] ?? [];
    final List<String> doneDates = List<String>.from(
      raw.map((e) => e.toString()),
    );

    if (doneDates.contains(dateKey)) {
      doneDates.remove(dateKey);
    } else {
      doneDates.add(dateKey);
    }

    await docRef.update({'doneDates': doneDates});
  }

  /// Auto-advance / ensure today's occurrence exists for repeating tasks.
  /// Instead of duplicating tasks, we set `lastActiveDate` to today when the task should be active.
  static Future<void> checkAutoAdvanceForUser(String uid) async {
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('tasks')
        .get();
    final today = DateTime.now();
    final todayKey = "${today.year}-${today.month}-${today.day}";
    final weekday = today.weekday; // 1..7

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final repeat = data['repeat'] ?? 'Daily';
      final days = List<int>.from(data['days'] ?? []);
      final lastActive = data['lastActiveDate'] as String?;
      bool shouldBeActive = false;

      if (repeat == 'Daily') shouldBeActive = true;
      if (repeat == 'Weekdays' && weekday <= 5) shouldBeActive = true;
      if (repeat == 'Weekends' && weekday >= 6) shouldBeActive = true;
      if (repeat == 'Custom' && days.contains(weekday)) shouldBeActive = true;

      if (shouldBeActive && lastActive != todayKey) {
        // Mark lastActiveDate = todayKey and remove today's done flag if present (fresh occurrence)
        final List<dynamic> rawDone = data['doneDates'] ?? [];
        final List<String> doneDates = List<String>.from(
          rawDone.map((e) => e.toString()),
        );

        // If doneDates already contains todayKey, keep it (this could be if user marked offline)
        // But usually we want new occurrence that is not done.
        if (doneDates.contains(todayKey)) {
          // nothing — occurrence exists & already done
        } else {
          // ensure today's occurrence is available (no todayKey in doneDates)
        }

        await doc.reference.update({'lastActiveDate': todayKey});
      }
    }
  }
}
