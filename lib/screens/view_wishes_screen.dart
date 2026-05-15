import 'package:flutter/material.dart';
import '../services/wish_service.dart';
import 'edit_wish_screen.dart';

class ViewWishesScreen extends StatefulWidget {
  const ViewWishesScreen({super.key});

  @override
  State<ViewWishesScreen> createState() => _ViewWishesScreenState();
}

class _ViewWishesScreenState extends State<ViewWishesScreen> {
  final service = WishService.instance;

  String _searchQuery = '';
  String _statusFilter = 'All'; // All, Pending, Fulfilled
  String _categoryFilter = 'All'; // All + categories
  String _sortOption = 'Newest first'; // or Oldest first

  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _fulfillWish(Wish wish) {
    final donorNameCtrl = TextEditingController();
    final donorLocationCtrl = TextEditingController();
    final messageCtrl = TextEditingController();
    final amountCtrl =
    TextEditingController(text: wish.amountRequired.toString());

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Donate to this Wish 💝'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Wish: ${wish.title}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: donorNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Your Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),

                TextField(
                  controller: donorLocationCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Your Location',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),

                TextField(
                  controller: amountCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Amount Donated (₹)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),

                TextField(
                  controller: messageCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Message (optional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = donorNameCtrl.text.trim();
                final loc = donorLocationCtrl.text.trim();
                final msg = messageCtrl.text.trim();
                final amountText = amountCtrl.text.trim();
                final amount =
                    double.tryParse(amountText.isEmpty ? '0' : amountText) ??
                        0;

                if (name.isEmpty || loc.isEmpty || amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Please enter your name, location and a valid amount',
                      ),
                    ),
                  );
                  return;
                }

                service.fulfillWish(
                  wishId: wish.id,
                  donorName: name,
                  amount: amount,
                  location: loc,
                  message: msg.isEmpty ? null : msg,
                );

                setState(() {});

                Navigator.pop(dialogContext);

                showDialog(
                  context: context,
                  builder: (thankContext) {
                    return AlertDialog(
                      title: const Text('Thank you! 🌟'),
                      content: Text(
                        'Dear $name from $loc,\n\n'
                            'Your kindness just made someone\'s wish come true. 💖\n'
                            'Thank you so much for your generous donation! 🙏✨',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(thankContext),
                          child: const Text('Close'),
                        ),
                      ],
                    );
                  },
                );
              },
              child: const Text('Confirm Donation'),
            ),
          ],
        );
      },
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _wishCard(Wish w) {
    final statusText = service.getDeadlineStatus(w);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title + Status + Edit + Delete
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    w.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),

                if (statusText == "URGENT")
                  _badge("URGENT", Colors.red)
                else if (statusText.contains("Time Left"))
                  _badge(statusText, Colors.orange)
                else if (statusText == "Expired")
                    _badge("Expired", Colors.grey),

                const SizedBox(width: 6),

                // Edit button
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () async {
                    final updated = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditWishScreen(wish: w),
                      ),
                    );

                    if (updated == true) {
                      setState(() {});
                    }
                  },
                ),

                // Delete button
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text("Delete Wish?"),
                        content: const Text(
                            "Are you sure you want to delete this wish permanently?"),
                        actions: [
                          TextButton(
                            child: const Text("Cancel"),
                            onPressed: () =>
                                Navigator.pop(context, false),
                          ),
                          TextButton(
                            child: const Text(
                              "Delete",
                              style: TextStyle(color: Colors.red),
                            ),
                            onPressed: () =>
                                Navigator.pop(context, true),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      service.deleteWish(w.id);
                      setState(() {});
                    }
                  },
                ),
              ],
            ),

            const SizedBox(height: 6),
            Text(
              "Requested by: ${w.requesterName}",
              style: const TextStyle(fontSize: 13),
            ),

            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                Chip(
                  label: Text(w.category),
                  backgroundColor: Colors.teal.shade50,
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                Chip(
                  label: Text("Location: ${w.location}"),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            ),

            const SizedBox(height: 8),
            Text(
              "Story: ${w.reason}",
              style: const TextStyle(fontSize: 14),
            ),

            const SizedBox(height: 6),
            w.amountRequired > 0
                ? Text(
              "Required: ₹${w.amountRequired}",
              style: const TextStyle(fontWeight: FontWeight.w600),
            )
                : const Text(
              "Needs non-monetary help",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),

            Text("Contact: ${w.contact}", style: const TextStyle(fontSize: 13)),

            const SizedBox(height: 4),
            Text(
              "Deadline: ${w.deadline.day}/${w.deadline.month}/${w.deadline.year}",
              style: const TextStyle(fontSize: 13),
            ),

            const SizedBox(height: 8),
            Text(
              w.isFulfilled
                  ? "Status: Fulfilled by ${w.donorName ?? 'a kind donor'}"
                  : "Status: Pending",
              style: TextStyle(
                color: w.isFulfilled ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            if (!w.isFulfilled)
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => _fulfillWish(w),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  child: const Text("Donate ❤️"),
                ),
              ),

            if (w.isFulfilled && w.donorHistory.isNotEmpty)
              ExpansionTile(
                title: const Text(
                  "View Donor History",
                  style: TextStyle(fontSize: 14),
                ),
                children: w.donorHistory.map((d) {
                  final dateText =
                      "${d.date.day}/${d.date.month}/${d.date.year}";
                  final locText =
                  d.location.isNotEmpty ? " from ${d.location}" : "";
                  final msgText =
                  d.message != null && d.message!.isNotEmpty
                      ? "\nMessage: ${d.message}"
                      : "";

                  return ListTile(
                    title: Text(d.donorName),
                    subtitle: Text(
                      "₹${d.amount} on $dateText$locText$msgText",
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  List<Wish> _getFilteredAndSortedWishes() {
    final List<Wish> list = List.of(service.wishes);

    // Status filter
    final filteredByStatus = list.where((w) {
      if (_statusFilter == 'All') return true;
      if (_statusFilter == 'Pending') return !w.isFulfilled;
      if (_statusFilter == 'Fulfilled') return w.isFulfilled;
      return true;
    }).toList();

    // Category filter
    final filteredByCategory = filteredByStatus.where((w) {
      if (_categoryFilter == 'All') return true;
      return w.category == _categoryFilter;
    }).toList();

    // Search filter
    final lowerQuery = _searchQuery.toLowerCase();
    final searched = filteredByCategory.where((w) {
      if (lowerQuery.isEmpty) return true;
      return w.title.toLowerCase().contains(lowerQuery) ||
          w.requesterName.toLowerCase().contains(lowerQuery) ||
          w.location.toLowerCase().contains(lowerQuery) ||
          w.reason.toLowerCase().contains(lowerQuery) ||
          w.category.toLowerCase().contains(lowerQuery);
    }).toList();

    // Sort by deadline
    searched.sort((a, b) {
      if (_sortOption == 'Newest first') {
        return b.deadline.compareTo(a.deadline);
      } else {
        return a.deadline.compareTo(b.deadline);
      }
    });

    return searched;
  }

  @override
  Widget build(BuildContext context) {
    final filteredWishes = _getFilteredAndSortedWishes();

    // Unique categories for dropdown
    final categories = <String>{
      'All',
      ...service.wishes.map((w) => w.category),
    }.toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search by title, requester, location...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),

          const SizedBox(height: 12),

          // Filters row
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: _statusFilter == 'All',
                onSelected: (_) {
                  setState(() => _statusFilter = 'All');
                },
              ),
              ChoiceChip(
                label: const Text('Pending'),
                selected: _statusFilter == 'Pending',
                selectedColor: Colors.orange.shade200,
                onSelected: (_) {
                  setState(() => _statusFilter = 'Pending');
                },
              ),
              ChoiceChip(
                label: const Text('Fulfilled'),
                selected: _statusFilter == 'Fulfilled',
                selectedColor: Colors.green.shade200,
                onSelected: (_) {
                  setState(() => _statusFilter = 'Fulfilled');
                },
              ),

              const SizedBox(width: 8),

              DropdownButton<String>(
                value: _categoryFilter,
                items: categories
                    .map(
                      (cat) => DropdownMenuItem(
                    value: cat,
                    child: Text(cat),
                  ),
                )
                    .toList(),
                onChanged: (val) {
                  if (val == null) return;
                  setState(() => _categoryFilter = val);
                },
              ),

              const SizedBox(width: 8),

              DropdownButton<String>(
                value: _sortOption,
                items: const [
                  DropdownMenuItem(
                    value: 'Newest first',
                    child: Text('Newest first'),
                  ),
                  DropdownMenuItem(
                    value: 'Oldest first',
                    child: Text('Oldest first'),
                  ),
                ],
                onChanged: (val) {
                  if (val == null) return;
                  setState(() => _sortOption = val);
                },
              ),
            ],
          ),

          const SizedBox(height: 16),

          Text(
            "Wishes (${filteredWishes.length})",
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          if (filteredWishes.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 20),
              child: Center(
                child: Text(
                  "No wishes found.\nTry changing filters or search.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ...filteredWishes.map(_wishCard),
        ],
      ),
    );
  }
}
