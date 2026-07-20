import 'dart:async';
import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'app/app_router.dart';
import 'firebase_options.dart';
import 'providers/cart_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/order_provider.dart';
import 'providers/theme_provider.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // 1. Initialize Firebase
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      log("Firebase Initialized Successfully");
    } catch (e) {
      log("Firebase Initialization Failed: $e");
      // Continue launching the app even if Firebase fails, 
      // as we are using dummy data for now.
    }

    // 2. Initialize Core Services
    await _initializeServices();

    // 3. Set up Error Handling
    _setupErrorHandling();

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => OrderProvider()),
          ChangeNotifierProvider(create: (_) => NotificationProvider()),
          ChangeNotifierProvider(create: (_) => CartProvider()),
        ],
        child: const KSCOSApp(),
      ),
    );
  }, (error, stack) {
    log("Uncaught Async Error: $error", stackTrace: stack);
    // TODO: Send to Firebase Crashlytics in production
  });
}

/// Initialize startup services
Future<void> _initializeServices() async {
  try {
    // Notification Service
    await NotificationService.init();
    await NotificationService.requestPermissions();

    // Add other service initializations here
    // e.g., Analytics, Local Storage, etc.
    log("Startup Services Initialized Successfully");
  } catch (e) {
    log("Error initializing services: $e");
  }
}

/// Configure global error handling for Flutter and Platform
void _setupErrorHandling() {
  // Capture Flutter framework errors
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    log("Flutter Error: ${details.exception}", stackTrace: details.stack);
    // TODO: FirebaseCrashlytics.instance.recordFlutterError(details);
  };

  // Capture platform-level errors
  PlatformDispatcher.instance.onError = (error, stack) {
    log("Platform Error: $error", stackTrace: stack);
    // TODO: FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
}
