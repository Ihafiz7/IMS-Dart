import 'package:flutter/material.dart';
import 'package:ims/models/warehouse_model.dart';
import 'package:ims/services/warehouse_service.dart';
import 'package:ims/utils/colors.dart';
import 'package:ims/widgets/form_field.dart';
import 'package:provider/provider.dart';

class AddWarehouseScreen extends StatefulWidget {
  const AddWarehouseScreen({super.key});

  @override
  State<AddWarehouseScreen> createState() => _AddWarehouseScreenState();
}

class _AddWarehouseScreenState extends State<AddWarehouseScreen> {
  final _formKey = GlobalKey<FormState>();

  // Form controllers
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _countryController = TextEditingController(text: 'Bangladesh');
  final _postalCodeController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _contactEmailController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  final _totalCapacityController = TextEditingController(text: '20000');
  final _rackCapacityController = TextEditingController(text: '5000');
  final _binCapacityController = TextEditingController(text: '15000');
  final _minTempController = TextEditingController(text: '0');
  final _maxTempController = TextEditingController(text: '25');

  bool _temperatureControlled = true;
  bool _hasSecurity = true;
  bool _hasFireSystem = true;
  bool _active = true;
  bool _isSubmitting = false;

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final warehouseService = context.read<WarehouseService>();

      final request = WarehouseCreateRequest(
        code: _codeController.text.trim(),
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim().isEmpty
            ? null
            : _stateController.text.trim(),
        country: _countryController.text.trim(),
        postalCode: _postalCodeController.text.trim(),
        contactPerson: _contactPersonController.text.trim(),
        contactEmail: _contactEmailController.text.trim(),
        contactPhone: _contactPhoneController.text.trim(),
        totalCapacity: int.parse(_totalCapacityController.text),
        rackCapacity: int.parse(_rackCapacityController.text),
        binCapacity: int.parse(_binCapacityController.text),
        temperatureControlled: _temperatureControlled,
        minTemperature: _temperatureControlled
            ? int.parse(_minTempController.text)
            : null,
        maxTemperature: _temperatureControlled
            ? int.parse(_maxTempController.text)
            : null,
        hasSecurity: _hasSecurity,
        hasFireSystem: _hasFireSystem,
        active: _active,
      );

      await warehouseService.createWarehouse(request);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Warehouse created successfully!'),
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
    _codeController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _postalCodeController.dispose();
    _contactPersonController.dispose();
    _contactEmailController.dispose();
    _contactPhoneController.dispose();
    _totalCapacityController.dispose();
    _rackCapacityController.dispose();
    _binCapacityController.dispose();
    _minTempController.dispose();
    _maxTempController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Warehouse'),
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
                controller: _codeController,
                label: 'Warehouse Code *',
                hintText: 'WH-001',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter warehouse code';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              CustomFormField(
                controller: _nameController,
                label: 'Warehouse Name *',
                hintText: 'Main Warehouse',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter warehouse name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              CustomFormField(
                controller: _descriptionController,
                label: 'Description',
                hintText: 'Primary storage facility',
                maxLines: 3,
              ),

              // Location Information Section
              _buildSectionHeader('Location Information'),
              CustomFormField(
                controller: _addressController,
                label: 'Address *',
                hintText: '17/71 Office Building',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: CustomFormField(
                      controller: _cityController,
                      label: 'City *',
                      hintText: 'Dhaka',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter city';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomFormField(
                      controller: _stateController,
                      label: 'State/Province',
                      hintText: 'Dhaka Division',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: CustomFormField(
                      controller: _countryController,
                      label: 'Country *',
                      hintText: 'Bangladesh',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter country';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomFormField(
                      controller: _postalCodeController,
                      label: 'Postal Code *',
                      hintText: '1231',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter postal code';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              // Contact Information Section
              _buildSectionHeader('Contact Information'),
              CustomFormField(
                controller: _contactPersonController,
                label: 'Contact Person *',
                hintText: 'John Doe',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter contact person';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              CustomFormField(
                controller: _contactEmailController,
                label: 'Contact Email *',
                hintText: 'contact@example.com',
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter contact email';
                  }
                  if (!value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              CustomFormField(
                controller: _contactPhoneController,
                label: 'Contact Phone *',
                hintText: '098767888',
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter contact phone';
                  }
                  return null;
                },
              ),

              // Capacity Information Section
              _buildSectionHeader('Capacity Information'),
              Row(
                children: [
                  Expanded(
                    child: CustomFormField(
                      controller: _totalCapacityController,
                      label: 'Total Capacity *',
                      hintText: '20000',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter total capacity';
                        }
                        final parsed = int.tryParse(value);
                        if (parsed == null || parsed <= 0) {
                          return 'Please enter a valid positive number';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomFormField(
                      controller: _rackCapacityController,
                      label: 'Rack Capacity',
                      hintText: '5000',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter rack capacity';
                        }
                        if (int.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomFormField(
                      controller: _binCapacityController,
                      label: 'Bin Capacity',
                      hintText: '15000',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter bin capacity';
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

              // Features Section
              _buildSectionHeader('Features'),
              _buildSwitchTile(
                title: 'Temperature Controlled',
                subtitle: 'Temperature-controlled storage',
                value: _temperatureControlled,
                onChanged: (value) {
                  setState(() {
                    _temperatureControlled = value;
                  });
                },
              ),
              if (_temperatureControlled)
                Padding(
                  padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomFormField(
                          controller: _minTempController,
                          label: 'Min Temperature (°C)',
                          hintText: '0',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomFormField(
                          controller: _maxTempController,
                          label: 'Max Temperature (°C)',
                          hintText: '25',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                ),
              _buildSwitchTile(
                title: 'Security System',
                subtitle: '24/7 security monitoring',
                value: _hasSecurity,
                onChanged: (value) {
                  setState(() {
                    _hasSecurity = value;
                  });
                },
              ),
              _buildSwitchTile(
                title: 'Fire System',
                subtitle: 'Fire detection and suppression',
                value: _hasFireSystem,
                onChanged: (value) {
                  setState(() {
                    _hasFireSystem = value;
                  });
                },
              ),

              // Status Section
              _buildSectionHeader('Status'),
              _buildSwitchTile(
                title: 'Active',
                subtitle: 'Warehouse is operational',
                value: _active,
                onChanged: (value) {
                  setState(() {
                    _active = value;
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
                        'Create Warehouse',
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
          style: const TextStyle(color: AppColors.grey, fontSize: 12),
        ),
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primaryGreen,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }
}
