import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:petmerchant/apis/services/getIt_locator.dart';
import 'package:petmerchant/apis/services/secureStorageServices.dart';
import 'package:petmerchant/constants/route_observer.dart';
import 'package:petmerchant/views/homeScreens/mainScreen.dart';
import 'package:petmerchant/views/authScreens/loginUserScreen.dart';
import 'package:petmerchant/constants/theme.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('zh_CN', null);
  await initializeDateFormatting('en_US', null);
  setupLocator();

  // // Initialize SDK keys (only saves if not already set)
  // await _initializeSdkKeys();

  runApp(const ProviderScope(child: MyApp()));
}

// /// Initialize SDK keys in secure storage.
// /// These are saved once and retrieved securely when needed.
// /// Note: WeChat Secret Key is NOT stored here - it's used on your backend server!
// Future<void> _initializeSdkKeys() async {
//   final storage = getIt<StorageService>();

//   // WeChat SDK - App ID only (Secret is used on backend, not in app!)
//   final existingAppId = await storage.getWeChatAppId();
//   if (existingAppId == null) {
//     await storage.saveWeChatAppId('wx2e310260bfd720e0');
//   }

//   // AMap SDK Key
//   final existingAMapKey = await storage.getAMapApiKey();
//   if (existingAMapKey == null) {
//     await storage.saveAMapApiKey('c47f797b58454736a067df5b58e09478');
//   }
// }

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Pet Merchant',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.system,
          navigatorObservers: [routeObserver],

          // CHANGE: Instead of directly calling MainScreen, use the AuthGuard
          home: const AuthGuard(),
        );
      },
    );
  }
}

/// A wrapper widget that determines which screen to show on startup
class AuthGuard extends StatelessWidget {
  const AuthGuard({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      // Check if the user has a token in secure storage
      future: getIt<StorageService>().hasToken(),
      builder: (context, snapshot) {
        // 1. While loading (checking storage), show a loading spinner or Splash Screen
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 2. If 'hasToken' returns true, go to MainScreen
        if (snapshot.hasData && snapshot.data == true) {
          return const MainScreen();
        }

        return const LoginUserScreen();
      },
    );
  }
}
