import 'package:equatable/equatable.dart';

/// Represents one billing month for a complex.
class MonthModel extends Equatable {
  final String id;
  final String complexId;

  /// Persian year & month (e.g. 1405, 9 for آذر)
  final int year;
  final int month; // 1..12

  final String title; // e.g. "آذر ۱۴۰۵"

  /// Fund balance at the beginning of this month (in هزار تومان)
  final double previousFundBalance;

  /// Current fund balance after calculations
  final double currentFundBalance;

  /// Fixed charge per unit for this month (usually -500)
  final double fixedCharge;

  /// Variable charge per unit (calculated)
  final double variableCharge;

  /// Total share per unit = fixed + variable
  final double totalSharePerUnit;

  /// Notes / description
  final String? notes;

  final bool isClosed; // whether this month is finalized
  final DateTime createdAt;
  final DateTime? updatedAt;

  const MonthModel({
    required this.id,
    required this.complexId,
    required this.year,
    required this.month,
    required this.title,
    this.previousFundBalance = 0,
    this.currentFundBalance = 0,
    this.fixedCharge = -500,
    this.variableCharge = 0,
    this.totalSharePerUnit = 0,
    this.notes,
    this.isClosed = false,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'complex_id': complexId,
      'year': year,
      'month': month,
      'title': title,
      'previous_fund_balance': previousFundBalance,
      'current_fund_balance': currentFundBalance,
      'fixed_charge': fixedCharge,
      'variable_charge': variableCharge,
      'total_share_per_unit': totalSharePerUnit,
      'notes': notes,
      'is_closed': isClosed ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory MonthModel.fromMap(Map<String, dynamic> map) {
    return MonthModel(
      id: map['id'] as String,
      complexId: map['complex_id'] as String,
      year: map['year'] as int,
      month: map['month'] as int,
      title: map['title'] as String,
      previousFundBalance: (map['previous_fund_balance'] as num?)?.toDouble() ?? 0,
      currentFundBalance: (map['current_fund_balance'] as num?)?.toDouble() ?? 0,
      fixedCharge: (map['fixed_charge'] as num?)?.toDouble() ?? -500,
      variableCharge: (map['variable_charge'] as num?)?.toDouble() ?? 0,
      totalSharePerUnit: (map['total_share_per_unit'] as num?)?.toDouble() ?? 0,
      notes: map['notes'] as String?,
      isClosed: (map['is_closed'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  MonthModel copyWith({
    String? id,
    String? complexId,
    int? year,
    int? month,
    String? title,
    double? previousFundBalance,
    double? currentFundBalance,
    double? fixedCharge,
    double? variableCharge,
    double? totalSharePerUnit,
    String? notes,
    bool? isClosed,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MonthModel(
      id: id ?? this.id,
      complexId: complexId ?? this.complexId,
      year: year ?? this.year,
      month: month ?? this.month,
      title: title ?? this.title,
      previousFundBalance: previousFundBalance ?? this.previousFundBalance,
      currentFundBalance: currentFundBalance ?? this.currentFundBalance,
      fixedCharge: fixedCharge ?? this.fixedCharge,
      variableCharge: variableCharge ?? this.variableCharge,
      totalSharePerUnit: totalSharePerUnit ?? this.totalSharePerUnit,
      notes: notes ?? this.notes,
      isClosed: isClosed ?? this.isClosed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, complexId, year, month];
}
