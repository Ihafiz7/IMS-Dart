import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:ims/models/product_model.dart';
import 'package:ims/screens/barcode_search_result_screen.dart';
import 'package:ims/services/product_service.dart';
import 'package:ims/utils/colors.dart';
import 'package:ims/screens/add_product_screen.dart';
import 'package:ims/screens/barcode_scanner_screen.dart';
import 'package:ims/widgets/qr_barcode_display.dart';
import 'package:provider/provider.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  List<Product> _products = [];
  String? _errorMessage;
  int _currentPage = 0;
  final int _pageSize = 10;
  int? _selectedSupplierId;
  bool _isBarcodeViewVisible = false;
  Product? _selectedProduct;

  // Separate loading state from service
  bool _isLoading = true;
  Timer? _refreshTimer;
  final ScrollController _scrollController = ScrollController();
  bool _hasMoreData = true;

  @override
  void initState() {
    super.initState();
    _setupScrollListener();
    // Load initial data after a short delay
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        _loadProducts(forceRefresh: true);
      }
    });

    // Setup periodic refresh (every 30 seconds)
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted && !_isLoading) {
        _loadProducts(forceRefresh: true);
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _loadMoreProducts();
      }
    });
  }

  Future<void> _loadProducts({bool forceRefresh = false}) async {
    if (!mounted) return;

    final productService = Provider.of<ProductService>(context, listen: false);

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _currentPage = 0;
      _hasMoreData = true;
    });

    try {
      // Show loading state in service
      productService.setLoading(true);

      final response = await productService.getProducts(
        supplierId: _selectedSupplierId,
        page: 0,
        size: _pageSize,
        forceRefresh: forceRefresh,
      );

      if (mounted) {
        setState(() {
          _products = response.products;
          _hasMoreData = response.products.length >= _pageSize;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      productService.setLoading(false);
    }
  }

  Future<void> _loadMoreProducts() async {
    if (_isLoading || !_hasMoreData) return;

    final productService = Provider.of<ProductService>(context, listen: false);
    final nextPage = _currentPage + 1;

    try {
      final response = await productService.getProducts(
        supplierId: _selectedSupplierId,
        page: nextPage,
        size: _pageSize,
      );

      if (mounted) {
        setState(() {
          _products.addAll(response.products);
          _currentPage = nextPage;
          _hasMoreData = response.products.length >= _pageSize;
        });
      }
    } catch (e) {
      print('Error loading more products: $e');
    }
  }

  Future<void> _scanBarcode() async {
    try {
      // Show scanning screen
      final barcode = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const BarcodeScannerScreen()),
      );

      if (barcode != null && barcode is String && barcode.isNotEmpty) {
        await _searchProductByBarcode(barcode);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Scanning error: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _searchProductByBarcode(String barcode) async {
    final productService = Provider.of<ProductService>(context, listen: false);

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(color: AppColors.primaryGreen),
            SizedBox(width: 20),
            Text('Searching for product...'),
          ],
        ),
      ),
    );

    try {
      final product = await productService.getProductByBarcode(barcode);

      // Close loading dialog
      if (mounted) Navigator.pop(context);

      if (product != null && mounted) {
        // Show product details in a dedicated screen
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                BarcodeSearchResultScreen(product: product, barcode: barcode),
          ),
        );
      } else if (mounted) {
        // Product not found
        _showProductNotFoundDialog(barcode);
      }
    } catch (e) {
      // Close loading dialog
      if (mounted) Navigator.pop(context);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error searching product: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showProductNotFoundDialog(String barcode) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Product Not Found'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.orange, size: 48),
            const SizedBox(height: 16),
            Text(
              'No product found with barcode:',
              style: TextStyle(color: AppColors.darkGrey),
            ),
            const SizedBox(height: 8),
            Text(
              barcode,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Would you like to create a new product?',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddProductScreen(),
                ),
              ).then((_) {
                // Refresh products after creating new one
                _loadProducts(forceRefresh: true);
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
            ),
            child: const Text('Create Product'),
          ),
        ],
      ),
    );
  }

  void _showProductDetails(Product product) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.9,
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            product.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkGrey,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                          color: AppColors.grey,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'SKU: ${product.sku}',
                      style: const TextStyle(color: AppColors.darkGrey),
                    ),
                    Text(
                      'Barcode: ${product.barcode}',
                      style: const TextStyle(color: AppColors.darkGrey),
                    ),
                    Text(
                      'Stock: ${product.currentStock}',
                      style: const TextStyle(color: AppColors.darkGrey),
                    ),
                    const SizedBox(height: 16),

                    if (product.qrCodeBase64 != null ||
                        product.barcodeBase64 != null)
                      Column(
                        children: [
                          const Text(
                            'Codes:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.darkGrey,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 16,
                            runSpacing: 16,
                            children: [
                              if (product.qrCodeBase64 != null)
                                _buildCodeWidget(
                                  title: 'QR Code',
                                  image: product.qrCodeBase64!,
                                  isQR: true,
                                ),
                              if (product.barcodeBase64 != null)
                                _buildCodeWidget(
                                  title: 'Barcode',
                                  image: product.barcodeBase64!,
                                  isQR: false,
                                ),
                            ],
                          ),
                        ],
                      ),

                    const SizedBox(height: 16),
                    if (product.description.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Description:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkGrey,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            product.description,
                            style: const TextStyle(color: AppColors.grey),
                          ),
                        ],
                      ),

                    const SizedBox(height: 16),
                    // Pricing info
                    const Text(
                      'Pricing:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGrey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        _buildDetailChip(
                          label: 'Cost',
                          value: '৳${product.costPrice.toStringAsFixed(2)}',
                          color: AppColors.primaryGreen,
                        ),
                        _buildDetailChip(
                          label: 'Sell',
                          value: '৳${product.sellingPrice.toStringAsFixed(2)}',
                          color: AppColors.lightGreen,
                        ),
                        _buildDetailChip(
                          label: 'Wholesale',
                          value:
                              '৳${product.wholesalePrice.toStringAsFixed(2)}',
                          color: AppColors.accentGreen,
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    // Stock info
                    const Text(
                      'Stock Levels:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGrey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStockInfo('Min', '${product.minStockLevel}'),
                        _buildStockInfo('Current', '${product.currentStock}'),
                        _buildStockInfo('Max', '${product.maxStockLevel}'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: product.maxStockLevel > 0
                          ? product.currentStock / product.maxStockLevel
                          : 0,
                      backgroundColor: AppColors.lightGrey,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        product.currentStock <= product.reorderPoint
                            ? AppColors.error
                            : AppColors.primaryGreen,
                      ),
                      minHeight: 8,
                    ),

                    const SizedBox(height: 16),
                    // Status and flags
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: product.status == 'ACTIVE'
                                ? AppColors.lightGreen.withOpacity(0.2)
                                : AppColors.grey.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            product.status,
                            style: TextStyle(
                              color: product.status == 'ACTIVE'
                                  ? AppColors.darkGreen
                                  : AppColors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (product.trackInventory)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.info.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.info,
                                width: 0.5,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.track_changes,
                                  size: 14,
                                  color: AppColors.info,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Tracked',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.info,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (product.allowBackorders)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.warning,
                                width: 0.5,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.shopping_cart,
                                  size: 14,
                                  color: AppColors.warning,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Backorders',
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
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCodeWidget({
    required String title,
    required String image,
    required bool isQR,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.darkGrey,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: isQR ? 120 : 180,
          height: isQR ? 120 : 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.lightGrey),
            color: Colors.white,
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Image.memory(base64Decode(image), fit: BoxFit.contain),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailChip({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Column(
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: color)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockInfo(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.darkGrey,
          ),
        ),
      ],
    );
  }

  void _showBarcodeView(Product product) {
    setState(() {
      _isBarcodeViewVisible = true;
      _selectedProduct = product;
    });
  }

  Widget _buildProductCard(Product product) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 2,
      child: InkWell(
        onTap: () => _showProductDetails(product),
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
                              Icons.inventory,
                              color: AppColors.primaryGreen,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              product.name,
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
                          'SKU: ${product.sku}',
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
                      color: product.status == 'ACTIVE'
                          ? AppColors.lightGreen.withOpacity(0.2)
                          : AppColors.grey.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      product.status,
                      style: TextStyle(
                        color: product.status == 'ACTIVE'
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
                product.description,
                style: const TextStyle(color: AppColors.darkGrey, fontSize: 14),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildPriceIndicator(
                    'Cost',
                    '৳${product.costPrice}',
                    AppColors.primaryGreen,
                  ),
                  _buildPriceIndicator(
                    'Sell',
                    '৳${product.sellingPrice}',
                    AppColors.lightGreen,
                  ),
                  _buildPriceIndicator(
                    'Wholesale',
                    '৳${product.wholesalePrice}',
                    AppColors.accentGreen,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Stock Levels',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGrey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Min: ${product.minStockLevel}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.grey,
                              ),
                            ),
                            Text(
                              'Current: ${product.currentStock}',
                              style: TextStyle(
                                fontSize: 12,
                                color:
                                    product.currentStock <=
                                        product.minStockLevel
                                    ? AppColors.error
                                    : AppColors.success,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Max: ${product.maxStockLevel}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.grey,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: product.maxStockLevel > 0
                              ? product.currentStock / product.maxStockLevel
                              : 0,
                          backgroundColor: AppColors.lightGrey,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            product.currentStock <= product.reorderPoint
                                ? AppColors.error
                                : AppColors.primaryGreen,
                          ),
                          minHeight: 6,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.qr_code_scanner),
                    onPressed: () => _showBarcodeView(product),
                    tooltip: 'View Barcode/QR Code',
                    color: AppColors.primaryGreen,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (product.preferredSupplier != null)
                Text(
                  'Supplier: ${product.preferredSupplier!.name}',
                  style: const TextStyle(fontSize: 12, color: AppColors.grey),
                ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (product.trackInventory)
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
                            Icons.track_changes,
                            size: 14,
                            color: AppColors.info,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Tracked',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.info,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (product.allowBackorders)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.warning,
                          width: 0.5,
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.shopping_cart,
                            size: 14,
                            color: AppColors.warning,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Backorders',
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
                'Updated: ${product.updatedAt.day}/${product.updatedAt.month}/${product.updatedAt.year}',
                style: const TextStyle(fontSize: 12, color: AppColors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriceIndicator(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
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
        title: const Text('Products'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: _scanBarcode,
            tooltip: 'Scan Barcode',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _loadProducts(forceRefresh: true),
            tooltip: 'Refresh',
          ),
        ],
      ),
      backgroundColor: AppColors.background,
      body: _isBarcodeViewVisible && _selectedProduct != null
          ? QRBarCodeDisplay(
              product: _selectedProduct!,
              onClose: () {
                setState(() {
                  _isBarcodeViewVisible = false;
                  _selectedProduct = null;
                });
              },
            )
          : Column(
              children: [
                // Filter section
                Container(
                  padding: const EdgeInsets.all(16),
                  color: AppColors.white,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.filter_list,
                        color: AppColors.primaryGreen,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<int?>(
                          value: _selectedSupplierId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            hintText: 'All Suppliers',
                            border: InputBorder.none,
                          ),
                          items: [
                            const DropdownMenuItem<int?>(
                              value: null,
                              child: Text('All Suppliers'),
                            ),
                            // Add supplier list here
                            // Example:
                            // DropdownMenuItem<int?>(
                            //   value: 1,
                            //   child: Text('Supplier 1'),
                            // ),
                            // DropdownMenuItem<int?>(
                            //   value: 2,
                            //   child: Text('Supplier 2'),
                            // ),
                          ],
                          onChanged: (int? newValue) {
                            setState(() {
                              _selectedSupplierId = newValue;
                            });
                            _loadProducts(forceRefresh: true);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _isLoading && _products.isEmpty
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
                                'Failed to load products',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: AppColors.darkGrey,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                ),
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(color: AppColors.grey),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () =>
                                    _loadProducts(forceRefresh: true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryGreen,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        )
                      : _products.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.inventory_outlined,
                                color: AppColors.grey,
                                size: 80,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'No Products Found',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: AppColors.darkGrey,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Add your first product to get started',
                                style: TextStyle(color: AppColors.grey),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const AddProductScreen(),
                                    ),
                                  );
                                  _loadProducts(forceRefresh: true);
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Add Product'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryGreen,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: () async {
                            await _loadProducts(forceRefresh: true);
                          },
                          color: AppColors.primaryGreen,
                          child: ListView.builder(
                            controller: _scrollController,
                            itemCount:
                                _products.length + (_hasMoreData ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index < _products.length) {
                                return _buildProductCard(_products[index]);
                              } else {
                                return const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.primaryGreen,
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddProductScreen()),
          );
          _loadProducts(forceRefresh: true);
        },
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
