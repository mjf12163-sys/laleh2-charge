import 'package:equatable/equatable.dart';

/// A residential unit inside a complex.
class UnitModel extends Equatable {
  final String id;
  final String complexId;
  final int unitNumber; // 1..16 for Laleh2
  final String? ownerName;
  final String? tenantName;

  /// 0 = مالک ساکن, 1 = واحد خالی, null/empty = normal tenant occupied
  final String? occupancyFlag;

  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const UnitModel({
    required this.id,
    required this.complexId,
    required this.unitNumber,
    this.ownerName,
    this.tenantName,
    this.occupancyFlag,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
  });

  bool get isEmptyUnit => occupancyFlag == '1';
  bool get isOwnerOccupied => occupancyFlag == '0' || occupancyFlag == null;

  String get displayName {
    if (tenantName != null && tenantName!.isNotEmpty) {
      return 'واحد $unitNumber - $tenantName';
    }
    if (ownerName != null && ownerName!.isNotEmpty) {
      return 'واحد $unitNumber - $ownerName';
    }
    return 'واحد $unitNumber';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'complex_id': complexId,
      'unit_number': unitNumber,
      'owner_name': ownerName,
      'tenant_name': tenantName,
      'occupancy_flag': occupancyFlag,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory UnitModel.fromMap(Map<String, dynamic> map) {
    return UnitModel(
      id: map['id'] as String,
      complexId: map['complex_id'] as String,
      unitNumber: map['unit_number'] as int,
      ownerName: map['owner_name'] as String?,
      tenantName: map['tenant_name'] as String?,
      occupancyFlag: map['occupancy_flag'] as String?,
      isActive: (map['is_active'] as int? ?? 1) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  UnitModel copyWith({
    String? id,
    String? complexId,
    int? unitNumber,
    String? ownerName,
    String? tenantName,
    String? occupancyFlag,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UnitModel(
      id: id ?? this.id,
      complexId: complexId ?? this.complexId,
      unitNumber: unitNumber ?? this.unitNumber,
      ownerName: ownerName ?? this.ownerName,
      tenantName: tenantName ?? this.tenantName,
      occupancyFlag: occupancyFlag ?? this.occupancyFlag,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, complexId, unitNumber, ownerName, tenantName];
}
