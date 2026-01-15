import 'package:flutter/material.dart';
import 'package:ims/models/dashboard_response.dart';
import 'package:ims/screens/location_screen.dart';
import 'package:ims/screens/product_screen.dart';
import 'package:ims/screens/purchase_order_screen.dart';
import 'package:ims/screens/warehouse_screen.dart';
import 'package:ims/services/auth_service.dart';
import 'package:ims/utils/colors.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<DashboardResponse> _dashboardFuture;
  final DateFormat _dateFormat = DateFormat('MMM dd, yyyy HH:mm');
  int _selectedDrawerIndex = 0; // Add this

  @override
  void initState() {
    super.initState();
    _dashboardFuture = _loadDashboardData();
  }

  Future<DashboardResponse> _loadDashboardData() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    return await authService.getDashboardData();
  }

  Future<void> _refreshData() async {
    setState(() {
      _dashboardFuture = _loadDashboardData();
    });
  }

  // Add this method for drawer navigation
  void _onDrawerItemSelected(int index) {
    setState(() {
      _selectedDrawerIndex = index;
    });

    Navigator.pop(context);

    if (index == 1) {
      Navigator.pushNamed(context, '/suppliers');
    } else if (index == 2) {
      // Navigate to Products
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ProductScreen()),
      );
    } else if (index == 3) {
      // Navigate to Warehouses
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const WarehouseScreen()),
      );
    } else if (index == 4) {
      // Navigate to Locations
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const LocationScreen()),
      );
    }else if (index == 5) {
    // Navigate to Purchase Orders
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PurchaseOrderScreen()),
    );
  }
  }

  Widget _buildDrawer(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // User Info Header
          Container(
            height: 180,
            decoration: BoxDecoration(color: AppColors.primaryGreen),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      size: 36,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    authService.username ?? 'User',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Administrator',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Menu Items
          ListTile(
            leading: Icon(
              Icons.dashboard,
              color: _selectedDrawerIndex == 0
                  ? AppColors.primaryGreen
                  : AppColors.darkGrey,
            ),
            title: Text(
              'Dashboard',
              style: TextStyle(
                color: _selectedDrawerIndex == 0
                    ? AppColors.primaryGreen
                    : AppColors.darkGrey,
                fontWeight: _selectedDrawerIndex == 0
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
            selected: _selectedDrawerIndex == 0,
            onTap: () => _onDrawerItemSelected(0),
          ),

          ListTile(
            leading: Icon(
              Icons.business,
              color: _selectedDrawerIndex == 1
                  ? AppColors.primaryGreen
                  : AppColors.darkGrey,
            ),
            title: Text(
              'Suppliers',
              style: TextStyle(
                color: _selectedDrawerIndex == 1
                    ? AppColors.primaryGreen
                    : AppColors.darkGrey,
                fontWeight: _selectedDrawerIndex == 1
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
            selected: _selectedDrawerIndex == 1,
            onTap: () => _onDrawerItemSelected(1),
          ),

          // Add more dummy menu items as requested
          ListTile(
            leading: Icon(
              Icons.inventory,
              color: _selectedDrawerIndex == 2
                  ? AppColors.primaryGreen
                  : AppColors.darkGrey,
            ),
            title: Text(
              'Products',
              style: TextStyle(
                color: _selectedDrawerIndex == 2
                    ? AppColors.primaryGreen
                    : AppColors.darkGrey,
                fontWeight: _selectedDrawerIndex == 2
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
            selected: _selectedDrawerIndex == 2,
            onTap: () => _onDrawerItemSelected(2),
          ),

          ListTile(
            leading: Icon(
              Icons.warehouse,
              color: _selectedDrawerIndex == 3
                  ? AppColors.primaryGreen
                  : AppColors.darkGrey,
            ),
            title: Text(
              'Warehouses',
              style: TextStyle(
                color: _selectedDrawerIndex == 3
                    ? AppColors.primaryGreen
                    : AppColors.darkGrey,
                fontWeight: _selectedDrawerIndex == 3
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
            selected: _selectedDrawerIndex == 3,
            onTap: () => _onDrawerItemSelected(3),
          ),
          ListTile(
            leading: Icon(
              Icons.location_on,
              color: _selectedDrawerIndex == 4
                  ? AppColors.primaryGreen
                  : AppColors.darkGrey,
            ),
            title: Text(
              'Locations',
              style: TextStyle(
                color: _selectedDrawerIndex == 4
                    ? AppColors.primaryGreen
                    : AppColors.darkGrey,
                fontWeight: _selectedDrawerIndex == 4
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
            selected: _selectedDrawerIndex == 4,
            onTap: () => _onDrawerItemSelected(4),
          ),

          ListTile(
            leading: Icon(
              Icons.shopping_cart,
              color: _selectedDrawerIndex == 3
                  ? AppColors.primaryGreen
                  : AppColors.darkGrey,
            ),
            title: Text(
              'Purchase Orders',
              style: TextStyle(
                color: _selectedDrawerIndex == 5
                    ? AppColors.primaryGreen
                    : AppColors.darkGrey,
                fontWeight: _selectedDrawerIndex == 5
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
            selected: _selectedDrawerIndex == 5,
            onTap: () => _onDrawerItemSelected(5),
          ),

          ListTile(
            leading: Icon(Icons.warehouse, color: AppColors.darkGrey),
            title: const Text('Inventory'),
            onTap: () {
              Navigator.pop(context);
              // Add your inventory navigation here
            },
          ),

          ListTile(
            leading: Icon(Icons.analytics, color: AppColors.darkGrey),
            title: const Text('Reports'),
            onTap: () {
              Navigator.pop(context);
              // Add your reports navigation here
            },
          ),

          ListTile(
            leading: Icon(Icons.settings, color: AppColors.darkGrey),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              // Add your settings navigation here
            },
          ),

          const Divider(),

          ListTile(
            leading: Icon(Icons.help_outline, color: AppColors.darkGrey),
            title: const Text('Help & Support'),
            onTap: () {
              Navigator.pop(context);
            },
          ),

          // Logout button at bottom
          Container(
            padding: const EdgeInsets.all(20),
            child: ElevatedButton.icon(
              onPressed: () async {
                await authService.logout();
                Navigator.pushReplacementNamed(context, '/login');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error.withOpacity(0.1),
                foregroundColor: AppColors.error,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.logout, size: 20),
              label: const Text('Logout'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: _buildDrawer(context), // Add this line
      appBar: AppBar(
        title: const Text('IMS Dashboard'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
            tooltip: 'Refresh Data',
          ),
          // Remove the logout button from appbar since it's in drawer now
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: AppColors.accentGreen,
        child: FutureBuilder<DashboardResponse>(
          future: _dashboardFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Failed to load dashboard',
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _refreshData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentGreen,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 12,
                        ),
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            final dashboardData = snapshot.data!;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  _buildHeader(dashboardData),
                  const SizedBox(height: 20),

                  // Key Metrics
                  _buildKeyMetrics(dashboardData.keyMetrics),
                  const SizedBox(height: 20),

                  // Main Summary Cards
                  Column(
                    children: [
                      _buildSummaryCard(
                        title: 'Sales Summary',
                        icon: Icons.trending_up,
                        summary: dashboardData.salesSummary,
                        color: AppColors.success,
                      ),
                      const SizedBox(height: 16),
                      _buildSummaryCard(
                        title: 'Inventory Summary',
                        icon: Icons.inventory_2,
                        summary: dashboardData.inventorySummary,
                        color: AppColors.info,
                      ),
                      const SizedBox(height: 16),
                      _buildSummaryCard(
                        title: 'Purchase Summary',
                        icon: Icons.shopping_cart,
                        summary: dashboardData.purchaseSummary,
                        color: AppColors.warning,
                      ),
                      const SizedBox(height: 16),
                      _buildFinancialCard(dashboardData.financialSummary),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Analytics Section
                  Text(
                    'Analytics',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Charts
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildChartCard(
                          title: 'Top Products',
                          data: dashboardData.topSellingProducts,
                          width: 300,
                        ),
                        const SizedBox(width: 16),
                        _buildChartCard(
                          title: 'Sales by Category',
                          data: dashboardData.salesByCategory,
                          width: 300,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Warehouse Distribution
                  _buildChartCard(
                    title: 'Inventory by Warehouse',
                    data: dashboardData.inventoryByWarehouse,
                    width: double.infinity,
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // Keep all your existing helper methods exactly as they are
  Widget _buildHeader(DashboardResponse data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryGreen, AppColors.lightGreen],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome, ${Provider.of<AuthService>(context).username ?? "User"}!',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'IMS Dashboard',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 12),
          Divider(color: Colors.white.withOpacity(0.3), height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.update,
                color: Colors.white.withOpacity(0.8),
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                'Last Updated: ${_dateFormat.format(DateTime.parse(data.lastUpdated))}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKeyMetrics(Map<String, String> metrics) {
    List<MapEntry<String, String>> metricsList = metrics.entries.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Key Metrics',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.darkGreen,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
          ),
          itemCount: metricsList.length,
          itemBuilder: (context, index) {
            final entry = metricsList[index];
            return _buildMetricCard(entry.key, entry.value);
          },
        ),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryGreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppColors.darkGrey),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required IconData icon,
    required dynamic summary,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (summary is SalesSummary) _buildSalesSummary(summary),
          if (summary is InventorySummary) _buildInventorySummary(summary),
          if (summary is PurchaseSummary) _buildPurchaseSummary(summary),
          if (summary is FinancialSummary) _buildFinancialSummary(summary),
        ],
      ),
    );
  }

  Widget _buildSalesSummary(SalesSummary summary) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatItem(
                label: 'Revenue',
                value: '\$${summary.totalRevenue.toStringAsFixed(2)}',
                icon: Icons.attach_money,
                color: AppColors.success,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatItem(
                label: 'Orders',
                value: summary.totalOrders.toString(),
                icon: Icons.shopping_bag,
                color: AppColors.info,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatItem(
                label: 'Avg Order',
                value: '\$${summary.averageOrderValue.toStringAsFixed(2)}',
                icon: Icons.assessment,
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatItem(
                label: 'Growth',
                value: '${summary.revenueGrowth.toStringAsFixed(1)}%',
                icon: summary.revenueGrowth >= 0
                    ? Icons.trending_up
                    : Icons.trending_down,
                color: summary.revenueGrowth >= 0
                    ? AppColors.success
                    : AppColors.error,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInventorySummary(InventorySummary summary) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatItem(
                label: 'Products',
                value: summary.totalProducts.toString(),
                icon: Icons.category,
                color: AppColors.info,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatItem(
                label: 'Low Stock',
                value: summary.lowStockItems.toString(),
                icon: Icons.warning,
                color: AppColors.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatItem(
                label: 'Out of Stock',
                value: summary.outOfStockItems.toString(),
                icon: Icons.error_outline,
                color: AppColors.error,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatItem(
                label: 'Value',
                value: '\$${summary.totalInventoryValue.toStringAsFixed(2)}',
                icon: Icons.attach_money,
                color: AppColors.success,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPurchaseSummary(PurchaseSummary summary) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatItem(
                label: 'Total',
                value: '\$${summary.totalPurchaseAmount.toStringAsFixed(2)}',
                icon: Icons.shopping_cart,
                color: AppColors.info,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatItem(
                label: 'Orders',
                value: summary.totalPurchaseOrders.toString(),
                icon: Icons.list_alt,
                color: AppColors.primaryGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatItem(
                label: 'Avg Value',
                value: '\$${summary.averagePurchaseValue.toStringAsFixed(2)}',
                icon: Icons.assessment,
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatItem(
                label: 'Pending',
                value: summary.pendingOrders.toString(),
                icon: Icons.pending_actions,
                color: Colors.orange,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFinancialSummary(FinancialSummary summary) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatItem(
                label: 'Net Profit',
                value: '\$${summary.netProfit.toStringAsFixed(2)}',
                icon: Icons.attach_money,
                color: summary.netProfit >= 0
                    ? AppColors.success
                    : AppColors.error,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatItem(
                label: 'ROI',
                value: '${summary.roi.toStringAsFixed(1)}%',
                icon: Icons.trending_up,
                color: summary.roi >= 0 ? AppColors.success : AppColors.error,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatItem(
                label: 'Expenses',
                value: '\$${summary.totalExpenses.toStringAsFixed(2)}',
                icon: Icons.money_off,
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatItem(
                label: 'Cash Flow',
                value: '\$${summary.cashFlow.toStringAsFixed(2)}',
                icon: Icons.compare_arrows,
                color: summary.cashFlow >= 0
                    ? AppColors.success
                    : AppColors.error,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.darkGrey),
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialCard(FinancialSummary summary) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Financial Summary',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 16),
          _buildFinancialSummary(summary),
        ],
      ),
    );
  }

  Widget _buildChartCard({
    required String title,
    required List<ChartData> data,
    required double width,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 16),
          ...data.take(5).map((item) {
            final percentage =
                (item.value /
                data.fold(0, (sum, item) => sum + item.value) *
                100);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          item.label,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.darkGrey,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '\$${item.value.toStringAsFixed(1)}K',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: percentage / 100,
                    backgroundColor: AppColors.lightGrey,
                    color: _parseColor(item.color),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${percentage.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.darkGrey,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Color _parseColor(String colorString) {
    try {
      return Color(int.parse(colorString.replaceAll('#', '0xFF')));
    } catch (e) {
      final colors = [
        AppColors.primaryGreen,
        AppColors.accentGreen,
        AppColors.lightGreen,
        AppColors.info,
        AppColors.warning,
        AppColors.success,
      ];
      return colors[int.parse(colorString) % colors.length];
    }
  }
}
