import 'package:flutter/material.dart';
import 'package:ims/screens/dashboard_screen.dart';
import 'package:ims/screens/login_screen.dart';
import 'package:ims/services/auth_service.dart';
import 'package:ims/utils/colors.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Initialize auth service
    final authService = Provider.of<AuthService>(context, listen: false);
    
    // Wait for storage to be ready and tokens to load
    await Future.delayed(const Duration(seconds: 2));
    
    // Navigate based on auth status
    if (authService.isAuthenticated) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DashboardScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo/Icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.primaryGreen,
                borderRadius: BorderRadius.circular(60),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryGreen.withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                size: 60,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 30),
            
            // App Name
            Text(
              'IMS PRO',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            
            // Tagline
            Text(
              'Inventory Management System',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.darkGrey,
              ),
            ),
            const SizedBox(height: 40),
            
            // Loading indicator
            CircularProgressIndicator(
              color: AppColors.accentGreen,
              strokeWidth: 2,
            ),
            const SizedBox(height: 20),
            
            // Loading text
            Text(
              'Initializing...',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}