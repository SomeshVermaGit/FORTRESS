class Expense {
  final int? id;
  final double amount;
  final String category;
  final DateTime date;
  final String note;

  Expense({
    this.id,
    required this.amount,
    required this.category,
    required this.date,
    required this.note,
  });

  // Convert Expense to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'category': category,
      'date': date.millisecondsSinceEpoch,
      'note': note,
    };
  }

  // Create Expense from Map
  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as int?,
      amount: map['amount'] as double,
      category: map['category'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      note: map['note'] as String,
    );
  }

  // Create a copy with modified fields
  Expense copyWith({
    int? id,
    double? amount,
    String? category,
    DateTime? date,
    String? note,
  }) {
    return Expense(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }
}

// Predefined categories
class ExpenseCategory {
  static const String food = 'Food';
  static const String transport = 'Transport';
  static const String bills = 'Bills';
  static const String entertainment = 'Entertainment';
  static const String shopping = 'Shopping';
  static const String health = 'Health';
  static const String education = 'Education';
  static const String other = 'Other';

  static List<String> get all => [
        food,
        transport,
        bills,
        entertainment,
        shopping,
        health,
        education,
        other,
      ];
}
