import 'dart:math';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// -------------------------------------------------------
// Donor Record Model (Updated with location + message)
// -------------------------------------------------------
class DonorRecord {
  final String donorName;
  final double amount;
  final DateTime date;
  final String location;
  final String? message;

  DonorRecord({
    required this.donorName,
    required this.amount,
    required this.date,
    required this.location,
    this.message,
  });

  Map<String, dynamic> toJson() => {
    'donorName': donorName,
    'amount': amount,
    'date': date.toIso8601String(),
    'location': location,
    'message': message,
  };

  factory DonorRecord.fromJson(Map<String, dynamic> json) {
    return DonorRecord(
      donorName: json['donorName'],
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date']),
      location: json['location'] ?? "Unknown",
      message: json['message'],
    );
  }
}

// -------------------------------------------------------
// Wish Model
// -------------------------------------------------------
class Wish {
  final String id;
  final String title;
  final String requesterName;
  final String category;
  final String reason;
  final String location;
  final double amountRequired;
  final double amountCollected;
  final DateTime deadline;
  final String contact;

  final bool isFulfilled;
  final String? donorName;

  final String? imagePath;

  final List<DonorRecord> donorHistory;

  Wish({
    required this.id,
    required this.title,
    required this.requesterName,
    required this.category,
    required this.reason,
    required this.location,
    required this.amountRequired,
    required this.deadline,
    required this.contact,
    this.amountCollected = 0,
    this.isFulfilled = false,
    this.donorName,
    this.imagePath,
    List<DonorRecord>? donorHistory,
  }) : donorHistory = donorHistory ?? [];

  Wish copyWith({
    String? id,
    String? title,
    String? requesterName,
    String? category,
    String? reason,
    String? location,
    double? amountRequired,
    double? amountCollected,
    DateTime? deadline,
    String? contact,
    bool? isFulfilled,
    String? donorName,
    String? imagePath,
    List<DonorRecord>? donorHistory,
  }) {
    return Wish(
      id: id ?? this.id,
      title: title ?? this.title,
      requesterName: requesterName ?? this.requesterName,
      category: category ?? this.category,
      reason: reason ?? this.reason,
      location: location ?? this.location,
      amountRequired: amountRequired ?? this.amountRequired,
      amountCollected: amountCollected ?? this.amountCollected,
      deadline: deadline ?? this.deadline,
      contact: contact ?? this.contact,
      isFulfilled: isFulfilled ?? this.isFulfilled,
      donorName: donorName ?? this.donorName,
      imagePath: imagePath ?? this.imagePath,
      donorHistory: donorHistory ?? this.donorHistory,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'requesterName': requesterName,
    'category': category,
    'reason': reason,
    'location': location,
    'amountRequired': amountRequired,
    'amountCollected': amountCollected,
    'deadline': deadline.toIso8601String(),
    'contact': contact,
    'isFulfilled': isFulfilled,
    'donorName': donorName,
    'imagePath': imagePath,
    'donorHistory': donorHistory.map((d) => d.toJson()).toList(),
  };

  factory Wish.fromJson(Map<String, dynamic> json) {
    return Wish(
      id: json['id'],
      title: json['title'],
      requesterName: json['requesterName'],
      category: json['category'],
      reason: json['reason'],
      location: json['location'],
      amountRequired: (json['amountRequired'] as num).toDouble(),
      amountCollected: (json['amountCollected'] as num?)?.toDouble() ?? 0,
      deadline: DateTime.parse(json['deadline']),
      contact: json['contact'],
      isFulfilled: json['isFulfilled'] ?? false,
      donorName: json['donorName'],
      imagePath: json['imagePath'],
      donorHistory: (json['donorHistory'] as List<dynamic>? ?? [])
          .map((e) => DonorRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

// -------------------------------------------------------
// Wish Service (Singleton + Local Storage)
// -------------------------------------------------------
class WishService {
  WishService._();
  static final WishService instance = WishService._();

  static const _storageKey = 'wishwell_wishes';

  final List<Wish> _wishes = [];

  List<Wish> get wishes => List.unmodifiable(_wishes);

  // ------------------------------
  // Load saved wishes
  // ------------------------------
  Future<void> loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_storageKey);
    if (jsonStr == null) return;

    final List<dynamic> decoded = jsonDecode(jsonStr);
    _wishes
      ..clear()
      ..addAll(
        decoded.map((e) => Wish.fromJson(e as Map<String, dynamic>)).toList(),
      );
  }

  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded =
    jsonEncode(_wishes.map((w) => w.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  // ------------------------------
  // Add Wish
  // ------------------------------
  void addWish({
    required String title,
    required String requesterName,
    required String category,
    required String reason,
    required String location,
    required double amountRequired,
    required DateTime deadline,
    required String contact,
    String? imagePath,
  }) {
    final id = DateTime.now().millisecondsSinceEpoch.toString() +
        Random().nextInt(999).toString();

    _wishes.add(
      Wish(
        id: id,
        title: title,
        requesterName: requesterName,
        category: category,
        reason: reason,
        location: location,
        amountRequired: amountRequired,
        deadline: deadline,
        contact: contact,
        imagePath: imagePath,
      ),
    );

    _saveToStorage();
  }

  // ------------------------------
  // Fulfill Wish (with donor data)
  // ------------------------------
  void fulfillWish({
    required String wishId,
    required String donorName,
    required double amount,
    required String location,
    String? message,
  }) {
    final index = _wishes.indexWhere((w) => w.id == wishId);
    if (index == -1) return;

    final wish = _wishes[index];

    final updatedHistory = List<DonorRecord>.from(wish.donorHistory)
      ..add(
        DonorRecord(
          donorName: donorName,
          amount: amount,
          date: DateTime.now(),
          location: location,
          message: message,
        ),
      );

    final updatedWish = wish.copyWith(
      isFulfilled: true,
      donorName: donorName,
      amountCollected: amount,
      donorHistory: updatedHistory,
    );

    _wishes[index] = updatedWish;
    _saveToStorage();
  }

  // ------------------------------
  // Delete Wish
  // ------------------------------
  void deleteWish(String id) {
    _wishes.removeWhere((w) => w.id == id);
    _saveToStorage();
  }

  // ------------------------------
  // Update Wish (Edit feature)
  // ------------------------------
  void updateWish(Wish updatedWish) {
    final index = _wishes.indexWhere((w) => w.id == updatedWish.id);
    if (index != -1) {
      _wishes[index] = updatedWish;
      _saveToStorage();
    }
  }

  // ------------------------------
  // Analytics
  // ------------------------------
  int get totalWishes => _wishes.length;

  int get fulfilledCount =>
      _wishes.where((w) => w.isFulfilled).length;

  int get pendingCount =>
      _wishes.where((w) => !w.isFulfilled).length;

  double get totalAmountRequired =>
      _wishes.fold(0.0, (sum, w) => sum + w.amountRequired);

  double get totalAmountCollected =>
      _wishes.fold(0.0, (sum, w) => sum + w.amountCollected);

  // ------------------------------
  // Deadline Status
  // ------------------------------
  String getDeadlineStatus(Wish w) {
    final now = DateTime.now();
    final diff = w.deadline.difference(now).inDays;

    if (diff < 0) return "Expired";
    if (diff == 0) return "URGENT";
    if (diff <= 3) return "Time Left: $diff Days";
    return "Active";
  }

  // ------------------------------
  // Top Donors (Total donated)
  // ------------------------------
  Map<String, double> get donorTotals {
    final Map<String, double> totals = {};

    for (final wish in _wishes) {
      for (final record in wish.donorHistory) {
        totals[record.donorName] =
            (totals[record.donorName] ?? 0) + record.amount;
      }
    }

    return totals;
  }
}
