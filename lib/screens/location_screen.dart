import 'package:flutter/material.dart';
import 'package:ims/models/location_model.dart';
import 'package:ims/models/warehouse_model.dart';
import 'package:ims/services/location_service.dart';
import 'package:ims/services/warehouse_service.dart';
import 'package:ims/utils/colors.dart';
import 'package:ims/screens/add_location_screen.dart';
import 'package:provider/provider.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  Warehouse? _selectedWarehouse;
  List<Location> _locations = [];
  bool _isLoading = true;
  String? _errorMessage;
  final List<Warehouse> _warehouses = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadWarehouses();
    });
  }

  Future<void> _loadWarehouses() async {
    final warehouseService = context.read<WarehouseService>();
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await warehouseService.getWarehouses(
        page: 0,
        size: 100,
      );
      
      setState(() {
        _warehouses.clear();
        _warehouses.addAll(response.warehouses);
        if (_warehouses.isNotEmpty && _selectedWarehouse == null) {
          _selectedWarehouse = _warehouses.first;
          _loadLocations();
        } else {
          _isLoading = false;
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadLocations() async {
    if (_selectedWarehouse == null) return;

    final locationService = context.read<LocationService>();
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final locations = await locationService.getAvailableLocations(_selectedWarehouse!.id);
      
      setState(() {
        _locations = locations;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Widget _buildLocationCard(Location location) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: AppColors.primaryGreen,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            location.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkGrey,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Code: ${location.code}',
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: location.status == 'AVAILABLE'
                        ? AppColors.lightGreen.withOpacity(0.2)
                        : AppColors.grey.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    location.status,
                    style: TextStyle(
                      color: location.status == 'AVAILABLE'
                          ? AppColors.darkGreen
                          : AppColors.grey,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (location.zone != null || location.aisle != null || location.rack != null)
              Text(
                '📍 ${[location.zone, location.aisle, location.rack].where((e) => e != null && e.isNotEmpty).join(' → ')}',
                style: const TextStyle(
                  color: AppColors.darkGrey,
                  fontSize: 14,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            if (location.shelf != null || location.bin != null)
              Text(
                '📦 Shelf: ${location.shelf ?? 'N/A'}, Bin: ${location.bin ?? 'N/A'}',
                style: const TextStyle(
                  color: AppColors.grey,
                  fontSize: 14,
                ),
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCapacityIndicator(
                  'Max Qty',
                  location.maxQuantity.toString(),
                  AppColors.primaryGreen,
                ),
                _buildCapacityIndicator(
                  'Current',
                  '${location.currentQuantity}',
                  AppColors.lightGreen,
                ),
                _buildCapacityIndicator(
                  'Available',
                  '${location.maxQuantity - location.currentQuantity}',
                  AppColors.accentGreen,
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: location.maxQuantity > 0
                  ? location.currentQuantity / location.maxQuantity
                  : 0,
              backgroundColor: AppColors.lightGrey,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primaryGreen,
              ),
              minHeight: 6,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (location.pickable)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.success, width: 0.5),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.shopping_cart,
                          size: 14,
                          color: AppColors.success,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Pickable',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (location.putaway)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.info.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.info, width: 0.5),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.inventory,
                          size: 14,
                          color: AppColors.info,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Putaway',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.info,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (location.fastMoving)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.warning, width: 0.5),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.flash_on,
                          size: 14,
                          color: AppColors.warning,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Fast Moving',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.warning,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Updated: ${location.updatedAt.day}/${location.updatedAt.month}/${location.updatedAt.year}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCapacityIndicator(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Locations'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _selectedWarehouse != null ? _loadLocations : null,
            tooltip: 'Refresh',
          ),
        ],
      ),
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Warehouse selector
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.white,
            child: Row(
              children: [
                const Icon(
                  Icons.warehouse,
                  color: AppColors.primaryGreen,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButton<Warehouse>(
                    value: _selectedWarehouse,
                    isExpanded: true,
                    hint: const Text('Select Warehouse'),
                    items: _warehouses.map((warehouse) {
                      return DropdownMenuItem<Warehouse>(
                        value: warehouse,
                        child: Text(
                          '${warehouse.code} - ${warehouse.name}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (Warehouse? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedWarehouse = newValue;
                        });
                        _loadLocations();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryGreen,
                    ),
                  )
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: AppColors.error,
                              size: 64,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Failed to load locations',
                              style: TextStyle(
                                fontSize: 18,
                                color: AppColors.darkGrey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 32),
                              child: Text(
                                _errorMessage!,
                                style: const TextStyle(
                                  color: AppColors.grey,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _selectedWarehouse != null ? _loadLocations : _loadWarehouses,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryGreen,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : _selectedWarehouse == null
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.warehouse_outlined,
                                  color: AppColors.grey,
                                  size: 80,
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Select a Warehouse',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: AppColors.darkGrey,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Choose a warehouse to view its locations',
                                  style: TextStyle(
                                    color: AppColors.grey,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : _locations.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.location_off,
                                      color: AppColors.grey,
                                      size: 80,
                                    ),
                                    const SizedBox(height: 16),
                                    const Text(
                                      'No Locations Found',
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: AppColors.darkGrey,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Add locations to this warehouse',
                                      style: TextStyle(
                                        color: AppColors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: () async {
                                  await _loadLocations();
                                },
                                color: AppColors.primaryGreen,
                                child: ListView.builder(
                                  itemCount: _locations.length,
                                  itemBuilder: (context, index) {
                                    return _buildLocationCard(_locations[index]);
                                  },
                                ),
                              ),
          ),
        ],
      ),
      floatingActionButton: _selectedWarehouse != null
          ? FloatingActionButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddLocationScreen(
                      warehouseId: _selectedWarehouse!.id,
                      warehouseName: _selectedWarehouse!.name,
                    ),
                  ),
                );
                _loadLocations();
              },
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}