import 'package:flutter/material.dart';
import '../services/wish_service.dart';

class TopDonorsScreen extends StatelessWidget {
  const TopDonorsScreen({super.key});

  String _getMedalEmoji(int index) {
    if (index == 0) return "🥇";
    if (index == 1) return "🥈";
    if (index == 2) return "🥉";
    return "💚";
  }

  @override
  Widget build(BuildContext context) {
    final service = WishService.instance;

    final donors = service.donorTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (donors.isEmpty) {
      return const Center(
        child: Text(
          "No donations yet.\nBe the first to make a wish come true! 💚",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: donors.length,
      itemBuilder: (context, index) {
        final donor = donors[index];
        final medal = _getMedalEmoji(index);

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            leading: CircleAvatar(
              child: Text(
                medal,
                style: const TextStyle(fontSize: 20),
              ),
            ),
            title: Text(
              donor.key,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: const Text("Total Donated"),
            trailing: Text(
              "₹${donor.value.toStringAsFixed(2)}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
          ),
        );
      },
    );
  }
}
