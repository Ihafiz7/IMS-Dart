class DashboardResponse {
  final SalesSummary salesSummary;
  final InventorySummary inventorySummary;
  final PurchaseSummary purchaseSummary;
  final FinancialSummary financialSummary;
  final List<ChartData> topSellingProducts;
  final List<ChartData> salesByCategory;
  final List<ChartData> inventoryByWarehouse;
  final Map<String, String> keyMetrics;
  final String lastUpdated;

  DashboardResponse({
    required this.salesSummary,
    required this.inventorySummary,
    required this.purchaseSummary,
    required this.financialSummary,
    required this.topSellingProducts,
    required this.salesByCategory,
    required this.inventoryByWarehouse,
    required this.keyMetrics,
    required this.lastUpdated,
  });

  factory DashboardResponse.fromJson(Map<String, dynamic> json) {
    return DashboardResponse(
      salesSummary: SalesSummary.fromJson(json['salesSummary']),
      inventorySummary: InventorySummary.fromJson(json['inventorySummary']),
      purchaseSummary: PurchaseSummary.fromJson(json['purchaseSummary']),
      financialSummary: FinancialSummary.fromJson(json['financialSummary']),
      topSellingProducts: (json['topSellingProducts'] as List)
          .map((item) => ChartData.fromJson(item))
          .toList(),
      salesByCategory: (json['salesByCategory'] as List)
          .map((item) => ChartData.fromJson(item))
          .toList(),
      inventoryByWarehouse: (json['inventoryByWarehouse'] as List)
          .map((item) => ChartData.fromJson(item))
          .toList(),
      keyMetrics: Map<String, String>.from(json['keyMetrics']),
      lastUpdated: json['lastUpdated'],
    );
  }
}

class SalesSummary {
  final double totalRevenue;
  final int totalOrders;
  final double averageOrderValue;
  final double revenueGrowth;
  final int newCustomers;
  final double dailyAverageSales;

  SalesSummary({
    required this.totalRevenue,
    required this.totalOrders,
    required this.averageOrderValue,
    required this.revenueGrowth,
    required this.newCustomers,
    required this.dailyAverageSales,
  });

  factory SalesSummary.fromJson(Map<String, dynamic> json) {
    return SalesSummary(
      totalRevenue: (json['totalRevenue'] as num).toDouble(),
      totalOrders: json['totalOrders'] as int,
      averageOrderValue: (json['averageOrderValue'] as num).toDouble(),
      revenueGrowth: (json['revenueGrowth'] as num).toDouble(),
      newCustomers: json['newCustomers'] as int,
      dailyAverageSales: (json['dailyAverageSales'] as num).toDouble(),
    );
  }
}

class InventorySummary {
  final int totalProducts;
  final int lowStockItems;
  final int outOfStockItems;
  final double totalInventoryValue;
  final int expiringSoon;
  final double inventoryTurnover;

  InventorySummary({
    required this.totalProducts,
    required this.lowStockItems,
    required this.outOfStockItems,
    required this.totalInventoryValue,
    required this.expiringSoon,
    required this.inventoryTurnover,
  });

  factory InventorySummary.fromJson(Map<String, dynamic> json) {
    return InventorySummary(
      totalProducts: json['totalProducts'] as int,
      lowStockItems: json['lowStockItems'] as int,
      outOfStockItems: json['outOfStockItems'] as int,
      totalInventoryValue: (json['totalInventoryValue'] as num).toDouble(),
      expiringSoon: json['expiringSoon'] as int,
      inventoryTurnover: (json['inventoryTurnover'] as num).toDouble(),
    );
  }
}

class PurchaseSummary {
  final double totalPurchaseAmount;
  final int totalPurchaseOrders;
  final double averagePurchaseValue;
  final int pendingOrders;
  final double monthlyPurchaseCost;

  PurchaseSummary({
    required this.totalPurchaseAmount,
    required this.totalPurchaseOrders,
    required this.averagePurchaseValue,
    required this.pendingOrders,
    required this.monthlyPurchaseCost,
  });

  factory PurchaseSummary.fromJson(Map<String, dynamic> json) {
    return PurchaseSummary(
      totalPurchaseAmount: (json['totalPurchaseAmount'] as num).toDouble(),
      totalPurchaseOrders: json['totalPurchaseOrders'] as int,
      averagePurchaseValue: (json['averagePurchaseValue'] as num).toDouble(),
      pendingOrders: json['pendingOrders'] as int,
      monthlyPurchaseCost: (json['monthlyPurchaseCost'] as num).toDouble(),
    );
  }
}

class FinancialSummary {
  final double grossProfit;
  final double netProfit;
  final double totalExpenses;
  final double cashFlow;
  final Map<String, double> expensesByCategory;
  final double roi;

  FinancialSummary({
    required this.grossProfit,
    required this.netProfit,
    required this.totalExpenses,
    required this.cashFlow,
    required this.expensesByCategory,
    required this.roi,
  });

  factory FinancialSummary.fromJson(Map<String, dynamic> json) {
    return FinancialSummary(
      grossProfit: (json['grossProfit'] as num).toDouble(),
      netProfit: (json['netProfit'] as num).toDouble(),
      totalExpenses: (json['totalExpenses'] as num).toDouble(),
      cashFlow: (json['cashFlow'] as num).toDouble(),
      expensesByCategory: Map<String, double>.from(json['expensesByCategory']),
      roi: (json['roi'] as num).toDouble(),
    );
  }
}

class ChartData {
  final String label;
  final double value;
  final String category;
  final String color;

  ChartData({
    required this.label,
    required this.value,
    required this.category,
    required this.color,
  });

  factory ChartData.fromJson(Map<String, dynamic> json) {
    return ChartData(
      label: json['label'] as String,
      value: (json['value'] as num).toDouble(),
      category: json['category'] as String,
      color: json['color'] as String,
    );
  }
}