import 'dart:convert';

class PurchaseOrder {
  final int? id;
  final String orderNumber;
  final String orderDate;
  final String? expectedDeliveryDate;
  final String? actualDeliveryDate;
  final String status;
  final String orderType;
  final String? paymentTerms;
  final String? shippingTerms;
  final String? deliveryMethod;
  final String? trackingNumber;
  final double subTotal;
  final double taxRate;
  final double taxAmount;
  final double shippingCost;
  final double discountAmount;
  final double totalAmount;
  final double paidAmount;
  final double dueAmount;
  final String? notes;
  final bool urgent;
  final bool recurring;
  final int? recurringPeriod;
  final String? nextOrderDate;
  final String? createdAt;
  final String? updatedAt;
  final bool deleted;
  final int supplierId;
  final int warehouseId;
  final List<PurchaseOrderItem> items;

  PurchaseOrder({
    this.id,
    required this.orderNumber,
    required this.orderDate,
    this.expectedDeliveryDate,
    this.actualDeliveryDate,
    required this.status,
    required this.orderType,
    this.paymentTerms,
    this.shippingTerms,
    this.deliveryMethod,
    this.trackingNumber,
    required this.subTotal,
    required this.taxRate,
    required this.taxAmount,
    required this.shippingCost,
    required this.discountAmount,
    required this.totalAmount,
    required this.paidAmount,
    required this.dueAmount,
    this.notes,
    required this.urgent,
    required this.recurring,
    this.recurringPeriod,
    this.nextOrderDate,
    this.createdAt,
    this.updatedAt,
    required this.deleted,
    required this.supplierId,
    required this.warehouseId,
    required this.items,
  });

  factory PurchaseOrder.fromJson(Map<String, dynamic> json) {
    return PurchaseOrder(
      id: json['id'],
      orderNumber: json['orderNumber'],
      orderDate: json['orderDate'],
      expectedDeliveryDate: json['expectedDeliveryDate'],
      actualDeliveryDate: json['actualDeliveryDate'],
      status: json['status'],
      orderType: json['orderType'],
      paymentTerms: json['paymentTerms'],
      shippingTerms: json['shippingTerms'],
      deliveryMethod: json['deliveryMethod'],
      trackingNumber: json['trackingNumber'],
      subTotal: (json['subTotal'] as num).toDouble(),
      taxRate: (json['taxRate'] as num).toDouble(),
      taxAmount: (json['taxAmount'] as num).toDouble(),
      shippingCost: (json['shippingCost'] as num).toDouble(),
      discountAmount: (json['discountAmount'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      paidAmount: (json['paidAmount'] as num).toDouble(),
      dueAmount: (json['dueAmount'] as num).toDouble(),
      notes: json['notes'],
      urgent: json['urgent'],
      recurring: json['recurring'],
      recurringPeriod: json['recurringPeriod'],
      nextOrderDate: json['nextOrderDate'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      deleted: json['deleted'],
      supplierId: json['supplierId'] ?? 0,
      warehouseId: json['warehouseId'] ?? 0,
      items: json['items'] != null
          ? (json['items'] as List)
              .map((item) => PurchaseOrderItem.fromJson(item))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'supplierId': supplierId,
      'warehouseId': warehouseId,
      'orderDate': orderDate,
      'expectedDeliveryDate': expectedDeliveryDate,
      'taxRate': taxRate,
      'shippingCost': shippingCost,
      'discountAmount': discountAmount,
      'urgent': urgent,
      'recurring': recurring,
      'recurringPeriod': recurringPeriod,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}

class PurchaseOrderItem {
  final int? id;
  final int productId;
  final int quantity;
  final double unitPrice;
  final double taxRate;
  final double discountRate;

  PurchaseOrderItem({
    this.id,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.taxRate,
    required this.discountRate,
  });

  factory PurchaseOrderItem.fromJson(Map<String, dynamic> json) {
    return PurchaseOrderItem(
      id: json['id'],
      productId: json['productId'],
      quantity: json['quantity'],
      unitPrice: (json['unitPrice'] as num).toDouble(),
      taxRate: (json['taxRate'] as num).toDouble(),
      discountRate: (json['discountRate'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'taxRate': taxRate,
      'discountRate': discountRate,
    };
  }
}

class PurchaseOrderResponse {
  final List<PurchaseOrder> content;
  final int totalElements;
  final int totalPages;
  final int pageNumber;
  final int pageSize;

  PurchaseOrderResponse({
    required this.content,
    required this.totalElements,
    required this.totalPages,
    required this.pageNumber,
    required this.pageSize,
  });

  factory PurchaseOrderResponse.fromJson(Map<String, dynamic> json) {
    return PurchaseOrderResponse(
      content: (json['content'] as List)
          .map((item) => PurchaseOrder.fromJson(item))
          .toList(),
      totalElements: json['totalElements'],
      totalPages: json['totalPages'],
      pageNumber: json['pageable']['pageNumber'],
      pageSize: json['pageable']['pageSize'],
    );
  }
}