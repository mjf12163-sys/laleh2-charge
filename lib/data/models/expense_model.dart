import 'package:equatable/equatable.dart';

enum ExpenseType {
  variable, // هزینه‌های متغیر مشاعات (تقسیم بین واحدها)
  fixed,    // هزینه‌های ثابت (مثل نظافت، آسانسور)
  bill,     // قبوض (آب، برق، گاز)
  other,
}

/// A single expense entry for a month.
class ExpenseModel extends Equatable {
  final String id;
  final String monthId;
  final String complexId;

  final String title;
  final double amount; // in هزار تومان
  final ExpenseType type;

  /// Optional category (e.g. "قبض آب ۱۰۱۹", "نظافت", "تعمیر")
  final String? category;

  final String? notes;
  final DateTime expenseDate;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const ExpenseModel({
    required this.id,
    required this.monthId,
    required this.complexId,
    required this.title,
    required this.amount,
    required this.type,
    this.category,
    this.notes,
    required this.expenseDate,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'month_id': monthId,
      'complex_id': complexId,
      'title': title,
      'amount': amount,
      'type': type.name,
      'category': category,
      'notes': notes,
      'expense_date': expenseDate.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'] as String,
      monthId: map['month_id'] as String,
      complexId: map['complex_id'] as String,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      type: ExpenseType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => ExpenseType.other,
      ),
      category: map['category'] as String?,
      notes: map['notes'] as String?,
      expenseDate: DateTime.parse(map['expense_date'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  ExpenseModel copyWith({
    String? id,
    String? monthId,
    String? complexId,
    String? title,
    double? amount,
    ExpenseType? type,
    String? category,
    String? notes,
    DateTime? expenseDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      monthId: monthId ?? this.monthId,
      complexId: complexId ?? this.complexId,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      expenseDate: expenseDate ?? this.expenseDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, monthId, title, amount, type];
}
