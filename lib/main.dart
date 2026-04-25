import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

// Core
import 'core/network/api_client.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_colors.dart';

// Data Services
import 'data/services/auth_service.dart';
import 'data/services/photographer_service.dart';
import 'data/services/booking_service.dart';
import 'data/services/category_service.dart';
import 'data/services/package_service.dart';
import 'data/services/event_type_service.dart';
import 'data/services/chat_service.dart';
import 'data/services/subscription_service.dart';

// Features — Auth
import 'features/auth/auth_controller.dart';
import 'features/auth/splash_screen.dart';
import 'features/auth/login_screen.dart';

// Features — Navigation
import 'features/client/client_main_nav_screen.dart';
import 'features/vendor/vendor_main_nav_screen.dart';
import 'features/onboarding/landing_screen.dart';
import 'features/vendor/packages/package_management_screen.dart';
import 'features/vendor/categories/custom_category_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  // ── Initialize Core Dependencies ──────────────────────
  final storageService = await StorageService().init();
  Get.put(storageService);
  Get.put(ApiClient());

  // ── Register Data Services ────────────────────────────
  Get.put(AuthService());
  Get.put(PhotographerService());
  Get.put(BookingService());
  Get.put(CategoryService());
  Get.put(PackageService());
  Get.put(EventTypeService());
  Get.put(ChatService());
  Get.put(SubscriptionService());

  // ── Register Controllers ──────────────────────────────
  Get.put(AuthController());

  runApp(const CamfexApp());
}

class CamfexApp extends StatelessWidget {
  const CamfexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Camfex',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          elevation: 0,
          scrolledUnderElevation: 0,
          iconTheme: IconThemeData(color: AppColors.white),
        ),
      ),
      initialRoute: '/splash',
      getPages: [
        GetPage(name: '/splash', page: () => const SplashScreen()),
        GetPage(name: '/login', page: () => const LoginScreen()),
        GetPage(name: '/landing', page: () => const LandingScreen()),
        GetPage(name: '/client-main', page: () => const ClientMainNavScreen()),
        GetPage(name: '/vendor-main', page: () => const VendorMainNavScreen()),
        GetPage(name: '/vendor-packages', page: () => const PackageManagementScreen()),
        GetPage(name: '/vendor-categories', page: () => const CustomCategoryScreen()),
      ],
    );
  }
}
