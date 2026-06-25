import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/storage/hive_storage.dart';
import 'core/notifications/notification_service.dart';
import 'core/security/secure_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set status bar style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Hive
  await HiveStorage.initialize();
  await HiveStorage.openAllBoxes();

  // Initialize notifications
  await NotificationService.initialize();

  // Store the provided API key if not already set
  final hasKey = await SecureStorageService.hasApiKey();
  if (!hasKey) {
    await SecureStorageService.setApiKey(
      'YOUR_API_KEY_HERE',
    );
  }

  runApp(const ProviderScope(child: YukiApp()));
}

class YukiApp extends StatelessWidget {
  const YukiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Yuki 💕',
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
