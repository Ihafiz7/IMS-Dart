import 'package:flutter/material.dart';
import 'package:ims/models/product_model.dart';
import 'package:ims/services/product_service.dart';
import 'package:ims/services/supplier_service.dart';
import 'package:ims/utils/colors.dart';
import 'package:ims/widgets/form_field.dart';
import 'package:provider/provider.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Form controllers
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _costPriceController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _wholesalePriceController = TextEditingController();
  final _weightController = TextEditingController();
  final _dimensionsController = TextEditingController();
  final _colorController = TextEditingController();
  final _materialController = TextEditingController();
  final _minStockController = TextEditingController(text: '10');
  final _maxStockController = TextEditingController(text: '100');
  final _reorderPointController = TextEditingController(text: '20');
  final _categoryController = TextEditingController();

  bool _trackInventory = true;
  bool _allowBackorders = true;
  bool _isSubmitting = false;
  int? _selectedSupplierId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSuppliers();
    });
  }

  Future<void> _loadSuppliers() async {
    // Load suppliers for dropdown
    // This assumes you have a method to get suppliers in SupplierService
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final productService = context.read<ProductService>();
      
      final request = ProductCreateRequest(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        costPrice: double.parse(_costPriceController.text.trim()),
        sellingPrice: double.parse(_sellingPriceController.text.trim()),
        wholesalePrice: double.parse(_wholesalePriceController.text.trim()),
        weight: _weightController.text.trim(),
        dimensions: _dimensionsController.text.trim(),
        color: _colorController.text.trim(),
        material: _materialController.text.trim(),
        minStockLevel: int.parse(_minStockController.text.trim()),
        maxStockLevel: int.parse(_maxStockController.text.trim()),
        reorderPoint: int.parse(_reorderPointController.text.trim()),
        supplierId: _selectedSupplierId,
        trackInventory: _trackInventory,
        allowBackorders: _allowBackorders,
        category: _categoryController.text.trim().isEmpty ? null : _categoryController.text.trim(),
      );

      final product = await productService.createProduct(request);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Product created successfully!'),
          backgroundColor: AppColors.success,
        ),
      );

      // Navigate back
      Navigator.pop(context);
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  void dispose() {
    // Dispose all controllers
    _nameController.dispose();
    _descriptionController.dispose();
    _costPriceController.dispose();
    _sellingPriceController.dispose();
    _wholesalePriceController.dispose();
    _weightController.dispose();
    _dimensionsController.dispose();
    _colorController.dispose();
    _materialController.dispose();
    _minStockController.dispose();
    _maxStockController.dispose();
    _reorderPointController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Product'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: AppColors.background,
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Information Section
              _buildSectionHeader('Basic Information'),
              CustomFormField(
                controller: _nameController,
                label: 'Product Name *',
                hintText: 'TV',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter product name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              CustomFormField(
                controller: _descriptionController,
                label: 'Description *',
                hintText: 'Red Valvate Cream TV',
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              CustomFormField(
                controller: _categoryController,
                label: 'Category',
                hintText: 'Electronics',
              ),

              // Pricing Information Section
              _buildSectionHeader('Pricing Information'),
              Row(
                children: [
                  Expanded(
                    child: CustomFormField(
                      controller: _costPriceController,
                      label: 'Cost Price *',
                      hintText: '12900',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter cost price';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomFormField(
                      controller: _sellingPriceController,
                      label: 'Selling Price *',
                      hintText: '27500',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter selling price';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomFormField(
                      controller: _wholesalePriceController,
                      label: 'Wholesale Price *',
                      hintText: '21000',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter wholesale price';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              // Product Details Section
              _buildSectionHeader('Product Details'),
              Row(
                children: [
                  Expanded(
                    child: CustomFormField(
                      controller: _weightController,
                      label: 'Weight *',
                      hintText: '7 kg',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter weight';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomFormField(
                      controller: _dimensionsController,
                      label: 'Dimensions *',
                      hintText: '106 cm',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter dimensions';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: CustomFormField(
                      controller: _colorController,
                      label: 'Color *',
                      hintText: 'White',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter color';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomFormField(
                      controller: _materialController,
                      label: 'Material *',
                      hintText: 'Plastic',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter material';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              // Supplier Information Section
              _buildSectionHeader('Supplier Information'),
              // In a real app, you would have a dropdown of suppliers
              CustomFormField(
                controller: TextEditingController(text: _selectedSupplierId?.toString() ?? ''),
                label: 'Supplier ID',
                hintText: '1',
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  if (value.isNotEmpty) {
                    _selectedSupplierId = int.tryParse(value);
                  } else {
                    _selectedSupplierId = null;
                  }
                },
              ),

              // Stock Information Section
              _buildSectionHeader('Stock Information'),
              Row(
                children: [
                  Expanded(
                    child: CustomFormField(
                      controller: _minStockController,
                      label: 'Min Stock Level *',
                      hintText: '7',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter min stock level';
                        }
                        if (int.tryParse(value) == null || int.parse(value) <= 0) {
                          return 'Please enter a valid positive number';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomFormField(
                      controller: _maxStockController,
                      label: 'Max Stock Level *',
                      hintText: '170',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter max stock level';
                        }
                        if (int.tryParse(value) == null || int.parse(value) <= 0) {
                          return 'Please enter a valid positive number';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              CustomFormField(
                controller: _reorderPointController,
                label: 'Reorder Point *',
                hintText: '12',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter reorder point';
                  }
                  if (int.tryParse(value) == null || int.parse(value) <= 0) {
                    return 'Please enter a valid positive number';
                  }
                  return null;
                },
              ),

              // Features Section
              _buildSectionHeader('Features'),
              _buildSwitchTile(
                title: 'Track Inventory',
                subtitle: 'Track stock levels for this product',
                value: _trackInventory,
                onChanged: (value) {
                  setState(() {
                    _trackInventory = value;
                  });
                },
              ),
              _buildSwitchTile(
                title: 'Allow Backorders',
                subtitle: 'Allow orders when out of stock',
                value: _allowBackorders,
                onChanged: (value) {
                  setState(() {
                    _allowBackorders = value;
                  });
                },
              ),

              // Submit Button
              const SizedBox(height: 32),
              _isSubmitting
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryGreen,
                      ),
                    )
                  : ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Create Product',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.darkGrey,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: SwitchListTile(
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            color: AppColors.darkGrey,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.grey,
            fontSize: 12,
          ),
        ),
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primaryGreen,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }
}