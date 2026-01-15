import 'package:flutter/material.dart';
import 'package:ims/models/supplier_response.dart';
import 'package:ims/services/supplier_service.dart';
import 'package:ims/utils/colors.dart';
import 'package:provider/provider.dart';

class SupplierFormScreen extends StatefulWidget {
  final Supplier? supplier;

  const SupplierFormScreen({this.supplier, super.key});

  @override
  State<SupplierFormScreen> createState() => _SupplierFormScreenState();
}

class _SupplierFormScreenState extends State<SupplierFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final List<String> _paymentTerms = ['NET 15', 'NET 30', 'NET 45', 'NET 60'];
  
  String _code = '';
  String _name = '';
  String _companyName = '';
  String _address = '';
  String _contactPerson = '';
  String _email = '';
  String _phone = '';
  String _mobilePhone = '';
  String _selectedPaymentTerm = 'NET 30';
  String _creditLimit = '10000';
  String _leadTimeDays = '7';
  String _notes = '';

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.supplier != null) {
      _loadSupplierData();
    }
  }

  void _loadSupplierData() {
    final supplier = widget.supplier!;
    setState(() {
      _code = supplier.code;
      _name = supplier.name;
      _companyName = supplier.companyName;
      _address = supplier.address;
      _contactPerson = supplier.contactPerson;
      _email = supplier.email;
      _phone = supplier.phone;
      _mobilePhone = supplier.mobilePhone;
      _selectedPaymentTerm = supplier.paymentTerms;
      _creditLimit = supplier.creditLimit.toString();
      _leadTimeDays = supplier.leadTimeDays.toString();
      _notes = supplier.notes ?? '';
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    _formKey.currentState!.save();
    setState(() => _isSubmitting = true);

    try {
      final supplierService = Provider.of<SupplierService>(context, listen: false);
      
      final request = SupplierCreateRequest(
        code: _code,
        name: _name,
        companyName: _companyName,
        address: _address,
        contactPerson: _contactPerson,
        email: _email,
        phone: _phone,
        mobilePhone: _mobilePhone,
        paymentTerms: _selectedPaymentTerm,
        creditLimit: double.parse(_creditLimit),
        leadTimeDays: int.parse(_leadTimeDays),
        notes: _notes.isNotEmpty ? _notes : null,
      );

      if (widget.supplier != null) {
        await supplierService.updateSupplier(widget.supplier!.id, request);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Supplier updated successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        await supplierService.createSupplier(request);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Supplier created successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
      
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.supplier != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Supplier' : 'Add Supplier'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Information
              _buildSectionHeader('Basic Information'),
              _buildTextField(
                label: 'Supplier Code*',
                initialValue: _code,
                prefixIcon: Icons.code,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Required';
                  if (value.length < 3 || value.length > 20) {
                    return '3-20 characters';
                  }
                  return null;
                },
                onSaved: (value) => _code = value!,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                label: 'Supplier Name*',
                initialValue: _name,
                prefixIcon: Icons.business,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Required';
                  if (value.length < 2 || value.length > 200) {
                    return '2-200 characters';
                  }
                  return null;
                },
                onSaved: (value) => _name = value!,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                label: 'Company Name',
                initialValue: _companyName,
                prefixIcon: Icons.corporate_fare,
                onSaved: (value) => _companyName = value ?? '',
              ),

              const SizedBox(height: 24),
              
              // Contact Information
              _buildSectionHeader('Contact Information'),
              _buildTextField(
                label: 'Contact Person',
                initialValue: _contactPerson,
                prefixIcon: Icons.person,
                onSaved: (value) => _contactPerson = value ?? '',
              ),
              const SizedBox(height: 16),
              _buildTextField(
                label: 'Email',
                initialValue: _email,
                prefixIcon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                    if (!emailRegex.hasMatch(value)) return 'Invalid email';
                  }
                  return null;
                },
                onSaved: (value) => _email = value ?? '',
              ),
              const SizedBox(height: 16),
              _buildTextField(
                label: 'Phone',
                initialValue: _phone,
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
                onSaved: (value) => _phone = value ?? '',
              ),
              const SizedBox(height: 16),
              _buildTextField(
                label: 'Mobile',
                initialValue: _mobilePhone,
                prefixIcon: Icons.phone_android,
                keyboardType: TextInputType.phone,
                onSaved: (value) => _mobilePhone = value ?? '',
              ),
              const SizedBox(height: 16),
              _buildTextField(
                label: 'Address',
                initialValue: _address,
                prefixIcon: Icons.location_on,
                maxLines: 2,
                onSaved: (value) => _address = value ?? '',
              ),

              const SizedBox(height: 24),
              
              // Financial Information
              _buildSectionHeader('Financial Information'),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Payment Terms',
                  prefixIcon: const Icon(Icons.payment),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                value: _selectedPaymentTerm,
                items: _paymentTerms.map((term) => DropdownMenuItem(
                  value: term,
                  child: Text(term),
                )).toList(),
                onChanged: (value) => setState(() => _selectedPaymentTerm = value!),
              ),
              const SizedBox(height: 16),
              _buildTextField(
                label: 'Credit Limit',
                initialValue: _creditLimit,
                prefixIcon: Icons.attach_money,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final amount = double.tryParse(value);
                    if (amount == null || amount < 0) return 'Invalid amount';
                  }
                  return null;
                },
                onSaved: (value) => _creditLimit = value ?? '0',
              ),
              const SizedBox(height: 16),
              _buildTextField(
                label: 'Lead Time (Days)',
                initialValue: _leadTimeDays,
                prefixIcon: Icons.timer,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final days = int.tryParse(value);
                    if (days == null || days < 0) return 'Invalid days';
                  }
                  return null;
                },
                onSaved: (value) => _leadTimeDays = value ?? '0',
              ),

              const SizedBox(height: 24),
              
              // Notes
              _buildSectionHeader('Additional Information'),
              _buildTextField(
                label: 'Notes',
                initialValue: _notes,
                prefixIcon: Icons.note,
                maxLines: 3,
                onSaved: (value) => _notes = value ?? '',
              ),

              const SizedBox(height: 32),
              
              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          isEditing ? 'Update Supplier' : 'Create Supplier',
                          style: const TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.darkGreen,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String initialValue,
    required IconData prefixIcon,
    TextInputType? keyboardType,
    int? maxLines,
    String? Function(String?)? validator,
    required void Function(String?) onSaved,
  }) {
    return TextFormField(
      initialValue: initialValue,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(prefixIcon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      onSaved: onSaved,
    );
  }
}