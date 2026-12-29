import 'package:equatable/equatable.dart';

/// Represents a residential complex.
/// Architecture supports multiple complexes.
/// Currently only "لاله ۲" is active.
class ComplexModel extends Equatable {
  final String id;
  final String name;
  final String? address;
  final int unitCount;
  final String? bankCardNumber;
  final String? bankName;
  final String? accountHolder;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  /// Each complex can have its own calculation rules in the future.
  /// For now we use the standard Laleh2 rules.
  final String calculationProfile; // e.g. 'laleh2_standard'

  const ComplexModel({
    required this.id,
    required this.name,
    this.address,
    required this.unitCount,
    this.bankCardNumber,
    this.bankName,
    this.accountHolder,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
    this.calculationProfile = 'laleh2_standard',
  });

  factory ComplexModel.laleh2() {
    return ComplexModel(
      id: 'laleh2',
      name: 'مجتمع لاله ۲',
      unitCount: 16,
      bankCardNumber: '۵۸۵۹-۴۷۱۰-۲۰۹۴-۵۰۰۶',
      bankName: 'بانک خاورمیانه',
      accountHolder: 'جلیلیان',
      createdAt: DateTime(2025, 1, 1),
      calculationProfile: 'laleh2_standard',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'unit_count': unitCount,
      'bank_card_number': bankCardNumber,
      'bank_name': bankName,
      'account_holder': accountHolder,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'calculation_profile': calculationProfile,
    };
  }

  factory ComplexModel.fromMap(Map<String, dynamic> map) {
    return ComplexModel(
      id: map['id'] as String,
      name: map['name'] as String,
      address: map['address'] as String?,
      unitCount: map['unit_count'] as int,
      bankCardNumber: map['bank_card_number'] as String?,
      bankName: map['bank_name'] as String?,
      accountHolder: map['account_holder'] as String?,
      isActive: (map['is_active'] as int) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
      calculationProfile: map['calculation_profile'] as String? ?? 'laleh2_standard',
    );
  }

  ComplexModel copyWith({
    String? id,
    String? name,
    String? address,
    int? unitCount,
    String? bankCardNumber,
    String? bankName,
    String? accountHolder,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? calculationProfile,
  }) {
    return ComplexModel(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      unitCount: unitCount ?? this.unitCount,
      bankCardNumber: bankCardNumber ?? this.bankCardNumber,
      bankName: bankName ?? this.bankName,
      accountHolder: accountHolder ?? this.accountHolder,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      calculationProfile: calculationProfile ?? this.calculationProfile,
    );
  }

  @override
  List<Object?> get props => [id, name, unitCount, isActive];
}
