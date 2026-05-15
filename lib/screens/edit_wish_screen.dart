import 'package:flutter/material.dart';
import '../services/wish_service.dart';

class EditWishScreen extends StatefulWidget {
  final Wish wish;

  const EditWishScreen({super.key, required this.wish});

  @override
  State<EditWishScreen> createState() => _EditWishScreenState();
}

class _EditWishScreenState extends State<EditWishScreen> {
  late TextEditingController titleCtrl;
  late TextEditingController requesterCtrl;
  late TextEditingController reasonCtrl;
  late TextEditingController locationCtrl;
  late TextEditingController contactCtrl;
  late TextEditingController amountCtrl;

  String category = "Money";
  DateTime? deadline;

  final service = WishService.instance;

  @override
  void initState() {
    super.initState();

    final w = widget.wish;

    titleCtrl = TextEditingController(text: w.title);
    requesterCtrl = TextEditingController(text: w.requesterName);
    reasonCtrl = TextEditingController(text: w.reason);
    locationCtrl = TextEditingController(text: w.location);
    contactCtrl = TextEditingController(text: w.contact);
    amountCtrl = TextEditingController(text: w.amountRequired.toString());

    category = w.category;
    deadline = w.deadline;
  }

  Future<void> pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      initialDate: deadline,
    );

    if (date != null) {
      setState(() => deadline = date);
    }
  }

  void saveChanges() {
    final w = widget.wish;

    final updated = Wish(
      id: w.id,
      title: titleCtrl.text.trim(),
      requesterName: requesterCtrl.text.trim(),
      category: category,
      reason: reasonCtrl.text.trim(),
      location: locationCtrl.text.trim(),
      amountRequired: double.tryParse(amountCtrl.text) ?? 0,
      deadline: deadline ?? w.deadline,
      contact: contactCtrl.text.trim(),
      amountCollected: w.amountCollected,
      isFulfilled: w.isFulfilled,
      donorName: w.donorName,
      imagePath: w.imagePath,
      donorHistory: w.donorHistory,
    );

    service.updateWish(updated);

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Wish"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: "Wish Title"),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: requesterCtrl,
              decoration: const InputDecoration(labelText: "Requester Name"),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: reasonCtrl,
              decoration: const InputDecoration(labelText: "Reason / Story"),
              maxLines: 2,
            ),
            const SizedBox(height: 10),

            TextField(
              controller: locationCtrl,
              decoration: const InputDecoration(labelText: "Location"),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: contactCtrl,
              decoration: const InputDecoration(labelText: "Contact Number"),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 10),

            DropdownButtonFormField(
              value: category,
              items: const [
                DropdownMenuItem(value: "Money", child: Text("Money")),
                DropdownMenuItem(value: "Education", child: Text("Education")),
                DropdownMenuItem(value: "Medical", child: Text("Medical Help")),
                DropdownMenuItem(value: "Food", child: Text("Food Support")),
                DropdownMenuItem(value: "Other", child: Text("Other")),
              ],
              onChanged: (val) => setState(() => category = val!),
              decoration: const InputDecoration(labelText: "Category"),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: amountCtrl,
              decoration: const InputDecoration(labelText: "Amount Needed (₹)"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: Text(
                    deadline == null
                        ? "Pick Deadline"
                        : "Deadline: ${deadline!.day}/${deadline!.month}/${deadline!.year}",
                  ),
                ),
                ElevatedButton(
                  onPressed: pickDeadline,
                  child: const Text("Select Date"),
                ),
              ],
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: saveChanges,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 45),
              ),
              child: const Text("Save Changes"),
            ),
          ],
        ),
      ),
    );
  }
}

