import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:ims/models/location_model.dart';

class LocationService extends ChangeNotifier {
  final Dio _dio;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  LocationService(Dio dio) : _dio = dio;

  Future<List<Location>> getAvailableLocations(int warehouseId) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('📍 Fetching locations for warehouse: $warehouseId');
      
      final response = await _dio.get(
        '/ims/locations/available',
        queryParameters: {'warehouseId': warehouseId},
      );

      if (response.statusCode == 200) {
        print('✅ Locations fetched successfully');
        final locations = LocationResponse.fromJson(response.data as List);
        print('📊 Found ${locations.locations.length} locations');
        return locations.locations;
      } else {
        throw Exception('Failed to load locations: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching locations: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Location> createLocation(int warehouseId, LocationCreateRequest request) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('➕ Creating location in warehouse $warehouseId: ${request.code} - ${request.name}');
      
      final response = await _dio.post(
        '/ims/locations/warehouses/$warehouseId/locations',
        data: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Location created successfully');
        return Location.fromJson(response.data);
      } else {
        throw Exception('Failed to create location: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error creating location: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Location> updateLocation(int locationId, LocationCreateRequest request) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('✏️ Updating location ID: $locationId');
      
      final response = await _dio.put(
        '/ims/locations/$locationId',
        data: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200) {
        print('✅ Location updated successfully');
        return Location.fromJson(response.data);
      } else {
        throw Exception('Failed to update location: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error updating location: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteLocation(int locationId) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('🗑️ Deleting location ID: $locationId');
      
      final response = await _dio.delete(
        '/ims/locations/$locationId',
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ Location deleted successfully');
      } else {
        throw Exception('Failed to delete location: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error deleting location: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}