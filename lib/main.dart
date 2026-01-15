import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:ims/screens/dashboard_screen.dart';
import 'package:ims/screens/login_screen.dart';
import 'package:ims/screens/purchase_order_screen.dart';
import 'package:ims/screens/splash_screen.dart';
import 'package:ims/screens/supplier_list_screen.dart';
import 'package:ims/screens/warehouse_screen.dart';
import 'package:ims/services/api_client.dart';
import 'package:ims/services/api_interceptor.dart';
import 'package:ims/services/auth_service.dart';
import 'package:ims/services/location_service.dart';
import 'package:ims/services/product_service.dart';
import 'package:ims/services/purchase_order_service.dart';
import 'package:ims/services/supplier_service.dart';
import 'package:ims/services/warehouse_service.dart';
import 'package:ims/utils/colors.dart';
import 'package:provider/provider.dart';

void main() {
  // Add this line to fix the Provider error temporarily
  // Remove it once everything is working
  Provider.debugCheckInvalidValueType = null;

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) {
            final authService = AuthService();
            final apiClient = ApiClient();
            apiClient.dio.interceptors.add(ApiInterceptor(authService));
            return authService;
          },
        ),
        // Change SupplierService to ChangeNotifierProxyProvider
        ChangeNotifierProxyProvider<AuthService, SupplierService>(
          create: (context) {
            final dio = Dio(
              BaseOptions(
                baseUrl: 'https://ims-docker.onrender.com',
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            );

            // Initially without auth token - will be set in update
            return SupplierService(dio);
          },
          update: (context, authService, supplierService) {
            if (supplierService == null) return SupplierService(Dio());

            // Update the Dio instance with current auth token
            final dio = Dio(
              BaseOptions(
                baseUrl: 'https://ims-docker.onrender.com',
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            );

            dio.interceptors.add(
              InterceptorsWrapper(
                onRequest: (options, handler) {
                  if (authService.accessToken != null) {
                    options.headers['Authorization'] =
                        'Bearer ${authService.accessToken}';
                  }
                  return handler.next(options);
                },
              ),
            );

            // Return new service with updated Dio
            return SupplierService(dio);
          },
        ),
        // Change WarehouseService to ChangeNotifierProxyProvider
        ChangeNotifierProxyProvider<AuthService, WarehouseService>(
          create: (context) {
            final dio = Dio(
              BaseOptions(
                baseUrl: 'https://ims-docker.onrender.com',
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            );

            // Initially without auth token - will be set in update
            return WarehouseService(dio);
          },
          update: (context, authService, warehouseService) {
            if (warehouseService == null) return WarehouseService(Dio());

            // Update the Dio instance with current auth token
            final dio = Dio(
              BaseOptions(
                baseUrl: 'https://ims-docker.onrender.com',
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            );

            dio.interceptors.add(
              InterceptorsWrapper(
                onRequest: (options, handler) {
                  if (authService.accessToken != null) {
                    options.headers['Authorization'] =
                        'Bearer ${authService.accessToken}';
                  }
                  return handler.next(options);
                },
              ),
            );

            // Return new service with updated Dio
            return WarehouseService(dio);
          },
        ),
        ChangeNotifierProxyProvider<AuthService, LocationService>(
          create: (context) {
            final dio = Dio(
              BaseOptions(
                baseUrl: 'https://ims-docker.onrender.com',
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            );
            return LocationService(dio);
          },
          update: (context, authService, locationService) {
            if (locationService == null) return LocationService(Dio());

            final dio = Dio(
              BaseOptions(
                baseUrl: 'https://ims-docker.onrender.com',
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            );

            dio.interceptors.add(
              InterceptorsWrapper(
                onRequest: (options, handler) {
                  if (authService.accessToken != null) {
                    options.headers['Authorization'] =
                        'Bearer ${authService.accessToken}';
                  }
                  return handler.next(options);
                },
              ),
            );

            return LocationService(dio);
          },
        ),
        ChangeNotifierProxyProvider<AuthService, ProductService>(
          create: (context) {
            final dio = Dio(
              BaseOptions(
                baseUrl: 'https://ims-docker.onrender.com',
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            );
            return ProductService(dio);
          },
          update: (context, authService, productService) {
            if (productService == null) return ProductService(Dio());

            final dio = Dio(
              BaseOptions(
                baseUrl: 'https://ims-docker.onrender.com',
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            );

            dio.interceptors.add(
              InterceptorsWrapper(
                onRequest: (options, handler) {
                  if (authService.accessToken != null) {
                    options.headers['Authorization'] =
                        'Bearer ${authService.accessToken}';
                  }
                  return handler.next(options);
                },
              ),
            );

            return ProductService(dio);
          },
        ),
        ChangeNotifierProxyProvider<AuthService, PurchaseOrderService>(
  create: (context) {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://ims-docker.onrender.com',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    return PurchaseOrderService(dio);
  },
  update: (context, authService, purchaseOrderService) {
    if (purchaseOrderService == null) return PurchaseOrderService(Dio());

    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://ims-docker.onrender.com',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (authService.accessToken != null) {
            options.headers['Authorization'] =
                'Bearer ${authService.accessToken}';
          }
          return handler.next(options);
        },
      ),
    );

    return PurchaseOrderService(dio);
  },
),
      ],
      child: MaterialApp(
        title: 'IMS - Spring Boot',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: createMaterialColor(AppColors.primaryGreen),
          scaffoldBackgroundColor: AppColors.background,
          colorScheme: ColorScheme.fromSwatch(
            primarySwatch: createMaterialColor(AppColors.primaryGreen),
            backgroundColor: AppColors.background,
          ),
          appBarTheme: AppBarTheme(
            backgroundColor: AppColors.primaryGreen,
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: AppColors.lightGrey,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
          ),
        ),
        home: const SplashScreen(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/dashboard': (context) => const DashboardScreen(),
          '/suppliers': (context) => const SupplierListScreen(),
          '/warehouses': (context) => const WarehouseScreen(),
          '/purchase-orders': (context) => const PurchaseOrderScreen(),
        },
      ),
    );
  }
}
