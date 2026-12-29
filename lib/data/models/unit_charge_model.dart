import 'package:equatable/equatable.dart';

/// Charge status of one unit in one specific month.
/// This mirrors the main table in the Excel sheets.
class UnitChargeModel extends Equatable {
  final String id;
  final String monthId;
  final String unitId;
  final int unitNumber;

  // Snapshot of names at the time of this month (in case they change later)
  final String? ownerName;
  final String? tenantName;
  final String? occupancyFlag;

  /// Fixed charge for this unit this month (usually -500 or -250 for empty)
  final double fixedCharge;

  /// Variable charge / bills share
  final double variableCharge;

  /// Previous debt / repairs balance brought forward
  final double previousDebt;

  /// Amount paid this month
  final double paidAmount;

  /// Remaining debt after this month's calculation
  /// = previousDebt + fixed + variable + paid  (paid is positive)
  final double remainingDebt;

  /// Total share of this unit this month
  /// = fixedCharge + variableCharge + previousDebt
  final double totalShare;

  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const UnitChargeModel({
    required this.id,
    required this.monthId,
    required this.unitId,
    required this.unitNumber,
    this.ownerName,
    this.tenantName,
    this.occupancyFlag,
    this.fixedCharge = 0,
    this.variableCharge = 0,
    this.previousDebt = 0,
    this.paidAmount = 0,
    this.remainingDebt = 0,
    this.totalShare = 0,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  bool get isDebtor => remainingDebt < 0;
  bool get isCreditor => remainingDebt > 0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'month_id': monthId,
      'unit_id': unitId,
      'unit_number': unitNumber,
      'owner_name': ownerName,
      'tenant_name': tenantName,
      'occupancy_flag': occupancyFlag,
      'fixed_charge': fixedCharge,
      'variable_charge': variableCharge,
      'previous_debt': previousDebt,
      'paid_amount': paidAmount,
      'remaining_debt': remainingDebt,
      'total_share': totalShare,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory UnitChargeModel.fromMap(Map<String, dynamic> map) {
    return UnitChargeModel(
      id: map['id'] as String,
      monthId: map['month_id'] as String,
      unitId: map['unit_id'] as String,
      unitNumber: map['unit_number'] as int,
      ownerName: map['owner_name'] as String?,
      tenantName: map['tenant_name'] as String?,
      occupancyFlag: map['occupancy_flag'] as String?,
      fixedCharge: (map['fixed_charge'] as num?)?.toDouble() ?? 0,
      variableCharge: (map['variable_charge'] as num?)?.toDouble() ?? 0,
      previousDebt: (map['previous_debt'] as num?)?.toDouble() ?? 0,
      paidAmount: (map['paid_amount'] as num?)?.toDouble() ?? 0,
      remainingDebt: (map['remaining_debt'] as num?)?.toDouble() ?? 0,
      totalShare: (map['total_share'] as num?)?.toDouble() ?? 0,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  UnitChargeModel copyWith({
    String? id,
    String? monthId,
    String? unitId,
    int? unitNumber,
    String? ownerName,
    String? tenantName,
    String? occupancyFlag,
    double? fixedCharge,
    double? variableCharge,
    double? previousDebt,
    double? paidAmount,
    double? remainingDebt,
    double? totalShare,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UnitChargeModel(
      id: id ?? this.id,
      monthId: monthId ?? this.monthId,
      unitId: unitId ?? this.unitId,
      unitNumber: unitNumber ?? this.unitNumber,
      ownerName: ownerName ?? this.ownerName,
      tenantName: tenantName ?? this.tenantName,
      occupancyFlag: occupancyFlag ?? this.occupancyFlag,
      fixedCharge: fixedCharge ?? this.fixedCharge,
      variableCharge: variableCharge ?? this.variableCharge,
      previousDebt: previousDebt ?? this.previousDebt,
      paidAmount: paidAmount ?? this.paidAmount,
      remainingDebt: remainingDebt ?? this.remainingDebt,
      totalShare: totalShare ?? this.totalShare,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, monthId, unitId, unitNumber];
}
