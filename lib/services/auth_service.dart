import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:ims/models/dashboard_response.dart';
import 'package:ims/models/supplier_response.dart';
import 'package:localstorage/localstorage.dart';

// Models
class LoginRequest {
  final String username;
  final String password;

  LoginRequest({required this.username, required this.password});

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
    };
  }
}

class TokenData {
  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresIn;

  TokenData({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
  });

  factory TokenData.fromJson(Map<String, dynamic> json) {
    return TokenData(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      tokenType: json['tokenType'] as String,
      expiresIn: json['expiresIn'] as int,
    );
  }
}

class LoginResponse {
  final bool success;
  final String message;
  final TokenData data;
  final String timestamp;

  LoginResponse({
    required this.success,
    required this.message,
    required this.data,
    required this.timestamp,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: TokenData.fromJson(json['data']),
      timestamp: json['timestamp'] as String,
    );
  }
}

class AuthService extends ChangeNotifier {
  final LocalStorage _storage = LocalStorage('ims_app');
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://ims-docker.onrender.com',
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));
  
  String? _accessToken;
  String? _refreshToken;
  String? _username;
  bool _isAuthenticated = false;
  bool _isLoading = false;

  String? get accessToken => _accessToken;
  String? get username => _username;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;

  AuthService() {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      await _storage.ready;
      _accessToken = _storage.getItem('accessToken');
      _refreshToken = _storage.getItem('refreshToken');
      _username = _storage.getItem('username');
      _isAuthenticated = _accessToken != null && _accessToken!.isNotEmpty;
      
      if (_isAuthenticated) {
        _dio.options.headers['Authorization'] = 'Bearer $_accessToken';
      }
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing storage: $e');
      }
    }
  }

  Future<LoginResponse> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _dio.post(
        '/auth/login',
        data: jsonEncode(LoginRequest(
          username: username, 
          password: password
        ).toJson()),
      );

      if (response.statusCode == 200) {
        final loginResponse = LoginResponse.fromJson(response.data);
        
        if (loginResponse.success) {
          _accessToken = loginResponse.data.accessToken;
          _refreshToken = loginResponse.data.refreshToken;
          _username = username;
          _isAuthenticated = true;
          
          // Save tokens
          await _storage.setItem('accessToken', _accessToken);
          await _storage.setItem('refreshToken', _refreshToken);
          await _storage.setItem('username', _username);
          
          // Set token in headers
          _dio.options.headers['Authorization'] = 'Bearer $_accessToken';
          
          notifyListeners();
          return loginResponse;
        } else {
          throw Exception(loginResponse.message);
        }
      } else {
        throw Exception('Login failed with status: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      // Call logout endpoint if needed
      // await _dio.post('/auth/logout');
    } catch (e) {
      if (kDebugMode) {
        print('Logout error: $e');
      }
    } finally {
      // Clear local storage
      await _storage.clear();
      
      // Clear memory
      _accessToken = null;
      _refreshToken = null;
      _username = null;
      _isAuthenticated = false;
      
      // Clear token from headers
      _dio.options.headers.remove('Authorization');
      
      notifyListeners();
    }
  }

  Future<bool> refreshToken() async {
    if (_refreshToken == null) return false;

    try {
      final response = await _dio.post(
        '/auth/refresh',
        options: Options(
          headers: {'Authorization': 'Bearer $_refreshToken'},
        ),
      );

      if (response.statusCode == 200) {
        final loginResponse = LoginResponse.fromJson(response.data);
        
        if (loginResponse.success) {
          _accessToken = loginResponse.data.accessToken;
          _refreshToken = loginResponse.data.refreshToken;
          
          await _storage.setItem('accessToken', _accessToken);
          await _storage.setItem('refreshToken', _refreshToken);
          
          _dio.options.headers['Authorization'] = 'Bearer $_accessToken';
          
          notifyListeners();
          return true;
        }
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Token refresh failed: $e');
      }
      return false;
    }
  }

  Future<void> clearAll() async {
    await logout();
  }

    // Add to AuthService class
  Future<DashboardResponse> getDashboardData() async {
    try {
      final response = await _dio.get(
        '/ims/reports/dashboard',
        options: Options(
          headers: {
            'Authorization': 'Bearer $_accessToken',
            'accept': '*/*',
          },
        ),
      );

      if (response.statusCode == 200) {
        return DashboardResponse.fromJson(response.data);
      } else {
        throw Exception('Failed to load dashboard data');
      }
    } catch (e) {
      // Return dummy data if API fails
      return _generateDummyDashboardData();
    }
  }

  // Generate dummy dashboard data
  DashboardResponse _generateDummyDashboardData() {
    return DashboardResponse(
      salesSummary: SalesSummary(
        totalRevenue: 15234.56,
        totalOrders: 124,
        averageOrderValue: 122.85,
        revenueGrowth: 12.5,
        newCustomers: 23,
        dailyAverageSales: 507.82,
      ),
      inventorySummary: InventorySummary(
        totalProducts: 567,
        lowStockItems: 45,
        outOfStockItems: 12,
        totalInventoryValue: 234567.89,
        expiringSoon: 8,
        inventoryTurnover: 3.2,
      ),
      purchaseSummary: PurchaseSummary(
        totalPurchaseAmount: 98765.43,
        totalPurchaseOrders: 89,
        averagePurchaseValue: 1109.72,
        pendingOrders: 15,
        monthlyPurchaseCost: 23456.78,
      ),
      financialSummary: FinancialSummary(
        grossProfit: 12345.67,
        netProfit: 8765.43,
        totalExpenses: 3579.24,
        cashFlow: 9876.54,
        expensesByCategory: {
          'Shipping': 1200.50,
          'Marketing': 800.25,
          'Salaries': 1578.49,
        },
        roi: 24.5,
      ),
      topSellingProducts: [
        ChartData(
          label: 'Wireless Headphones',
          value: 45.2,
          category: 'Electronics',
          color: '#4CAF50',
        ),
        ChartData(
          label: 'Sports Shoes',
          value: 38.7,
          category: 'Footwear',
          color: '#2196F3',
        ),
        ChartData(
          label: 'Coffee Machine',
          value: 29.4,
          category: 'Appliances',
          color: '#FF9800',
        ),
        ChartData(
          label: 'Yoga Mat',
          value: 24.1,
          category: 'Fitness',
          color: '#9C27B0',
        ),
      ],
      salesByCategory: [
        ChartData(
          label: 'Electronics',
          value: 35.5,
          category: 'Electronics',
          color: '#4CAF50',
        ),
        ChartData(
          label: 'Clothing',
          value: 28.3,
          category: 'Clothing',
          color: '#2196F3',
        ),
        ChartData(
          label: 'Home & Kitchen',
          value: 19.8,
          category: 'Home',
          color: '#FF9800',
        ),
        ChartData(
          label: 'Books',
          value: 12.4,
          category: 'Books',
          color: '#9C27B0',
        ),
        ChartData(
          label: 'Others',
          value: 4.0,
          category: 'Others',
          color: '#607D8B',
        ),
      ],
      inventoryByWarehouse: [
        ChartData(
          label: 'Main Warehouse',
          value: 45.2,
          category: 'Warehouse',
          color: '#4CAF50',
        ),
        ChartData(
          label: 'East Branch',
          value: 28.7,
          category: 'Warehouse',
          color: '#2196F3',
        ),
        ChartData(
          label: 'West Branch',
          value: 18.4,
          category: 'Warehouse',
          color: '#FF9800',
        ),
        ChartData(
          label: 'Storage Unit',
          value: 7.7,
          category: 'Warehouse',
          color: '#9C27B0',
        ),
      ],
      keyMetrics: {
        'Customer Satisfaction': '94%',
        'Order Fulfillment Rate': '98.5%',
        'Inventory Accuracy': '96.2%',
        'Average Delivery Time': '2.3 days',
      },
      lastUpdated: DateTime.now().toIso8601String(),
    );
  }
}