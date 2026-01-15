import 'package:flutter/material.dart';
import 'package:ims/models/location_model.dart';
import 'package:ims/services/location_service.dart';
import 'package:ims/utils/colors.dart';
import 'package:ims/widgets/form_field.dart';
import 'package:provider/provider.dart';

class AddLocationScreen extends StatefulWidget {
  final int warehouseId;
  final String warehouseName;

  const AddLocationScreen({
    super.key,
    required this.warehouseId,
    required this.warehouseName,
  });

  @override
  State<AddLocationScreen> createState() => _AddLocationScreenState();
}

class _AddLocationScreenState extends State<AddLocationScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Form controllers
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _zoneController = TextEditingController();
  final _aisleController = TextEditingController();
  final _rackController = TextEditingController();
  final _shelfController = TextEditingController();
  final _binController = TextEditingController();
  final _sectionController = TextEditingController();
  final _locationTypeController = TextEditingController();
  final _maxWeightController = TextEditingController();
  final _maxVolumeController = TextEditingController();
  final _maxQuantityController = TextEditingController(text: '100');
  final _notesController = TextEditingController();

  bool _pickable = true;
  bool _putaway = true;
  bool _fastMoving = true;
  bool _isSubmitting = false;

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final locationService = context.read<LocationService>();
      
      final request = LocationCreateRequest(
        code: _codeController.text.trim(),
        name: _nameController.text.trim(),
        zone: _zoneController.text.trim().isEmpty ? null : _zoneController.text.trim(),
        aisle: _aisleController.text.trim().isEmpty ? null : _aisleController.text.trim(),
        rack: _rackController.text.trim().isEmpty ? null : _rackController.text.trim(),
        shelf: _shelfController.text.trim().isEmpty ? null : _shelfController.text.trim(),
        bin: _binController.text.trim().isEmpty ? null : _binController.text.trim(),
        section: _sectionController.text.trim().isEmpty ? null : _sectionController.text.trim(),
        locationType: _locationTypeController.text.trim().isEmpty ? null : _locationTypeController.text.trim(),
        maxWeight: _maxWeightController.text.trim().isEmpty ? null : double.tryParse(_maxWeightController.text.trim()),
        maxVolume: _maxVolumeController.text.trim().isEmpty ? null : double.tryParse(_maxVolumeController.text.trim()),
        maxQuantity: int.parse(_maxQuantityController.text.trim()),
        pickable: _pickable,
        putaway: _putaway,
        fastMoving: _fastMoving,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      );

      await locationService.createLocation(widget.warehouseId, request);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Location created successfully!'),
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
    _zoneController.dispose();
    _aisleController.dispose();
    _rackController.dispose();
    _shelfController.dispose();
    _binController.dispose();
    _sectionController.dispose();
    _locationTypeController.dispose();
    _maxWeightController.dispose();
    _maxVolumeController.dispose();
    _maxQuantityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Location to ${widget.warehouseName}'),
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
              // Warehouse Info
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warehouse,
                        color: AppColors.primaryGreen,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.warehouseName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkGrey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Warehouse ID: ${widget.warehouseId}',
                              style: const TextStyle(
                                color: AppColors.grey,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Basic Information Section
              _buildSectionHeader('Basic Information'),
              CustomFormField(
                controller: _codeController,
                label: 'Location Code *',
                hintText: 'LOC-WH-1',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter location code';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              CustomFormField(
                controller: _nameController,
                label: 'Location Name *',
                hintText: 'Main Location',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter location name';
                  }
                  return null;
                },
              ),

              // Location Details Section
              _buildSectionHeader('Location Details'),
              Row(
                children: [
                  Expanded(
                    child: CustomFormField(
                      controller: _zoneController,
                      label: 'Zone',
                      hintText: 'Red Zone',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomFormField(
                      controller: _aisleController,
                      label: 'Aisle',
                      hintText: 'East Aisle',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: CustomFormField(
                      controller: _rackController,
                      label: 'Rack',
                      hintText: '43A',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomFormField(
                      controller: _shelfController,
                      label: 'Shelf',
                      hintText: '12',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: CustomFormField(
                      controller: _binController,
                      label: 'Bin',
                      hintText: '10',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomFormField(
                      controller: _sectionController,
                      label: 'Section',
                      hintText: 'Section A',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              CustomFormField(
                controller: _locationTypeController,
                label: 'Location Type',
                hintText: 'Storage, Pick, etc.',
              ),

              // Capacity Information Section
              _buildSectionHeader('Capacity Information'),
              Row(
                children: [
                  Expanded(
                    child: CustomFormField(
                      controller: _maxWeightController,
                      label: 'Max Weight (kg)',
                      hintText: '100.5',
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomFormField(
                      controller: _maxVolumeController,
                      label: 'Max Volume (m³)',
                      hintText: '2.5',
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              CustomFormField(
                controller: _maxQuantityController,
                label: 'Max Quantity *',
                hintText: '100',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter max quantity';
                  }
                  final parsed = int.tryParse(value);
                  if (parsed == null || parsed <= 0) {
                    return 'Please enter a valid positive number';
                  }
                  return null;
                },
              ),

              // Features Section
              _buildSectionHeader('Features'),
              _buildSwitchTile(
                title: 'Pickable',
                subtitle: 'Items can be picked from this location',
                value: _pickable,
                onChanged: (value) {
                  setState(() {
                    _pickable = value;
                  });
                },
              ),
              _buildSwitchTile(
                title: 'Putaway',
                subtitle: 'Items can be stored in this location',
                value: _putaway,
                onChanged: (value) {
                  setState(() {
                    _putaway = value;
                  });
                },
              ),
              _buildSwitchTile(
                title: 'Fast Moving',
                subtitle: 'Fast-moving items location',
                value: _fastMoving,
                onChanged: (value) {
                  setState(() {
                    _fastMoving = value;
                  });
                },
              ),

              // Notes Section
              _buildSectionHeader('Notes'),
              CustomFormField(
                controller: _notesController,
                label: 'Notes',
                hintText: 'Additional information',
                maxLines: 3,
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
                        'Create Location',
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
      )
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