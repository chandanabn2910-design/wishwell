import 'package:flutter/material.dart';
import '../services/wish_service.dart';

class AddWishScreen extends StatefulWidget {
  const AddWishScreen({super.key});

  @override
  State<AddWishScreen> createState() => _AddWishScreenState();
}

class _AddWishScreenState extends State<AddWishScreen> {
  final _title = TextEditingController();
  final _reason = TextEditingController();
  final _contact = TextEditingController();
  final _location = TextEditingController();
  final _requester = TextEditingController();
  final _amount = TextEditingController();

  String _category = "Money";
  DateTime? _deadline;

  bool _isSubmitting = false;

  final service = WishService.instance;

  Future<void> _pickDeadline() async {
    final selected = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      initialDate: DateTime.now(),
    );

    if (selected != null) {
      setState(() => _deadline = selected);
    }
  }

  void _submit() async {
    // VALIDATION
    if (_title.text.trim().isEmpty ||
        _reason.text.trim().isEmpty ||
        _contact.text.trim().isEmpty ||
        _location.text.trim().isEmpty ||
        _requester.text.trim().isEmpty ||
        _deadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields.")),
      );
      return;
    }

    // Contact validation
    if (_contact.text.trim().length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Contact number must be 10 digits.")),
      );
      return;
    }

    // Amount validation
    final amount = double.tryParse(_amount.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid amount.")),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    service.addWish(
      title: _title.text.trim(),
      requesterName: _requester.text.trim(),
      category: _category,
      reason: _reason.text.trim(),
      location: _location.text.trim(),
      amountRequired: amount,
      deadline: _deadline!,
      contact: _contact.text.trim(),
      imagePath: null,
    );

    setState(() => _isSubmitting = false);

    // SUCCESS POPUP
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Success 🎉"),
        content: const Text("Wish has been added successfully!"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          )
        ],
      ),
    );

    // CLEAR FORM
    _title.clear();
    _reason.clear();
    _contact.clear();
    _location.clear();
    _amount.clear();
    _requester.clear();
    setState(() => _deadline = null);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _input(_title, "Wish Title"),
          _input(_requester, "Requester Name"),
          _input(_reason, "Reason / Story", maxLines: 2),
          _input(_location, "Location"),
          _input(_contact, "Contact Number", keyboard: TextInputType.phone),
          _input(_amount, "Amount Needed (₹)", keyboard: TextInputType.number),

          const SizedBox(height: 12),

          DropdownButtonFormField(
            value: _category,
            items: const [
              DropdownMenuItem(value: "Money", child: Text("Money 💰")),
              DropdownMenuItem(value: "Education", child: Text("Education 🎓")),
              DropdownMenuItem(value: "Medical", child: Text("Medical Help 🏥")),
              DropdownMenuItem(value: "Food", child: Text("Food Support 🍛")),
              DropdownMenuItem(value: "Other", child: Text("Other")),
            ],
            onChanged: (val) => setState(() => _category = val!),
            decoration: const InputDecoration(labelText: "Category"),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Text(
                  _deadline == null
                      ? "Pick Deadline"
                      : "Deadline: ${_deadline!.day}/${_deadline!.month}/${_deadline!.year}",
                ),
              ),
              ElevatedButton(
                onPressed: _pickDeadline,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                child: const Text("Select Date"),
              ),
            ],
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: _isSubmitting ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              minimumSize: const Size(double.infinity, 45),
            ),
            child:
            _isSubmitting ? const CircularProgressIndicator() : const Text("Submit Wish"),
          ),
        ],
      ),
    );
  }

  Widget _input(TextEditingController c, String label,
      {TextInputType keyboard = TextInputType.text, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        maxLines: maxLines,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
