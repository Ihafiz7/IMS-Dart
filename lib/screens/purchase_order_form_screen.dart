import 'package:flutter/material.dart';
import 'package:ims/models/purchase_order.dart';
import 'package:ims/services/purchase_order_service.dart';
import 'package:ims/utils/colors.dart';
import 'package:ims/widgets/form_field.dart';
import 'package:provider/provider.dart';

class PurchaseOrderFormScreen extends StatefulWidget {
  const PurchaseOrderFormScreen({super.key});

  @override
  State<PurchaseOrderFormScreen> createState() =>
      _PurchaseOrderFormScreenState();
}

class _PurchaseOrderFormScreenState extends State<PurchaseOrderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _supplierIdController = TextEditingController();
  final TextEditingController _warehouseIdController = TextEditingController();
  final TextEditingController _orderDateController = TextEditingController();
  final TextEditingController _expectedDeliveryDateController =
      TextEditingController();
  final TextEditingController _taxRateController = TextEditingController();
  final TextEditingController _shippingCostController = TextEditingController();
  final TextEditingController _discountAmountController =
      TextEditingController();
  bool _urgent = false;
  bool _recurring = false;
  final TextEditingController _recurringPeriodController =
      TextEditingController();

  // Item fields
  final TextEditingController _productIdController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _unitPriceController = TextEditingController();
  final TextEditingController _itemTaxRateController = TextEditingController();
  final TextEditingController _itemDiscountRateController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    // Set default values
    _orderDateController.text =
        DateTime.now().toIso8601String().split('T')[0];
    _expectedDeliveryDateController.text =
        DateTime.now().add(const Duration(days: 7)).toIso8601String().split('T')[0];
    _taxRateController.text = '7.8';
    _shippingCostController.text = '0.0';
    _discountAmountController.text = '0.0';
    _recurringPeriodController.text = '7';
    _itemTaxRateController.text = '7.3';
    _itemDiscountRateController.text = '3.5';
  }

  @override
  Widget build(BuildContext context) {
    final purchaseOrderService = context.watch<PurchaseOrderService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Purchase Order'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          if (purchaseOrderService.isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _submitForm,
            ),
        ],
      ),
      body: purchaseOrderService.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Order Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: CustomFormField(
                            controller: _supplierIdController,
                            label: 'Supplier ID',
                            hintText: 'Enter supplier ID',
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter supplier ID';
                              }
                              if (int.tryParse(value) == null) {
                                return 'Please enter a valid number';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: CustomFormField(
                            controller: _warehouseIdController,
                            label: 'Warehouse ID',
                            hintText: 'Enter warehouse ID',
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter warehouse ID';
                              }
                              if (int.tryParse(value) == null) {
                                return 'Please enter a valid number';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: CustomFormField(
                            controller: _orderDateController,
                            label: 'Order Date',
                            hintText: 'YYYY-MM-DD',
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter order date';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: CustomFormField(
                            controller: _expectedDeliveryDateController,
                            label: 'Expected Delivery Date',
                            hintText: 'YYYY-MM-DD',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: CustomFormField(
                            controller: _taxRateController,
                            label: 'Tax Rate (%)',
                            hintText: '7.8',
                            keyboardType: TextInputType.numberWithOptions(decimal: true),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: CustomFormField(
                            controller: _shippingCostController,
                            label: 'Shipping Cost',
                            hintText: '0.0',
                            keyboardType: TextInputType.numberWithOptions(decimal: true),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: CustomFormField(
                            controller: _discountAmountController,
                            label: 'Discount Amount',
                            hintText: '0.0',
                            keyboardType: TextInputType.numberWithOptions(decimal: true),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 16),

                    const Text(
                      'Order Options',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Switch(
                          value: _urgent,
                          onChanged: (value) {
                            setState(() {
                              _urgent = value;
                            });
                          },
                          activeColor: AppColors.primaryGreen,
                        ),
                        const Text('Urgent Order'),
                        const Spacer(),
                        Switch(
                          value: _recurring,
                          onChanged: (value) {
                            setState(() {
                              _recurring = value;
                            });
                          },
                          activeColor: AppColors.primaryGreen,
                        ),
                        const Text('Recurring Order'),
                      ],
                    ),

                    if (_recurring)
                      CustomFormField(
                        controller: _recurringPeriodController,
                        label: 'Recurring Period (days)',
                        hintText: '7',
                        keyboardType: TextInputType.number,
                      ),

                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 16),

                    const Text(
                      'Order Items',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: CustomFormField(
                                  controller: _productIdController,
                                  label: 'Product ID',
                                  hintText: 'Enter product ID',
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter product ID';
                                    }
                                    if (int.tryParse(value) == null) {
                                      return 'Please enter a valid number';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: CustomFormField(
                                  controller: _quantityController,
                                  label: 'Quantity',
                                  hintText: '190',
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter quantity';
                                    }
                                    if (int.tryParse(value) == null) {
                                      return 'Please enter a valid number';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: CustomFormField(
                                  controller: _unitPriceController,
                                  label: 'Unit Price',
                                  hintText: '12000',
                                  keyboardType:
                                      TextInputType.numberWithOptions(decimal: true),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter unit price';
                                    }
                                    if (double.tryParse(value) == null) {
                                      return 'Please enter a valid number';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: CustomFormField(
                                  controller: _itemTaxRateController,
                                  label: 'Item Tax Rate (%)',
                                  hintText: '7.3',
                                  keyboardType:
                                      TextInputType.numberWithOptions(decimal: true),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: CustomFormField(
                                  controller: _itemDiscountRateController,
                                  label: 'Item Discount Rate (%)',
                                  hintText: '3.5',
                                  keyboardType:
                                      TextInputType.numberWithOptions(decimal: true),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: purchaseOrderService.isLoading ? null : _submitForm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: purchaseOrderService.isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              )
                            : const Text(
                                'Create Purchase Order',
                                style: TextStyle(fontSize: 16),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      try {
        final purchaseOrderService = context.read<PurchaseOrderService>();

        final purchaseOrder = PurchaseOrder(
          orderNumber: 'PO-${DateTime.now().millisecondsSinceEpoch}',
          orderDate: _orderDateController.text,
          expectedDeliveryDate: _expectedDeliveryDateController.text,
          status: 'DRAFT',
          orderType: 'STANDARD',
          subTotal: 0.0, // Calculate based on items
          taxRate: double.tryParse(_taxRateController.text) ?? 0.0,
          taxAmount: 0.0, // Calculate based on items
          shippingCost: double.tryParse(_shippingCostController.text) ?? 0.0,
          discountAmount:
              double.tryParse(_discountAmountController.text) ?? 0.0,
          totalAmount: 0.0, // Calculate based on items
          paidAmount: 0.0,
          dueAmount: 0.0, // Calculate based on items
          urgent: _urgent,
          recurring: _recurring,
          recurringPeriod: _recurring
              ? int.tryParse(_recurringPeriodController.text)
              : null,
          deleted: false,
          supplierId: int.parse(_supplierIdController.text),
          warehouseId: int.parse(_warehouseIdController.text),
          items: [
            PurchaseOrderItem(
              productId: int.tryParse(_productIdController.text) ?? 0,
              quantity: int.tryParse(_quantityController.text) ?? 0,
              unitPrice: double.tryParse(_unitPriceController.text) ?? 0.0,
              taxRate: double.tryParse(_itemTaxRateController.text) ?? 0.0,
              discountRate:
                  double.tryParse(_itemDiscountRateController.text) ?? 0.0,
            ),
          ],
        );

        await purchaseOrderService.createPurchaseOrder(purchaseOrder);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Purchase order created successfully!'),
              backgroundColor: Colors.green,
            ),
          );

          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to create purchase order: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}