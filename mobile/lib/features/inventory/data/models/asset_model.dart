class AssetModel {
  final String id;
  final String name;
  final String? description;
  final String assetCode;
  final String? categoryId;
  final String departmentId;
  final AssetType type;
  final AssetStatus status;
  final String? manufacturer;
  final String? modelNumber;
  final String? serialNumber;
  final DateTime? purchaseDate;
  final double? purchaseCost;
  final double? currentValue;
  final String? location;
  final String? imageUrl;
  final String? qrCodeData;
  final String? qrCodeSignature;
  final DateTime? qrGeneratedAt;
  final int stockQuantity;
  final int minStockLevel;
  final int? maxStockLevel;
  final String? unitOfMeasure;
  final DateTime? expiryDate;
  final DateTime? warrantyExpiry;
  final String? notes;
  final Map<String, dynamic>? metadata;
  final String? createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  AssetModel({
    required this.id,
    required this.name,
    this.description,
    required this.assetCode,
    this.categoryId,
    required this.departmentId,
    required this.type,
    required this.status,
    this.manufacturer,
    this.modelNumber,
    this.serialNumber,
    this.purchaseDate,
    this.purchaseCost,
    this.currentValue,
    this.location,
    this.imageUrl,
    this.qrCodeData,
    this.qrCodeSignature,
    this.qrGeneratedAt,
    this.stockQuantity = 1,
    this.minStockLevel = 0,
    this.maxStockLevel,
    this.unitOfMeasure,
    this.expiryDate,
    this.warrantyExpiry,
    this.notes,
    this.metadata,
    this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AssetModel.fromJson(Map<String, dynamic> json) {
    return AssetModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      assetCode: json['asset_code'] as String,
      categoryId: json['category_id'] as String?,
      departmentId: json['department_id'] as String,
      type: AssetType.fromString(json['type'] as String),
      status: AssetStatus.fromString(json['status'] as String),
      manufacturer: json['manufacturer'] as String?,
      modelNumber: json['model_number'] as String?,
      serialNumber: json['serial_number'] as String?,
      purchaseDate: json['purchase_date'] != null
          ? DateTime.parse(json['purchase_date'] as String)
          : null,
      purchaseCost: json['purchase_cost'] != null
          ? (json['purchase_cost'] as num).toDouble()
          : null,
      currentValue: json['current_value'] != null
          ? (json['current_value'] as num).toDouble()
          : null,
      location: json['location'] as String?,
      imageUrl: json['image_url'] as String?,
      qrCodeData: json['qr_code_data'] as String?,
      qrCodeSignature: json['qr_code_signature'] as String?,
      qrGeneratedAt: json['qr_generated_at'] != null
          ? DateTime.parse(json['qr_generated_at'] as String)
          : null,
      stockQuantity: json['stock_quantity'] as int? ?? 1,
      minStockLevel: json['min_stock_level'] as int? ?? 0,
      maxStockLevel: json['max_stock_level'] as int?,
      unitOfMeasure: json['unit_of_measure'] as String?,
      expiryDate: json['expiry_date'] != null
          ? DateTime.parse(json['expiry_date'] as String)
          : null,
      warrantyExpiry: json['warranty_expiry'] != null
          ? DateTime.parse(json['warranty_expiry'] as String)
          : null,
      notes: json['notes'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      createdBy: json['created_by'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'asset_code': assetCode,
      'category_id': categoryId,
      'department_id': departmentId,
      'type': type.toString(),
      'status': status.toString(),
      'manufacturer': manufacturer,
      'model_number': modelNumber,
      'serial_number': serialNumber,
      'purchase_date': purchaseDate?.toIso8601String(),
      'purchase_cost': purchaseCost,
      'current_value': currentValue,
      'location': location,
      'image_url': imageUrl,
      'qr_code_data': qrCodeData,
      'qr_code_signature': qrCodeSignature,
      'qr_generated_at': qrGeneratedAt?.toIso8601String(),
      'stock_quantity': stockQuantity,
      'min_stock_level': minStockLevel,
      'max_stock_level': maxStockLevel,
      'unit_of_measure': unitOfMeasure,
      'expiry_date': expiryDate?.toIso8601String(),
      'warranty_expiry': warrantyExpiry?.toIso8601String(),
      'notes': notes,
      'metadata': metadata,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  AssetModel copyWith({
    String? id,
    String? name,
    String? description,
    String? assetCode,
    String? categoryId,
    String? departmentId,
    AssetType? type,
    AssetStatus? status,
    String? manufacturer,
    String? modelNumber,
    String? serialNumber,
    DateTime? purchaseDate,
    double? purchaseCost,
    double? currentValue,
    String? location,
    String? imageUrl,
    String? qrCodeData,
    String? qrCodeSignature,
    DateTime? qrGeneratedAt,
    int? stockQuantity,
    int? minStockLevel,
    int? maxStockLevel,
    String? unitOfMeasure,
    DateTime? expiryDate,
    DateTime? warrantyExpiry,
    String? notes,
    Map<String, dynamic>? metadata,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AssetModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      assetCode: assetCode ?? this.assetCode,
      categoryId: categoryId ?? this.categoryId,
      departmentId: departmentId ?? this.departmentId,
      type: type ?? this.type,
      status: status ?? this.status,
      manufacturer: manufacturer ?? this.manufacturer,
      modelNumber: modelNumber ?? this.modelNumber,
      serialNumber: serialNumber ?? this.serialNumber,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      purchaseCost: purchaseCost ?? this.purchaseCost,
      currentValue: currentValue ?? this.currentValue,
      location: location ?? this.location,
      imageUrl: imageUrl ?? this.imageUrl,
      qrCodeData: qrCodeData ?? this.qrCodeData,
      qrCodeSignature: qrCodeSignature ?? this.qrCodeSignature,
      qrGeneratedAt: qrGeneratedAt ?? this.qrGeneratedAt,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      minStockLevel: minStockLevel ?? this.minStockLevel,
      maxStockLevel: maxStockLevel ?? this.maxStockLevel,
      unitOfMeasure: unitOfMeasure ?? this.unitOfMeasure,
      expiryDate: expiryDate ?? this.expiryDate,
      warrantyExpiry: warrantyExpiry ?? this.warrantyExpiry,
      notes: notes ?? this.notes,
      metadata: metadata ?? this.metadata,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum AssetType {
  durable,
  consumable;

  static AssetType fromString(String value) {
    return AssetType.values.firstWhere(
      (e) => e.toString().split('.').last.toLowerCase() == value.toLowerCase(),
      orElse: () => AssetType.durable,
    );
  }

  @override
  String toString() {
    return name[0].toUpperCase() + name.substring(1);
  }
}

enum AssetStatus {
  available,
  issued,
  maintenance,
  disposed,
  reserved;

  static AssetStatus fromString(String value) {
    return AssetStatus.values.firstWhere(
      (e) => e.toString().split('.').last.toLowerCase() == value.toLowerCase(),
      orElse: () => AssetStatus.available,
    );
  }

  @override
  String toString() {
    return name[0].toUpperCase() + name.substring(1);
  }
}

