// import 'package:flutter/material.dart';
// import 'package:ims/models/supplier_response.dart';
// import 'package:ims/services/auth_service.dart';
// import 'package:ims/utils/colors.dart';
// import 'package:provider/provider.dart';
// import 'package:intl/intl.dart';

// class SupplierScreen extends StatefulWidget {
//   const SupplierScreen({super.key});

//   @override
//   State<SupplierScreen> createState() => _SupplierScreenState();
// }

// class _SupplierScreenState extends State<SupplierScreen> {
//   late Future<SupplierResponse> _suppliersFuture;
//   final DateFormat _dateFormat = DateFormat('MMM dd, yyyy');
//   int _currentPage = 0;
//   final int _pageSize = 10;
//   bool _isLoadingMore = false;

//   @override
//   void initState() {
//     super.initState();
//     _suppliersFuture = _loadSuppliers();
//   }

//   Future<SupplierResponse> _loadSuppliers({int page = 0}) async {
//     final authService = Provider.of<AuthService>(context, listen: false);
//     return await authService.getSuppliers(page: page, size: _pageSize);
//   }

//   Future<void> _refreshSuppliers() async {
//     setState(() {
//       _currentPage = 0;
//       _suppliersFuture = _loadSuppliers();
//     });
//   }

//   Future<void> _loadMoreSuppliers() async {
//     if (_isLoadingMore) return;

//     setState(() {
//       _isLoadingMore = true;
//     });

//     try {
//       final authService = Provider.of<AuthService>(context, listen: false);
//       final nextPageSuppliers = await authService.getSuppliers(
//         page: _currentPage + 1,
//         size: _pageSize,
//       );

//       // In a real app, you would merge the new suppliers with existing ones
//       // For simplicity, we'll just update with the new page
//       setState(() {
//         _currentPage++;
//         _suppliersFuture = Future.value(nextPageSuppliers);
//       });
//     } finally {
//       setState(() {
//         _isLoadingMore = false;
//       });
//     }
//   }

//   void _showAddSupplierDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => const AddSupplierDialog(),
//     ).then((value) {
//       if (value == true) {
//         _refreshSuppliers();
//       }
//     });
//   }

//   void _showSupplierDetails(Supplier supplier) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => SupplierDetailsSheet(supplier: supplier),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Suppliers'),
//         backgroundColor: AppColors.primaryGreen,
//         foregroundColor: Colors.white,
//         elevation: 0,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: _refreshSuppliers,
//             tooltip: 'Refresh',
//           ),
//         ],
//       ),
//       backgroundColor: AppColors.background,
//       floatingActionButton: FloatingActionButton(
//         onPressed: _showAddSupplierDialog,
//         backgroundColor: AppColors.accentGreen,
//         foregroundColor: Colors.white,
//         child: const Icon(Icons.add),
//       ),
//       body: RefreshIndicator(
//         onRefresh: _refreshSuppliers,
//         color: AppColors.accentGreen,
//         child: FutureBuilder<SupplierResponse>(
//           future: _suppliersFuture,
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const Center(child: CircularProgressIndicator());
//             }

//             if (snapshot.hasError) {
//               return Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Icon(
//                       Icons.error_outline,
//                       size: 64,
//                       color: Colors.red,
//                     ),
//                     const SizedBox(height: 16),
//                     const Text(
//                       'Failed to load suppliers',
//                       style: TextStyle(fontSize: 18),
//                     ),
//                     const SizedBox(height: 8),
//                     ElevatedButton(
//                       onPressed: _refreshSuppliers,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: AppColors.accentGreen,
//                       ),
//                       child: const Text('Retry'),
//                     ),
//                   ],
//                 ),
//               );
//             }

//             final supplierResponse = snapshot.data!;

//             if (supplierResponse.empty) {
//               return Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Icons.business,
//                       size: 80,
//                       color: AppColors.primaryGreen.withOpacity(0.3),
//                     ),
//                     const SizedBox(height: 20),
//                     const Text(
//                       'No Suppliers Found',
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                         color: AppColors.darkGrey,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     const Text(
//                       'Add your first supplier using the + button',
//                       style: TextStyle(fontSize: 16, color: AppColors.darkGrey),
//                     ),
//                   ],
//                 ),
//               );
//             }

//             return Column(
//               children: [
//                 // Stats Summary
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   color: Colors.white,
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceAround,
//                     children: [
//                       _buildStatItem(
//                         label: 'Total Suppliers',
//                         value: supplierResponse.totalElements.toString(),
//                         icon: Icons.business,
//                         color: AppColors.primaryGreen,
//                       ),
//                       _buildStatItem(
//                         label: 'Active',
//                         value: supplierResponse.content
//                             .where((s) => s.status == 'ACTIVE')
//                             .length
//                             .toString(),
//                         icon: Icons.check_circle,
//                         color: AppColors.success,
//                       ),
//                       _buildStatItem(
//                         label: 'Pages',
//                         value:
//                             '${_currentPage + 1}/${supplierResponse.totalPages}',
//                         icon: Icons.list,
//                         color: AppColors.info,
//                       ),
//                     ],
//                   ),
//                 ),

//                 // Supplier List
//                 Expanded(
//                   child: ListView.builder(
//                     padding: const EdgeInsets.all(16),
//                     itemCount: supplierResponse.content.length + 1,
//                     itemBuilder: (context, index) {
//                       if (index == supplierResponse.content.length) {
//                         // Load more indicator
//                         if (_isLoadingMore) {
//                           return const Padding(
//                             padding: EdgeInsets.all(16),
//                             child: Center(child: CircularProgressIndicator()),
//                           );
//                         }

//                         if (!supplierResponse.last) {
//                           return Padding(
//                             padding: const EdgeInsets.all(16),
//                             child: ElevatedButton(
//                               onPressed: _loadMoreSuppliers,
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: AppColors.background,
//                                 foregroundColor: AppColors.primaryGreen,
//                               ),
//                               child: const Text('Load More Suppliers'),
//                             ),
//                           );
//                         }

//                         return const SizedBox(); // Last item
//                       }

//                       final supplier = supplierResponse.content[index];
//                       return _buildSupplierCard(supplier);
//                     },
//                   ),
//                 ),
//               ],
//             );
//           },
//         ),
//       ),
//     );
//   }

//   Widget _buildStatItem({
//     required String label,
//     required String value,
//     required IconData icon,
//     required Color color,
//   }) {
//     return Column(
//       children: [
//         Icon(icon, color: color, size: 24),
//         const SizedBox(height: 8),
//         Text(
//           value,
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//             color: color,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           label,
//           style: const TextStyle(fontSize: 12, color: AppColors.darkGrey),
//         ),
//       ],
//     );
//   }

//   Widget _buildSupplierCard(Supplier supplier) {
//     // Fix: Check if rating is null
//     final hasRating = supplier.rating != null;

//     // Fix: Handle null notes
//     final notes = supplier.notes ?? '';

//     return Card(
//       margin: const EdgeInsets.only(bottom: 16),
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: InkWell(
//         onTap: () => _showSupplierDetails(supplier),
//         borderRadius: BorderRadius.circular(12),
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   // Supplier Code and Name
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           supplier.code,
//                           style: const TextStyle(
//                             fontSize: 14,
//                             color: AppColors.darkGrey,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           supplier.name,
//                           style: const TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             color: AppColors.darkGreen,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),

//                   // Status Badge
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 12,
//                       vertical: 4,
//                     ),
//                     decoration: BoxDecoration(
//                       color: supplier.status == 'ACTIVE'
//                           ? AppColors.success.withOpacity(0.1)
//                           : Colors.grey.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(
//                         color: supplier.status == 'ACTIVE'
//                             ? AppColors.success
//                             : Colors.grey,
//                         width: 1,
//                       ),
//                     ),
//                     child: Text(
//                       supplier.status,
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: supplier.status == 'ACTIVE'
//                             ? AppColors.success
//                             : Colors.grey,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 16),

//               // Contact Info
//               Row(
//                 children: [
//                   const Icon(Icons.person, size: 16, color: AppColors.darkGrey),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: Text(
//                       supplier.contactPerson,
//                       style: const TextStyle(
//                         fontSize: 14,
//                         color: AppColors.darkGrey,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 8),

//               Row(
//                 children: [
//                   const Icon(Icons.email, size: 16, color: AppColors.darkGrey),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: Text(
//                       supplier.email,
//                       style: const TextStyle(
//                         fontSize: 14,
//                         color: AppColors.darkGrey,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 8),

//               Row(
//                 children: [
//                   const Icon(Icons.phone, size: 16, color: AppColors.darkGrey),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: Text(
//                       supplier.phone,
//                       style: const TextStyle(
//                         fontSize: 14,
//                         color: AppColors.darkGrey,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 16),

//               // Footer with stats
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   // Credit Limit with Currency
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Credit Limit',
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: AppColors.darkGrey.withOpacity(0.7),
//                         ),
//                       ),
//                       Text(
//                         '${supplier.currencyCode} ${supplier.creditLimit.toStringAsFixed(2)}',
//                         style: const TextStyle(
//                           fontSize: 14,
//                           fontWeight: FontWeight.bold,
//                           color: AppColors.primaryGreen,
//                         ),
//                       ),
//                     ],
//                   ),

//                   // Rating (only show if exists)
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Rating',
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: AppColors.darkGrey.withOpacity(0.7),
//                         ),
//                       ),
//                       hasRating
//                           ? Row(
//                               children: List.generate(5, (starIndex) {
//                                 return Icon(
//                                   starIndex < supplier.rating!
//                                       ? Icons.star
//                                       : Icons.star_border,
//                                   size: 16,
//                                   color: starIndex < supplier.rating!
//                                       ? Colors.amber
//                                       : AppColors.darkGrey,
//                                 );
//                               }),
//                             )
//                           : Text(
//                               'Not rated',
//                               style: const TextStyle(
//                                 fontSize: 12,
//                                 color: AppColors.darkGrey,
//                               ),
//                             ),
//                     ],
//                   ),

//                   // Created Date
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.end,
//                     children: [
//                       Text(
//                         'Added',
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: AppColors.darkGrey.withOpacity(0.7),
//                         ),
//                       ),
//                       Text(
//                         _dateFormat.format(supplier.createdAt),
//                         style: const TextStyle(
//                           fontSize: 12,
//                           color: AppColors.darkGrey,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// // Add Supplier Dialog
// class AddSupplierDialog extends StatefulWidget {
//   const AddSupplierDialog({super.key});

//   @override
//   State<AddSupplierDialog> createState() => _AddSupplierDialogState();
// }

// class _AddSupplierDialogState extends State<AddSupplierDialog> {
//   final _formKey = GlobalKey<FormState>();
//   final Map<String, String> _formData = {
//     'code': '',
//     'name': '',
//     'companyName': '',
//     'address': '',
//     'contactPerson': '',
//     'email': '',
//     'phone': '',
//     'mobilePhone': '',
//     'paymentTerms': 'NET 30',
//     'creditLimit': '10000',
//     'leadTimeDays': '7',
//     'notes': '',
//   };
//   final List<String> _paymentTerms = ['NET 15', 'NET 30', 'NET 45', 'NET 60'];
//   String _selectedPaymentTerm = 'NET 30';
//   bool _isSubmitting = false;

//   Future<void> _submitForm() async {
//     if (!_formKey.currentState!.validate()) return;

//     _formKey.currentState!.save();
//     setState(() => _isSubmitting = true);

//     try {
//       final authService = Provider.of<AuthService>(context, listen: false);

//       final request = SupplierCreateRequest(
//         code: _formData['code']!,
//         name: _formData['name']!,
//         companyName: _formData['companyName']!,
//         address: _formData['address']!,
//         contactPerson: _formData['contactPerson']!,
//         email: _formData['email']!,
//         phone: _formData['phone']!,
//         mobilePhone: _formData['mobilePhone']!,
//         paymentTerms: _selectedPaymentTerm,
//         creditLimit: double.parse(_formData['creditLimit']!),
//         leadTimeDays: int.parse(_formData['leadTimeDays']!),
//         notes: _formData['notes']!,
//       );

//       await authService.createSupplier(request);

//       Navigator.pop(context, true);

//       // Show success message
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: const Text('Supplier created successfully!'),
//           backgroundColor: AppColors.success,
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Error: ${e.toString()}'),
//           backgroundColor: AppColors.error,
//         ),
//       );
//     } finally {
//       setState(() => _isSubmitting = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       insetPadding: const EdgeInsets.all(20),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//       child: Container(
//         constraints: const BoxConstraints(maxHeight: 600),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // Header
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: AppColors.primaryGreen,
//                 borderRadius: const BorderRadius.only(
//                   topLeft: Radius.circular(15),
//                   topRight: Radius.circular(15),
//                 ),
//               ),
//               child: Row(
//                 children: [
//                   const Icon(Icons.business, color: Colors.white, size: 28),
//                   const SizedBox(width: 12),
//                   const Expanded(
//                     child: Text(
//                       'Add New Supplier',
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.close, color: Colors.white),
//                     onPressed: () => Navigator.pop(context),
//                   ),
//                 ],
//               ),
//             ),

//             // Form
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Form(
//                   key: _formKey,
//                   child: SingleChildScrollView(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Basic Information Section
//                         const Text(
//                           'Basic Information',
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.bold,
//                             color: AppColors.darkGreen,
//                           ),
//                         ),
//                         const SizedBox(height: 16),

//                         // Code
//                         TextFormField(
//                           decoration: InputDecoration(
//                             labelText: 'Supplier Code*',
//                             prefixIcon: const Icon(Icons.code),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return 'Supplier code is required';
//                             }
//                             if (value.length < 3 || value.length > 20) {
//                               return 'Code must be 3-20 characters';
//                             }
//                             return null;
//                           },
//                           onSaved: (value) => _formData['code'] = value!,
//                         ),
//                         const SizedBox(height: 16),

//                         // Name
//                         TextFormField(
//                           decoration: InputDecoration(
//                             labelText: 'Supplier Name*',
//                             prefixIcon: const Icon(Icons.business),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return 'Supplier name is required';
//                             }
//                             if (value.length < 2 || value.length > 200) {
//                               return 'Name must be 2-200 characters';
//                             }
//                             return null;
//                           },
//                           onSaved: (value) => _formData['name'] = value!,
//                         ),
//                         const SizedBox(height: 16),

//                         // Company Name
//                         TextFormField(
//                           decoration: InputDecoration(
//                             labelText: 'Company Name',
//                             prefixIcon: const Icon(Icons.corporate_fare),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                           onSaved: (value) =>
//                               _formData['companyName'] = value ?? '',
//                         ),
//                         const SizedBox(height: 16),

//                         // Contact Information Section
//                         const Text(
//                           'Contact Information',
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.bold,
//                             color: AppColors.darkGreen,
//                           ),
//                         ),
//                         const SizedBox(height: 16),

//                         // Contact Person
//                         TextFormField(
//                           decoration: InputDecoration(
//                             labelText: 'Contact Person',
//                             prefixIcon: const Icon(Icons.person),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                           onSaved: (value) =>
//                               _formData['contactPerson'] = value ?? '',
//                         ),
//                         const SizedBox(height: 16),

//                         // Email
//                         TextFormField(
//                           decoration: InputDecoration(
//                             labelText: 'Email Address',
//                             prefixIcon: const Icon(Icons.email),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                           keyboardType: TextInputType.emailAddress,
//                           validator: (value) {
//                             if (value != null && value.isNotEmpty) {
//                               final emailRegex = RegExp(
//                                 r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
//                               );
//                               if (!emailRegex.hasMatch(value)) {
//                                 return 'Please enter a valid email';
//                               }
//                             }
//                             return null;
//                           },
//                           onSaved: (value) => _formData['email'] = value ?? '',
//                         ),
//                         const SizedBox(height: 16),

//                         // Phone
//                         TextFormField(
//                           decoration: InputDecoration(
//                             labelText: 'Phone Number',
//                             prefixIcon: const Icon(Icons.phone),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                           keyboardType: TextInputType.phone,
//                           onSaved: (value) => _formData['phone'] = value ?? '',
//                         ),
//                         const SizedBox(height: 16),

//                         // Mobile Phone
//                         TextFormField(
//                           decoration: InputDecoration(
//                             labelText: 'Mobile Phone',
//                             prefixIcon: const Icon(Icons.phone_android),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                           keyboardType: TextInputType.phone,
//                           onSaved: (value) =>
//                               _formData['mobilePhone'] = value ?? '',
//                         ),
//                         const SizedBox(height: 16),

//                         // Address
//                         TextFormField(
//                           decoration: InputDecoration(
//                             labelText: 'Address',
//                             prefixIcon: const Icon(Icons.location_on),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                           maxLines: 2,
//                           onSaved: (value) =>
//                               _formData['address'] = value ?? '',
//                         ),
//                         const SizedBox(height: 16),

//                         // Financial Information Section
//                         const Text(
//                           'Financial Information',
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.bold,
//                             color: AppColors.darkGreen,
//                           ),
//                         ),
//                         const SizedBox(height: 16),

//                         // Payment Terms
//                         DropdownButtonFormField<String>(
//                           decoration: InputDecoration(
//                             labelText: 'Payment Terms',
//                             prefixIcon: const Icon(Icons.payment),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                           value: _selectedPaymentTerm,
//                           items: _paymentTerms
//                               .map(
//                                 (term) => DropdownMenuItem(
//                                   value: term,
//                                   child: Text(term),
//                                 ),
//                               )
//                               .toList(),
//                           onChanged: (value) {
//                             setState(() {
//                               _selectedPaymentTerm = value!;
//                             });
//                           },
//                         ),
//                         const SizedBox(height: 16),

//                         // Credit Limit
//                         TextFormField(
//                           decoration: InputDecoration(
//                             labelText: 'Credit Limit',
//                             prefixIcon: const Icon(Icons.attach_money),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                           keyboardType: TextInputType.number,
//                           initialValue: '10000',
//                           validator: (value) {
//                             if (value != null && value.isNotEmpty) {
//                               final amount = double.tryParse(value);
//                               if (amount == null || amount < 0) {
//                                 return 'Please enter a valid amount';
//                               }
//                             }
//                             return null;
//                           },
//                           onSaved: (value) =>
//                               _formData['creditLimit'] = value ?? '0',
//                         ),
//                         const SizedBox(height: 16),

//                         // Lead Time
//                         TextFormField(
//                           decoration: InputDecoration(
//                             labelText: 'Lead Time (Days)',
//                             prefixIcon: const Icon(Icons.timer),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                           keyboardType: TextInputType.number,
//                           initialValue: '7',
//                           validator: (value) {
//                             if (value != null && value.isNotEmpty) {
//                               final days = int.tryParse(value);
//                               if (days == null || days < 0) {
//                                 return 'Please enter a valid number of days';
//                               }
//                             }
//                             return null;
//                           },
//                           onSaved: (value) =>
//                               _formData['leadTimeDays'] = value ?? '0',
//                         ),
//                         const SizedBox(height: 16),

//                         // Notes
//                         TextFormField(
//                           decoration: InputDecoration(
//                             labelText: 'Notes',
//                             prefixIcon: const Icon(Icons.note),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                           maxLines: 3,
//                           onSaved: (value) => _formData['notes'] = value ?? '',
//                         ),
//                         const SizedBox(height: 30),

//                         // Submit Button
//                         SizedBox(
//                           width: double.infinity,
//                           child: ElevatedButton(
//                             onPressed: _isSubmitting ? null : _submitForm,
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: AppColors.accentGreen,
//                               foregroundColor: Colors.white,
//                               padding: const EdgeInsets.symmetric(vertical: 16),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(10),
//                               ),
//                             ),
//                             child: _isSubmitting
//                                 ? const SizedBox(
//                                     width: 20,
//                                     height: 20,
//                                     child: CircularProgressIndicator(
//                                       strokeWidth: 2,
//                                       color: Colors.white,
//                                     ),
//                                   )
//                                 : const Text(
//                                     'Add Supplier',
//                                     style: TextStyle(fontSize: 16),
//                                   ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // Supplier Details Bottom Sheet
// class SupplierDetailsSheet extends StatelessWidget {
//   final Supplier supplier;

//   const SupplierDetailsSheet({super.key, required this.supplier});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: const BorderRadius.only(
//           topLeft: Radius.circular(20),
//           topRight: Radius.circular(20),
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.2),
//             blurRadius: 10,
//             spreadRadius: 5,
//           ),
//         ],
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           // Header
//           Container(
//             padding: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               color: AppColors.primaryGreen,
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(20),
//                 topRight: Radius.circular(20),
//               ),
//             ),
//             child: Row(
//               children: [
//                 const Icon(Icons.business, color: Colors.white, size: 30),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         supplier.name,
//                         style: const TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.white,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         supplier.code,
//                         style: TextStyle(
//                           fontSize: 14,
//                           color: Colors.white.withOpacity(0.9),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.close, color: Colors.white),
//                   onPressed: () => Navigator.pop(context),
//                 ),
//               ],
//             ),
//           ),

//           // Content
//           Expanded(
//             child: SingleChildScrollView(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Status and Rating
//                   Row(
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 12,
//                           vertical: 6,
//                         ),
//                         decoration: BoxDecoration(
//                           color: supplier.status == 'ACTIVE'
//                               ? AppColors.success.withOpacity(0.1)
//                               : Colors.grey.withOpacity(0.1),
//                           borderRadius: BorderRadius.circular(20),
//                           border: Border.all(
//                             color: supplier.status == 'ACTIVE'
//                                 ? AppColors.success
//                                 : Colors.grey,
//                           ),
//                         ),
//                         child: Text(
//                           supplier.status,
//                           style: TextStyle(
//                             color: supplier.status == 'ACTIVE'
//                                 ? AppColors.success
//                                 : Colors.grey,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                       const Spacer(),
//                       Row(
//                         children: List.generate(5, (index) {
//                           return Icon(
//                             index < supplier.rating
//                                 ? Icons.star
//                                 : Icons.star_border,
//                             color: Colors.amber,
//                             size: 20,
//                           );
//                         }),
//                       ),
//                     ],
//                   ),

//                   const SizedBox(height: 20),

//                   // Contact Information
//                   const Text(
//                     'Contact Information',
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                       color: AppColors.darkGreen,
//                     ),
//                   ),
//                   const SizedBox(height: 12),

//                   _buildDetailItem(
//                     icon: Icons.person,
//                     label: 'Contact Person',
//                     value: supplier.contactPerson,
//                   ),
//                   _buildDetailItem(
//                     icon: Icons.email,
//                     label: 'Email',
//                     value: supplier.email,
//                   ),
//                   _buildDetailItem(
//                     icon: Icons.phone,
//                     label: 'Phone',
//                     value: supplier.phone,
//                   ),
//                   _buildDetailItem(
//                     icon: Icons.phone_android,
//                     label: 'Mobile',
//                     value: supplier.mobilePhone,
//                   ),
//                   _buildDetailItem(
//                     icon: Icons.location_on,
//                     label: 'Address',
//                     value: supplier.address,
//                   ),

//                   const SizedBox(height: 20),

//                   // Company Information
//                   const Text(
//                     'Company Information',
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                       color: AppColors.darkGreen,
//                     ),
//                   ),
//                   const SizedBox(height: 12),

//                   _buildDetailItem(
//                     icon: Icons.corporate_fare,
//                     label: 'Company Name',
//                     value: supplier.companyName,
//                   ),
//                   _buildDetailItem(
//                     icon: Icons.web,
//                     label: 'Website',
//                     value: supplier.website.isNotEmpty
//                         ? supplier.website
//                         : 'Not provided',
//                   ),
//                   _buildDetailItem(
//                     icon: Icons.fax,
//                     label: 'Fax',
//                     value: supplier.faxNumber.isNotEmpty
//                         ? supplier.faxNumber
//                         : 'Not provided',
//                   ),

//                   const SizedBox(height: 20),

//                   // Financial Information
//                   const Text(
//                     'Financial Information',
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                       color: AppColors.darkGreen,
//                     ),
//                   ),
//                   const SizedBox(height: 12),

//                   _buildDetailItem(
//                     icon: Icons.attach_money,
//                     label: 'Credit Limit',
//                     value: '\$${supplier.creditLimit.toStringAsFixed(2)}',
//                   ),
//                   _buildDetailItem(
//                     icon: Icons.account_balance_wallet,
//                     label: 'Current Balance',
//                     value: '\$${supplier.currentBalance.toStringAsFixed(2)}',
//                   ),
//                   _buildDetailItem(
//                     icon: Icons.payment,
//                     label: 'Payment Terms',
//                     value: supplier.paymentTerms,
//                   ),
//                   _buildDetailItem(
//                     icon: Icons.currency_exchange,
//                     label: 'Currency',
//                     value: supplier.currencyCode,
//                   ),

//                   const SizedBox(height: 20),

//                   // Performance Metrics
//                   const Text(
//                     'Performance Metrics',
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                       color: AppColors.darkGreen,
//                     ),
//                   ),
//                   const SizedBox(height: 12),

//                   Row(
//                     children: [
//                       Expanded(
//                         child: _buildMetricItem(
//                           label: 'Reliability',
//                           value:
//                               '${supplier.reliabilityScore.toStringAsFixed(1)}/10',
//                           color: AppColors.success,
//                         ),
//                       ),
//                       Expanded(
//                         child: _buildMetricItem(
//                           label: 'On-time Delivery',
//                           value:
//                               '${supplier.onTimeDeliveryRate.toStringAsFixed(1)}%',
//                           color: AppColors.info,
//                         ),
//                       ),
//                       Expanded(
//                         child: _buildMetricItem(
//                           label: 'Quality',
//                           value:
//                               '${supplier.qualityRating.toStringAsFixed(1)}/10',
//                           color: AppColors.warning,
//                         ),
//                       ),
//                     ],
//                   ),

//                   const SizedBox(height: 20),

//                   // Additional Information
//                   const Text(
//                     'Additional Information',
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                       color: AppColors.darkGreen,
//                     ),
//                   ),
//                   const SizedBox(height: 12),

//                   _buildDetailItem(
//                     icon: Icons.timer,
//                     label: 'Lead Time',
//                     value: '${supplier.leadTimeDays} days',
//                   ),
//                   _buildDetailItem(
//                     icon: Icons.calendar_today,
//                     label: 'Created',
//                     value: DateFormat(
//                       'MMM dd, yyyy',
//                     ).format(supplier.createdAt),
//                   ),
//                   _buildDetailItem(
//                     icon: Icons.update,
//                     label: 'Last Updated',
//                     value: DateFormat(
//                       'MMM dd, yyyy',
//                     ).format(supplier.updatedAt),
//                   ),

//                   // Notes
//                   if (supplier.notes.isNotEmpty) ...[
//                     const SizedBox(height: 20),
//                     const Text(
//                       'Notes',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                         color: AppColors.darkGreen,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: AppColors.background,
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                       child: Text(
//                         supplier.notes,
//                         style: const TextStyle(color: AppColors.darkGrey),
//                       ),
//                     ),
//                   ],

//                   const SizedBox(height: 30),
//                 ],
//               ),
//             ),
//           ),

//           // Action Buttons
//           Container(
//             padding: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               border: Border(top: BorderSide(color: Colors.grey.shade200)),
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: OutlinedButton(
//                     onPressed: () => Navigator.pop(context),
//                     style: OutlinedButton.styleFrom(
//                       padding: const EdgeInsets.symmetric(vertical: 12),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     ),
//                     child: const Text('Close'),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: ElevatedButton(
//                     onPressed: () {
//                       // Edit functionality
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: AppColors.accentGreen,
//                       foregroundColor: Colors.white,
//                       padding: const EdgeInsets.symmetric(vertical: 12),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     ),
//                     child: const Text('Edit'),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDetailItem({
//     required IconData icon,
//     required String label,
//     required String value,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, size: 20, color: AppColors.darkGrey),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: AppColors.darkGrey.withOpacity(0.7),
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   value,
//                   style: const TextStyle(
//                     fontSize: 14,
//                     color: AppColors.darkGrey,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildMetricItem({
//     required String label,
//     required String value,
//     required Color color,
//   }) {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 4),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: color.withOpacity(0.3)),
//       ),
//       child: Column(
//         children: [
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//               color: color,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             label,
//             style: const TextStyle(fontSize: 12, color: AppColors.darkGrey),
//           ),
//         ],
//       ),
//     );
//   }
// }
