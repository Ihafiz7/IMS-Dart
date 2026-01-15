import 'package:flutter/material.dart';
import 'package:ims/models/warehouse_model.dart';
import 'package:ims/services/warehouse_service.dart';
import 'package:ims/utils/colors.dart';
import 'package:ims/screens/add_warehouse_screen.dart';
import 'package:provider/provider.dart';

class WarehouseScreen extends StatefulWidget {
  const WarehouseScreen({super.key});

  @override
  State<WarehouseScreen> createState() => _WarehouseScreenState();
}

class _WarehouseScreenState extends State<WarehouseScreen> {
  WarehouseResponse? _warehouseResponse;
  bool _isLoading = true;
  String? _errorMessage;
  int _currentPage = 0;
  final int _pageSize = 10;

  @override
  void initState() {
    super.initState();
    // Load data after widget is built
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
        page: _currentPage,
        size: _pageSize,
      );
      
      setState(() {
        _warehouseResponse = response;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Widget _buildWarehouseCard(Warehouse warehouse) {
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
                            Icons.warehouse,
                            color: AppColors.primaryGreen,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            warehouse.name,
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
                        'Code: ${warehouse.code}',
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
                    color: warehouse.active
                        ? AppColors.lightGreen.withOpacity(0.2)
                        : AppColors.grey.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    warehouse.active ? 'Active' : 'Inactive',
                    style: TextStyle(
                      color: warehouse.active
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
            Text(
              '📍 ${warehouse.address}, ${warehouse.city}, ${warehouse.country}',
              style: const TextStyle(
                color: AppColors.darkGrey,
                fontSize: 14,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.person,
                  color: AppColors.primaryGreen,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  warehouse.contactPerson,
                  style: const TextStyle(
                    color: AppColors.grey,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(
                  Icons.phone,
                  color: AppColors.primaryGreen,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  warehouse.contactPhone,
                  style: const TextStyle(
                    color: AppColors.grey,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCapacityIndicator(
                  'Total',
                  warehouse.totalCapacity.toString(),
                  AppColors.primaryGreen,
                ),
                _buildCapacityIndicator(
                  'Used',
                  '${warehouse.usedCapacity}',
                  AppColors.lightGreen,
                ),
                _buildCapacityIndicator(
                  'Available',
                  '${warehouse.availableCapacity}',
                  AppColors.accentGreen,
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: warehouse.totalCapacity > 0
                  ? warehouse.usedCapacity / warehouse.totalCapacity
                  : 0,
              backgroundColor: AppColors.lightGrey,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primaryGreen,
              ),
              minHeight: 6,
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
        title: const Text('Warehouses'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadWarehouses,
            tooltip: 'Refresh',
          ),
        ],
      ),
      backgroundColor: AppColors.background,
      body: _isLoading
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
                        'Failed to load warehouses',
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
                        onPressed: _loadWarehouses,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _warehouseResponse == null || _warehouseResponse!.warehouses.isEmpty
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
                            'No Warehouses Found',
                            style: TextStyle(
                              fontSize: 18,
                              color: AppColors.darkGrey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Add your first warehouse to get started',
                            style: TextStyle(
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          color: AppColors.white,
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline,
                                color: AppColors.info,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Total ${_warehouseResponse!.totalElements} warehouses found',
                                  style: const TextStyle(
                                    color: AppColors.darkGrey,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: () async {
                              await _loadWarehouses();
                            },
                            color: AppColors.primaryGreen,
                            child: ListView.builder(
                              itemCount: _warehouseResponse!.warehouses.length,
                              itemBuilder: (context, index) {
                                return _buildWarehouseCard(
                                  _warehouseResponse!.warehouses[index],
                                );
                              },
                            ),
                          ),
                        ),
                        if (_warehouseResponse!.totalPages > 1)
                          Container(
                            color: AppColors.white,
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.arrow_back_ios),
                                  onPressed: _currentPage > 0
                                      ? () {
                                          setState(() {
                                            _currentPage--;
                                          });
                                          _loadWarehouses();
                                        }
                                      : null,
                                  color: _currentPage > 0
                                      ? AppColors.primaryGreen
                                      : AppColors.grey,
                                ),
                                Text(
                                  'Page ${_currentPage + 1} of ${_warehouseResponse!.totalPages}',
                                  style: const TextStyle(
                                    color: AppColors.darkGrey,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.arrow_forward_ios),
                                  onPressed: _currentPage < _warehouseResponse!.totalPages - 1
                                      ? () {
                                          setState(() {
                                            _currentPage++;
                                          });
                                          _loadWarehouses();
                                        }
                                      : null,
                                  color: _currentPage < _warehouseResponse!.totalPages - 1
                                      ? AppColors.primaryGreen
                                      : AppColors.grey,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddWarehouseScreen(),
            ),
          );
          _loadWarehouses();
        },
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}