class BorrowRequestModel {
  final String id;
  final String assetId;
  final String requestedBy;
  final String departmentId;
  final String? purpose;
  final DateTime? expectedReturnDate;
  final BorrowRequestStatus status;
  final bool approvalRequired;
  final String? approvedBy;
  final DateTime? approvedAt;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime updatedAt;

  BorrowRequestModel({
    required this.id,
    required this.assetId,
    required this.requestedBy,
    required this.departmentId,
    this.purpose,
    this.expectedReturnDate,
    required this.status,
    this.approvalRequired = true,
    this.approvedBy,
    this.approvedAt,
    this.rejectionReason,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BorrowRequestModel.fromJson(Map<String, dynamic> json) {
    return BorrowRequestModel(
      id: json['id'] as String,
      assetId: json['asset_id'] as String,
      requestedBy: json['requested_by'] as String,
      departmentId: json['department_id'] as String,
      purpose: json['purpose'] as String?,
      expectedReturnDate: json['expected_return_date'] != null
          ? DateTime.parse(json['expected_return_date'] as String)
          : null,
      status: BorrowRequestStatus.fromString(json['status'] as String),
      approvalRequired: json['approval_required'] as bool? ?? true,
      approvedBy: json['approved_by'] as String?,
      approvedAt: json['approved_at'] != null
          ? DateTime.parse(json['approved_at'] as String)
          : null,
      rejectionReason: json['rejection_reason'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'asset_id': assetId,
      'requested_by': requestedBy,
      'department_id': departmentId,
      'purpose': purpose,
      'expected_return_date': expectedReturnDate?.toIso8601String(),
      'status': status.toString(),
      'approval_required': approvalRequired,
      'approved_by': approvedBy,
      'approved_at': approvedAt?.toIso8601String(),
      'rejection_reason': rejectionReason,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

enum BorrowRequestStatus {
  pending,
  approved,
  rejected,
  cancelled,
  issued;

  static BorrowRequestStatus fromString(String value) {
    return BorrowRequestStatus.values.firstWhere(
      (e) => e.toString().split('.').last.toLowerCase() == value.toLowerCase(),
      orElse: () => BorrowRequestStatus.pending,
    );
  }

  @override
  String toString() {
    return name[0].toUpperCase() + name.substring(1);
  }
}

