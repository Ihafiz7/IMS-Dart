import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:ims/models/supplier_response.dart';

class SupplierService extends ChangeNotifier {
  final Dio _dio;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  SupplierService(Dio dio) : _dio = dio;

  Future<SupplierResponse> getSuppliers({int page = 0, int size = 10}) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('Fetching suppliers: page=$page, size=$size');
      
      final response = await _dio.get(
        '/ims/suppliers',
        queryParameters: {'page': page, 'size': size},
      );

      if (response.statusCode == 200) {
        print('Suppliers fetched successfully');
        final supplierResponse = SupplierResponse.fromJson(response.data);
        print('Found ${supplierResponse.content.length} suppliers');
        return supplierResponse;
      } else {
        throw Exception('Failed to load suppliers: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching suppliers: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Supplier> createSupplier(SupplierCreateRequest request) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('➕ Creating supplier: ${request.code} - ${request.name}');
      
      final response = await _dio.post(
        '/ims/suppliers',
        data: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Supplier created successfully');
        return Supplier.fromJson(response.data);
      } else {
        throw Exception('Failed to create supplier: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error creating supplier: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Supplier> updateSupplier(int id, SupplierCreateRequest request) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('✏️ Updating supplier ID: $id');
      
      final response = await _dio.put(
        '/ims/suppliers/$id',
        data: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200) {
        print('✅ Supplier updated successfully');
        return Supplier.fromJson(response.data);
      } else {
        throw Exception('Failed to update supplier: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error updating supplier: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteSupplier(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('🗑️ Deleting supplier ID: $id');
      
      final response = await _dio.delete(
        '/ims/suppliers/$id',
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ Supplier deleted successfully');
      } else {
        throw Exception('Failed to delete supplier: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error deleting supplier: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}