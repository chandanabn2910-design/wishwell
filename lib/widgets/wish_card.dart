import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WishCard extends StatelessWidget {
  final String id;
  final String name;
  final String wish;
  final String location;
  final String category;
  final bool fulfilled;

  const WishCard({
    super.key,
    required this.id,
    required this.name,
    required this.wish,
    required this.location,
    required this.category,
    required this.fulfilled,
  });

  Future<void> _toggleFulfilled(BuildContext context) async {
    try {
      await FirebaseFirestore.instance
          .collection('wishes')
          .doc(id)
          .update({'fulfilled': !fulfilled});

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              fulfilled ? 'Marked as pending' : 'Marked as fulfilled ✅'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _deleteWish(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete wish?'),
        content:
            const Text('Are you sure you want to permanently delete this wish?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance.collection('wishes').doc(id).delete();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Wish deleted')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        leading: CircleAvatar(
          backgroundColor: fulfilled ? Colors.green : Colors.orange,
          child: Icon(
            fulfilled ? Icons.check : Icons.hourglass_bottom,
            color: Colors.white,
          ),
        ),
        title: Text(
          wish,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            Text('By: $name • $location'),
            const SizedBox(height: 4),
            Text('Category: $category'),
          ],
        ),
        isThreeLine: true,
        trailing: Wrap(
          spacing: 6,
          children: [
            IconButton(
              tooltip: fulfilled ? 'Mark pending' : 'Mark fulfilled',
              onPressed: () => _toggleFulfilled(context),
              icon: Icon(
                fulfilled ? Icons.undo : Icons.check,
                color: fulfilled ? Colors.green : Colors.blue,
              ),
            ),
            IconButton(
              tooltip: 'Delete',
              onPressed: () => _deleteWish(context),
              icon: const Icon(Icons.delete, color: Colors.redAccent),
            )
          ],
        ),
      ),
    );
  }
}
