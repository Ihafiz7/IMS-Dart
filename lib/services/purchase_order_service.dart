import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:ims/models/purchase_order.dart';

class PurchaseOrderService extends ChangeNotifier {
  final Dio _dio;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  List<PurchaseOrder> _purchaseOrders = [];
  List<PurchaseOrder> get purchaseOrders => _purchaseOrders;
  
  int _currentPage = 0;
  int get currentPage => _currentPage;
  
  int _totalPages = 0;
  int get totalPages => _totalPages;
  
  int _totalElements = 0;
  int get totalElements => _totalElements;

  PurchaseOrderService(Dio dio) : _dio = dio;

  Future<void> loadPurchaseOrders({int page = 0, int size = 10}) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('📋 Fetching purchase orders: page=$page, size=$size');
      
      final response = await _dio.get(
        '/ims/purchase-orders',
        queryParameters: {'page': page, 'size': size},
      );

      if (response.statusCode == 200) {
        final purchaseOrderResponse = PurchaseOrderResponse.fromJson(response.data);
        
        _purchaseOrders = purchaseOrderResponse.content;
        _totalElements = purchaseOrderResponse.totalElements;
        _totalPages = purchaseOrderResponse.totalPages;
        _currentPage = purchaseOrderResponse.pageNumber;
        
        print('✅ Found ${_purchaseOrders.length} purchase orders');
        print('📊 Total: $_totalElements, Pages: $_totalPages');
      } else {
        throw Exception('Failed to load purchase orders: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching purchase orders: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshPurchaseOrders() async {
    await loadPurchaseOrders(page: 0);
  }

  Future<void> loadNextPage() async {
    if (_currentPage < _totalPages - 1) {
      await loadPurchaseOrders(page: _currentPage + 1);
    }
  }

  Future<void> loadPreviousPage() async {
    if (_currentPage > 0) {
      await loadPurchaseOrders(page: _currentPage - 1);
    }
  }

  Future<PurchaseOrder> getPurchaseOrderById(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('🔍 Fetching purchase order ID: $id');
      
      final response = await _dio.get('/ims/purchase-orders/$id');

      if (response.statusCode == 200) {
        print('✅ Purchase order fetched successfully');
        return PurchaseOrder.fromJson(response.data);
      } else {
        throw Exception('Failed to fetch purchase order: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching purchase order: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<PurchaseOrder> createPurchaseOrder(PurchaseOrder order) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('➕ Creating purchase order for supplier: ${order.supplierId}');
      
      final response = await _dio.post(
        '/ims/purchase-orders',
        data: jsonEncode(order.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Purchase order created successfully');
        final newOrder = PurchaseOrder.fromJson(response.data);
        
        // Add to beginning of list and refresh
        _purchaseOrders.insert(0, newOrder);
        notifyListeners();
        
        return newOrder;
      } else {
        throw Exception('Failed to create purchase order: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error creating purchase order: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<PurchaseOrder> updatePurchaseOrder(int id, PurchaseOrder order) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('✏️ Updating purchase order ID: $id');
      
      final response = await _dio.put(
        '/ims/purchase-orders/$id',
        data: jsonEncode(order.toJson()),
      );

      if (response.statusCode == 200) {
        print('✅ Purchase order updated successfully');
        final updatedOrder = PurchaseOrder.fromJson(response.data);
        
        // Update in local list
        final index = _purchaseOrders.indexWhere((o) => o.id == id);
        if (index != -1) {
          _purchaseOrders[index] = updatedOrder;
          notifyListeners();
        }
        
        return updatedOrder;
      } else {
        throw Exception('Failed to update purchase order: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error updating purchase order: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deletePurchaseOrder(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('🗑️ Deleting purchase order ID: $id');
      
      final response = await _dio.delete('/ims/purchase-orders/$id');

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ Purchase order deleted successfully');
        
        // Remove from local list
        _purchaseOrders.removeWhere((order) => order.id == id);
        notifyListeners();
      } else {
        throw Exception('Failed to delete purchase order: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error deleting purchase order: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<PurchaseOrder> updatePurchaseOrderStatus(int id, String status) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('🔄 Updating purchase order status: $id -> $status');
      
      final response = await _dio.patch(
        '/ims/purchase-orders/$id/status',
        data: {'status': status},
      );

      if (response.statusCode == 200) {
        print('✅ Purchase order status updated successfully');
        final updatedOrder = PurchaseOrder.fromJson(response.data);
        
        // Update in local list
        final index = _purchaseOrders.indexWhere((o) => o.id == id);
        if (index != -1) {
          _purchaseOrders[index] = updatedOrder;
          notifyListeners();
        }
        
        return updatedOrder;
      } else {
        throw Exception('Failed to update status: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error updating purchase order status: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Helper method to calculate totals
  double get totalOrderValue {
    return _purchaseOrders.fold(0, (sum, order) => sum + order.totalAmount);
  }

  double get totalPaidAmount {
    return _purchaseOrders.fold(0, (sum, order) => sum + order.paidAmount);
  }

  double get totalDueAmount {
    return _purchaseOrders.fold(0, (sum, order) => sum + order.dueAmount);
  }

  // Get urgent orders
  List<PurchaseOrder> get urgentOrders {
    return _purchaseOrders.where((order) => order.urgent).toList();
  }

  // Get orders by status
  List<PurchaseOrder> getOrdersByStatus(String status) {
    return _purchaseOrders.where((order) => order.status == status).toList();
  }

  // Clear all data (useful for logout)
  void clearData() {
    _purchaseOrders.clear();
    _currentPage = 0;
    _totalPages = 0;
    _totalElements = 0;
    notifyListeners();
  }
}