import 'package:ims/models/supplier_response.dart';

class Product {
  final int id;
  final String sku;
  final String name;
  final String description;
  final double costPrice;
  final double sellingPrice;
  final double wholesalePrice;
  final String weight;
  final String dimensions;
  final String color;
  final String material;
  final String barcode;
  final String? qrCodeImageUrl;
  final String? barcodeImageUrl;
  final String qrCodeData;
  final String barcodeType;
  final String? serialNumberPattern;
  final int minStockLevel;
  final int maxStockLevel;
  final int reorderPoint;
  final int currentStock;
  final String? category;
  final Supplier? preferredSupplier;
  final String status;
  final bool trackInventory;
  final bool allowBackorders;
  final String? primaryImage;
  final List<String>? galleryImages;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final String? qrCodeBase64;
  final String? barcodeBase64;

  Product({
    required this.id,
    required this.sku,
    required this.name,
    required this.description,
    required this.costPrice,
    required this.sellingPrice,
    required this.wholesalePrice,
    required this.weight,
    required this.dimensions,
    required this.color,
    required this.material,
    required this.barcode,
    this.qrCodeImageUrl,
    this.barcodeImageUrl,
    required this.qrCodeData,
    required this.barcodeType,
    this.serialNumberPattern,
    required this.minStockLevel,
    required this.maxStockLevel,
    required this.reorderPoint,
    required this.currentStock,
    this.category,
    this.preferredSupplier,
    required this.status,
    required this.trackInventory,
    required this.allowBackorders,
    this.primaryImage,
    this.galleryImages,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    this.qrCodeBase64,
    this.barcodeBase64,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: _parseInt(json['id']),
      sku: json['sku'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      costPrice: _parseDouble(json['costPrice']),
      sellingPrice: _parseDouble(json['sellingPrice']),
      wholesalePrice: _parseDouble(json['wholesalePrice']),
      weight: json['weight'] as String,
      dimensions: json['dimensions'] as String,
      color: json['color'] as String,
      material: json['material'] as String,
      barcode: json['barcode'] as String,
      qrCodeImageUrl: json['qrCodeImageUrl'],
      barcodeImageUrl: json['barcodeImageUrl'],
      qrCodeData: json['qrCodeData'] as String,
      barcodeType: json['barcodeType'] as String,
      serialNumberPattern: json['serialNumberPattern'],
      minStockLevel: _parseInt(json['minStockLevel']),
      maxStockLevel: _parseInt(json['maxStockLevel']),
      reorderPoint: _parseInt(json['reorderPoint']),
      currentStock: _parseInt(json['currentStock']),
      category: json['category'],
      preferredSupplier: json['preferredSupplier'] != null 
          ? Supplier.fromJson(json['preferredSupplier']) 
          : null,
      status: json['status'] as String,
      trackInventory: json['trackInventory'] as bool,
      allowBackorders: json['allowBackorders'] as bool,
      primaryImage: json['primaryImage'],
      galleryImages: json['galleryImages'] != null 
          ? List<String>.from(json['galleryImages']) 
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      deleted: json['deleted'] as bool,
      qrCodeBase64: json['qrCodeBase64'],
      barcodeBase64: json['barcodeBase64'],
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

class ProductCreateRequest {
  final String name;
  final String description;
  final double costPrice;
  final double sellingPrice;
  final double wholesalePrice;
  final String weight;
  final String dimensions;
  final String color;
  final String material;
  final int minStockLevel;
  final int maxStockLevel;
  final int reorderPoint;
  final int? supplierId;
  final bool trackInventory;
  final bool allowBackorders;
  final String? category;

  ProductCreateRequest({
    required this.name,
    required this.description,
    required this.costPrice,
    required this.sellingPrice,
    required this.wholesalePrice,
    required this.weight,
    required this.dimensions,
    required this.color,
    required this.material,
    required this.minStockLevel,
    required this.maxStockLevel,
    required this.reorderPoint,
    this.supplierId,
    required this.trackInventory,
    required this.allowBackorders,
    this.category,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'costPrice': costPrice,
      'sellingPrice': sellingPrice,
      'wholesalePrice': wholesalePrice,
      'weight': weight,
      'dimensions': dimensions,
      'color': color,
      'material': material,
      'minStockLevel': minStockLevel,
      'maxStockLevel': maxStockLevel,
      'reorderPoint': reorderPoint,
      'supplierId': supplierId,
      'trackInventory': trackInventory,
      'allowBackorders': allowBackorders,
      'category': category,
    };
  }
}

class ProductResponse {
  final List<Product> products;
  final int totalElements;
  final int totalPages;
  final int currentPage;
  final int size;

  ProductResponse({
    required this.products,
    required this.totalElements,
    required this.totalPages,
    required this.currentPage,
    required this.size,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    return ProductResponse(
      products: (json['content'] as List)
          .map((product) => Product.fromJson(product))
          .toList(),
      totalElements: Product._parseInt(json['totalElements']),
      totalPages: Product._parseInt(json['totalPages']),
      currentPage: Product._parseInt(json['number']),
      size: Product._parseInt(json['size']),
    );
  }
}