class Location {
  final int id;
  final String code;
  final String name;
  final String? zone;
  final String? aisle;
  final String? rack;
  final String? shelf;
  final String? bin;
  final String? section;
  final String? locationType;
  final double? maxWeight;
  final double? maxVolume;
  final int maxQuantity;
  final int currentQuantity;
  final double currentWeight;
  final double currentVolume;
  final bool pickable;
  final bool putaway;
  final bool fastMoving;
  final String status;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final int? warehouseId;

  Location({
    required this.id,
    required this.code,
    required this.name,
    this.zone,
    this.aisle,
    this.rack,
    this.shelf,
    this.bin,
    this.section,
    this.locationType,
    this.maxWeight,
    this.maxVolume,
    required this.maxQuantity,
    required this.currentQuantity,
    required this.currentWeight,
    required this.currentVolume,
    required this.pickable,
    required this.putaway,
    required this.fastMoving,
    required this.status,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    this.warehouseId,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      id: _parseInt(json['id']),
      code: json['code'] as String,
      name: json['name'] as String,
      zone: json['zone'],
      aisle: json['aisle'],
      rack: json['rack'],
      shelf: json['shelf'],
      bin: json['bin'],
      section: json['section'],
      locationType: json['locationType'],
      maxWeight: _parseDouble(json['maxWeight']),
      maxVolume: _parseDouble(json['maxVolume']),
      maxQuantity: _parseInt(json['maxQuantity']),
      currentQuantity: _parseInt(json['currentQuantity']),
      currentWeight: _parseDouble(json['currentWeight']),
      currentVolume: _parseDouble(json['currentVolume']),
      pickable: json['pickable'] as bool,
      putaway: json['putaway'] as bool,
      fastMoving: json['fastMoving'] as bool,
      status: json['status'] as String,
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      deleted: json['deleted'] as bool,
      warehouseId: _parseInt(json['warehouseId']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}

class LocationCreateRequest {
  final String code;
  final String name;
  final String? zone;
  final String? aisle;
  final String? rack;
  final String? shelf;
  final String? bin;
  final String? section;
  final String? locationType;
  final double? maxWeight;
  final double? maxVolume;
  final int maxQuantity;
  final bool pickable;
  final bool putaway;
  final bool fastMoving;
  final String? notes;

  LocationCreateRequest({
    required this.code,
    required this.name,
    this.zone,
    this.aisle,
    this.rack,
    this.shelf,
    this.bin,
    this.section,
    this.locationType,
    this.maxWeight,
    this.maxVolume,
    required this.maxQuantity,
    required this.pickable,
    required this.putaway,
    required this.fastMoving,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'zone': zone,
      'aisle': aisle,
      'rack': rack,
      'shelf': shelf,
      'bin': bin,
      'section': section,
      'locationType': locationType,
      'maxWeight': maxWeight,
      'maxVolume': maxVolume,
      'maxQuantity': maxQuantity,
      'pickable': pickable,
      'putaway': putaway,
      'fastMoving': fastMoving,
      'notes': notes,
    };
  }
}

class LocationResponse {
  final List<Location> locations;

  LocationResponse({
    required this.locations,
  });

  factory LocationResponse.fromJson(List<dynamic> json) {
    return LocationResponse(
      locations: json.map((location) => Location.fromJson(location)).toList(),
    );
  }
}