import 'package:flutter/material.dart';
import 'package:flutter_application_1/components/glass_container.dart';

class MoneyPage extends StatelessWidget {
  const MoneyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Money Manager")),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // TOP DATE SELECTOR
            GlassContainer(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: const [
                  Icon(Icons.calendar_today, size: 18),
                  SizedBox(width: 10),
                  Text("Today"),
                  Spacer(),
                  Icon(Icons.keyboard_arrow_down),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: 6, // dummy
                itemBuilder: (context, i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassContainer(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            i % 2 == 0
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            color: i % 2 == 0 ? Colors.green : Colors.red,
                          ),
                          const SizedBox(width: 16),
                          Text(
                            i % 2 == 0 ? "Income" : "Expense",
                            style: const TextStyle(fontSize: 16),
                          ),
                          const Spacer(),
                          Text(
                            i % 2 == 0 ? "+₹500" : "-₹200",
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
