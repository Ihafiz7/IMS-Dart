import 'package:flutter/material.dart';
import 'package:ims/utils/colors.dart';

class CreatePurchaseOrderScreen extends StatelessWidget {
  const CreatePurchaseOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Purchase Order'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Complete Purchase Order Form',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            // Add form fields here based on the API requirements
          ],
        ),
      ),
    );
  }
}