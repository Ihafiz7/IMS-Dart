import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:ims/models/product_model.dart';

class ProductService extends ChangeNotifier {
  final Dio _dio;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  ProductService(Dio dio) : _dio = dio;

  // Cache for products to avoid unnecessary API calls
  ProductResponse? _cachedResponse;
  Timer? _debounceTimer;

  Future<ProductResponse> getProducts({
    int? supplierId,
    int page = 0,
    int size = 10,
    bool forceRefresh = false,
  }) async {
    // Return cached data if available and not forcing refresh
    if (_cachedResponse != null && !forceRefresh && page == 0) {
      return _cachedResponse!;
    }

    // Don't set loading or notify here - handled by async operation
    try {
      print('📦 Fetching products: page=$page, size=$size');
      
      final queryParameters = {
        'page': page,
        'size': size,
        if (supplierId != null) 'supplierId': supplierId,
      };
      
      final response = await _dio.get(
        '/ims/products',
        queryParameters: queryParameters,
      );

      if (response.statusCode == 200) {
        print('✅ Products fetched successfully');
        final productResponse = ProductResponse.fromJson(response.data);
        print('📊 Found ${productResponse.products.length} products');
        
        // Cache the response
        if (page == 0) {
          _cachedResponse = productResponse;
        }
        
        return productResponse;
      } else {
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching products: $e');
      rethrow;
    }
  }

  // Debounced version for search/auto-refresh
  Future<ProductResponse> getProductsDebounced({
    int? supplierId,
    bool forceRefresh = false,
  }) async {
    _debounceTimer?.cancel();
    
    final completer = Completer<ProductResponse>();
    
    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      try {
        final result = await getProducts(
          supplierId: supplierId,
          forceRefresh: forceRefresh,
        );
        if (!completer.isCompleted) {
          completer.complete(result);
        }
      } catch (e) {
        if (!completer.isCompleted) {
          completer.completeError(e);
        }
      }
    });
    
    return completer.future;
  }

  Future<Product> createProduct(ProductCreateRequest request) async {
    try {
      print('➕ Creating product: ${request.name}');
      
      final response = await _dio.post(
        '/ims/products',
        data: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Product created successfully');
        // Invalidate cache
        _cachedResponse = null;
        return Product.fromJson(response.data);
      } else {
        throw Exception('Failed to create product: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error creating product: $e');
      rethrow;
    }
  }

  Future<Product> updateProduct(int id, ProductCreateRequest request) async {
    try {
      print('✏️ Updating product ID: $id');
      
      final response = await _dio.put(
        '/ims/products/$id',
        data: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200) {
        print('✅ Product updated successfully');
        // Invalidate cache
        _cachedResponse = null;
        return Product.fromJson(response.data);
      } else {
        throw Exception('Failed to update product: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error updating product: $e');
      rethrow;
    }
  }

  Future<void> deleteProduct(int id) async {
    try {
      print('🗑️ Deleting product ID: $id');
      
      final response = await _dio.delete(
        '/ims/products/$id',
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ Product deleted successfully');
        // Invalidate cache
        _cachedResponse = null;
      } else {
        throw Exception('Failed to delete product: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error deleting product: $e');
      rethrow;
    }
  }

  Future<Product?> getProductByBarcode(String barcode) async {
    try {
      print('🔍 Searching product by barcode: $barcode');
      
      final response = await _dio.get(
        '/ims/products/search',
        queryParameters: {'barcode': barcode},
      );

      if (response.statusCode == 200) {
        print('✅ Product found by barcode');
        return Product.fromJson(response.data);
      } else if (response.statusCode == 404) {
        print('⚠️ Product not found with barcode: $barcode');
        return null;
      } else {
        throw Exception('Failed to search product: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        print('⚠️ Product not found with barcode: $barcode');
        return null;
      }
      print('❌ Error searching product by barcode: $e');
      return null;
    } catch (e) {
      print('❌ Error searching product by barcode: $e');
      return null;
    }
  }

  // Manual notify methods for UI control
  void setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }

  void clearCache() {
    _cachedResponse = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}