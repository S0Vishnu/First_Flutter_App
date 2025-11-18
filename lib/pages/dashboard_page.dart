import 'package:flutter/material.dart';
import 'package:flutter_application_1/components/glass_container.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Dashboard")),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassContainer(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text("Monthly Summary", style: TextStyle(fontSize: 18)),
                SizedBox(height: 10),
                Text("Income: ₹15,000"),
                Text("Expense: ₹8,400"),
                Text("Net: ₹6,600"),
              ],
            ),
          ),

          const SizedBox(height: 20),

          GlassContainer(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: const [
                Text("Income vs Expense Chart"),
                SizedBox(height: 120, child: Placeholder()),
              ],
            ),
          ),

          const SizedBox(height: 20),

          GlassContainer(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: const [
                Text("Task Completion Rate"),
                SizedBox(height: 120, child: Placeholder()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
  