class Warehouse {
  final int id;
  final String code;
  final String name;
  final String? description;
  final String address;
  final String city;
  final String? state;
  final String country;
  final String postalCode;
  final String contactPerson;
  final String contactEmail;
  final String contactPhone;
  final int totalCapacity;
  final int usedCapacity;
  final int availableCapacity;
  final int rackCapacity;
  final int binCapacity;
  final bool temperatureControlled;
  final int? minTemperature;
  final int? maxTemperature;
  final bool hasSecurity;
  final bool hasFireSystem;
  final bool active;
  final bool isDefault;
  final String status;
  final int locationCount;
  final int totalProducts;
  final int totalStockQuantity;
  final double totalStockValue;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Warehouse({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    required this.address,
    required this.city,
    this.state,
    required this.country,
    required this.postalCode,
    required this.contactPerson,
    required this.contactEmail,
    required this.contactPhone,
    required this.totalCapacity,
    required this.usedCapacity,
    required this.availableCapacity,
    required this.rackCapacity,
    required this.binCapacity,
    required this.temperatureControlled,
    this.minTemperature,
    this.maxTemperature,
    required this.hasSecurity,
    required this.hasFireSystem,
    required this.active,
    required this.isDefault,
    required this.status,
    required this.locationCount,
    required this.totalProducts,
    required this.totalStockQuantity,
    required this.totalStockValue,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Warehouse.fromJson(Map<String, dynamic> json) {
    return Warehouse(
      id: _parseInt(json['id']),
      code: json['code'] as String,
      name: json['name'] as String,
      description: json['description'],
      address: json['address'] as String,
      city: json['city'] as String,
      state: json['state'],
      country: json['country'] as String,
      postalCode: json['postalCode'] as String,
      contactPerson: json['contactPerson'] as String,
      contactEmail: json['contactEmail'] as String,
      contactPhone: json['contactPhone'] as String,
      totalCapacity: _parseInt(json['totalCapacity']),
      usedCapacity: _parseInt(json['usedCapacity']),
      availableCapacity: _parseInt(json['availableCapacity']),
      rackCapacity: _parseInt(json['rackCapacity']),
      binCapacity: _parseInt(json['binCapacity']),
      temperatureControlled: json['temperatureControlled'] as bool,
      minTemperature: json['minTemperature'] != null ? _parseInt(json['minTemperature']) : null,
      maxTemperature: json['maxTemperature'] != null ? _parseInt(json['maxTemperature']) : null,
      hasSecurity: json['hasSecurity'] as bool,
      hasFireSystem: json['hasFireSystem'] as bool,
      active: json['active'] as bool,
      isDefault: json['isDefault'] as bool,
      status: json['status'] as String,
      locationCount: _parseInt(json['locationCount']),
      totalProducts: _parseInt(json['totalProducts']),
      totalStockQuantity: _parseInt(json['totalStockQuantity']),
      totalStockValue: _parseDouble(json['totalStockValue']),
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  // Helper method to parse int from dynamic value (handles both int and double)
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  // Helper method to parse double from dynamic value
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}

class WarehouseCreateRequest {
  final String code;
  final String name;
  final String? description;
  final String address;
  final String city;
  final String? state;
  final String country;
  final String postalCode;
  final String contactPerson;
  final String contactEmail;
  final String contactPhone;
  final int totalCapacity;
  final int rackCapacity;
  final int binCapacity;
  final bool temperatureControlled;
  final int? minTemperature;
  final int? maxTemperature;
  final bool hasSecurity;
  final bool hasFireSystem;
  final bool active;

  WarehouseCreateRequest({
    required this.code,
    required this.name,
    this.description,
    required this.address,
    required this.city,
    this.state,
    required this.country,
    required this.postalCode,
    required this.contactPerson,
    required this.contactEmail,
    required this.contactPhone,
    required this.totalCapacity,
    required this.rackCapacity,
    required this.binCapacity,
    required this.temperatureControlled,
    this.minTemperature,
    this.maxTemperature,
    required this.hasSecurity,
    required this.hasFireSystem,
    required this.active,
  });

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'description': description,
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'postalCode': postalCode,
      'contactPerson': contactPerson,
      'contactEmail': contactEmail,
      'contactPhone': contactPhone,
      'totalCapacity': totalCapacity,
      'rackCapacity': rackCapacity,
      'binCapacity': binCapacity,
      'temperatureControlled': temperatureControlled,
      'minTemperature': minTemperature,
      'maxTemperature': maxTemperature,
      'hasSecurity': hasSecurity,
      'hasFireSystem': hasFireSystem,
      'active': active,
    };
  }
}

class WarehouseResponse {
  final List<Warehouse> warehouses;
  final int totalElements;
  final int totalPages;
  final int currentPage;
  final int size;

  WarehouseResponse({
    required this.warehouses,
    required this.totalElements,
    required this.totalPages,
    required this.currentPage,
    required this.size,
  });

  factory WarehouseResponse.fromJson(Map<String, dynamic> json) {
    return WarehouseResponse(
      warehouses: (json['content'] as List)
          .map((warehouse) => Warehouse.fromJson(warehouse))
          .toList(),
      totalElements: Warehouse._parseInt(json['totalElements']),
      totalPages: Warehouse._parseInt(json['totalPages']),
      currentPage: Warehouse._parseInt(json['number']),
      size: Warehouse._parseInt(json['size']),
    );
  }
}