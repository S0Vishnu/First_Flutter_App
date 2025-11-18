import 'package:flutter/material.dart';
import 'package:flutter_application_1/components/glass_container.dart';
import 'package:flutter_application_1/components/glass_fab.dart';

class TasksPage extends StatelessWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daily Tasks"),
      ),

      floatingActionButton: GlassFab(
        onTap: () {
          // TODO: open add task modal
        },
      ),

      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 5, // dummy
        itemBuilder: (context, i) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlassContainer(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline, color: Colors.white),
                  const SizedBox(width: 16),
                  Text(
                    "Task Item ${i + 1}",
                    style: const TextStyle(fontSize: 16),
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right, color: Colors.white54)
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
