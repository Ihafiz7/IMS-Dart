import 'package:flutter/material.dart';
import 'package:ims/models/supplier_response.dart';
import 'package:ims/screens/supplier_form_screen.dart';
import 'package:ims/services/supplier_service.dart';
import 'package:ims/utils/colors.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class SupplierListScreen extends StatefulWidget {
  const SupplierListScreen({super.key});

  @override
  State<SupplierListScreen> createState() => _SupplierListScreenState();
}

class _SupplierListScreenState extends State<SupplierListScreen> {
  late Future<SupplierResponse> _suppliersFuture;
  final DateFormat _dateFormat = DateFormat('MMM dd, yyyy');
  int _currentPage = 0;
  final int _pageSize = 10;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _loadSuppliers();
  }

  Future<void> _loadSuppliers({int page = 0}) async {
    setState(() {
      _currentPage = page;
      _suppliersFuture = _fetchSuppliers(page: page);
    });
  }

  Future<SupplierResponse> _fetchSuppliers({int page = 0}) async {
    final supplierService = Provider.of<SupplierService>(context, listen: false);
    return await supplierService.getSuppliers(page: page, size: _pageSize);
  }

  Future<void> _refreshSuppliers() async {
    await _loadSuppliers(page: 0);
  }

  Future<void> _loadMoreSuppliers() async {
    if (_isLoadingMore) return;

    setState(() => _isLoadingMore = true);

    try {
      final supplierService = Provider.of<SupplierService>(context, listen: false);
      final nextPageSuppliers = await supplierService.getSuppliers(
        page: _currentPage + 1,
        size: _pageSize,
      );

      setState(() {
        _currentPage++;
        _suppliersFuture = Future.value(nextPageSuppliers);
      });
    } finally {
      setState(() => _isLoadingMore = false);
    }
  }

  void _navigateToAddSupplier() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SupplierFormScreen(),
      ),
    ).then((_) => _refreshSuppliers());
  }

  void _navigateToEditSupplier(Supplier supplier) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SupplierFormScreen(supplier: supplier),
      ),
    ).then((_) => _refreshSuppliers());
  }

  void _showDeleteDialog(Supplier supplier) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Supplier'),
        content: Text('Are you sure you want to delete "${supplier.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteSupplier(supplier.id);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteSupplier(int id) async {
    try {
      final supplierService = Provider.of<SupplierService>(context, listen: false);
      await supplierService.deleteSupplier(id);
      _refreshSuppliers();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Supplier deleted successfully'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error deleting supplier: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final supplierService = Provider.of<SupplierService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Suppliers'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshSuppliers,
            tooltip: 'Refresh',
          ),
        ],
      ),
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddSupplier,
        backgroundColor: AppColors.accentGreen,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshSuppliers,
        color: AppColors.accentGreen,
        child: Column(
          children: [
            // Stats Summary
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: FutureBuilder<SupplierResponse>(
                future: _suppliersFuture,
                builder: (context, snapshot) {
                  final activeCount = snapshot.data?.content
                      .where((s) => s.status == 'ACTIVE')
                      .length ?? 0;
                  final totalPages = snapshot.data?.totalPages ?? 1;
                  
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        label: 'Total',
                        value: snapshot.data?.totalElements.toString() ?? '0',
                        icon: Icons.business,
                        color: AppColors.primaryGreen,
                      ),
                      _buildStatItem(
                        label: 'Active',
                        value: activeCount.toString(),
                        icon: Icons.check_circle,
                        color: AppColors.success,
                      ),
                      _buildStatItem(
                        label: 'Page',
                        value: '${_currentPage + 1}/$totalPages',
                        icon: Icons.list,
                        color: AppColors.info,
                      ),
                    ],
                  );
                },
              ),
            ),

            // Supplier List
            Expanded(
              child: FutureBuilder<SupplierResponse>(
                future: _suppliersFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, size: 64, color: Colors.red),
                          const SizedBox(height: 16),
                          const Text(
                            'Failed to load suppliers',
                            style: TextStyle(fontSize: 18),
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: _refreshSuppliers,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accentGreen,
                            ),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  final supplierResponse = snapshot.data!;

                  if (supplierResponse.empty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.business,
                            size: 80,
                            color: AppColors.primaryGreen.withOpacity(0.3),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'No Suppliers Found',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkGrey,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Add your first supplier using the + button',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.darkGrey,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: supplierResponse.content.length + 1,
                    itemBuilder: (context, index) {
                      if (index == supplierResponse.content.length) {
                        if (_isLoadingMore) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        
                        if (!supplierResponse.last) {
                          return Padding(
                            padding: const EdgeInsets.all(16),
                            child: ElevatedButton(
                              onPressed: _loadMoreSuppliers,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.background,
                                foregroundColor: AppColors.primaryGreen,
                              ),
                              child: const Text('Load More Suppliers'),
                            ),
                          );
                        }
                        
                        return const SizedBox();
                      }

                      final supplier = supplierResponse.content[index];
                      return _buildSupplierCard(supplier);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.darkGrey,
          ),
        ),
      ],
    );
  }

  Widget _buildSupplierCard(Supplier supplier) {
    final ratingValue = supplier.rating ?? 0;
    final notes = supplier.notes ?? '';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with actions
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        supplier.code,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.darkGrey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        supplier.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkGreen,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: supplier.status == 'ACTIVE'
                        ? AppColors.success.withOpacity(0.1)
                        : Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: supplier.status == 'ACTIVE'
                          ? AppColors.success
                          : Colors.grey,
                    ),
                  ),
                  child: Text(
                    supplier.status,
                    style: TextStyle(
                      fontSize: 12,
                      color: supplier.status == 'ACTIVE'
                          ? AppColors.success
                          : Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Quick info
            Row(
              children: [
                Icon(Icons.person, size: 16, color: AppColors.darkGrey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    supplier.contactPerson,
                    style: const TextStyle(fontSize: 14, color: AppColors.darkGrey),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                Icon(Icons.email, size: 16, color: AppColors.darkGrey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    supplier.email,
                    style: const TextStyle(fontSize: 14, color: AppColors.darkGrey),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Stats row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Credit Limit', style: TextStyle(fontSize: 12, color: AppColors.darkGrey.withOpacity(0.7))),
                    Text(
                      '${supplier.currencyCode} ${supplier.creditLimit.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryGreen),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Rating', style: TextStyle(fontSize: 12, color: AppColors.darkGrey.withOpacity(0.7))),
                    ratingValue > 0
                        ? Row(
                            children: List.generate(5, (i) => Icon(
                              i < ratingValue ? Icons.star : Icons.star_border,
                              size: 16,
                              color: i < ratingValue ? Colors.amber : AppColors.darkGrey,
                            )),
                          )
                        : const Text('Not rated', style: TextStyle(fontSize: 12, color: AppColors.darkGrey)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Added', style: TextStyle(fontSize: 12, color: AppColors.darkGrey.withOpacity(0.7))),
                    Text(
                      _dateFormat.format(supplier.createdAt),
                      style: const TextStyle(fontSize: 12, color: AppColors.darkGrey),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _navigateToEditSupplier(supplier),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryGreen,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showDeleteDialog(supplier),
                    icon: const Icon(Icons.delete, size: 16),
                    label: const Text('Delete'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}