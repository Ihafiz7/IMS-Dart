import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:ims/models/warehouse_model.dart';

class WarehouseService extends ChangeNotifier {
  final Dio _dio;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  WarehouseService(Dio dio) : _dio = dio;

  Future<WarehouseResponse> getWarehouses({int page = 0, int size = 10}) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('📦 Fetching warehouses: page=$page, size=$size');
      
      final response = await _dio.get(
        '/ims/warehouses',
        queryParameters: {'page': page, 'size': size},
      );

      if (response.statusCode == 200) {
        print('✅ Warehouses fetched successfully');
        final warehouseResponse = WarehouseResponse.fromJson(response.data);
        print('📊 Found ${warehouseResponse.warehouses.length} warehouses');
        return warehouseResponse;
      } else {
        throw Exception('Failed to load warehouses: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching warehouses: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Warehouse> createWarehouse(WarehouseCreateRequest request) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('➕ Creating warehouse: ${request.code} - ${request.name}');
      
      final response = await _dio.post(
        '/ims/warehouses',
        data: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Warehouse created successfully');
        return Warehouse.fromJson(response.data);
      } else {
        throw Exception('Failed to create warehouse: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error creating warehouse: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Warehouse> updateWarehouse(int id, WarehouseCreateRequest request) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('✏️ Updating warehouse ID: $id');
      
      final response = await _dio.put(
        '/ims/warehouses/$id',
        data: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200) {
        print('✅ Warehouse updated successfully');
        return Warehouse.fromJson(response.data);
      } else {
        throw Exception('Failed to update warehouse: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error updating warehouse: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteWarehouse(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('🗑️ Deleting warehouse ID: $id');
      
      final response = await _dio.delete(
        '/ims/warehouses/$id',
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ Warehouse deleted successfully');
      } else {
        throw Exception('Failed to delete warehouse: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error deleting warehouse: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}