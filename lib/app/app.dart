import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:kscos/app/app_router.dart';
import 'package:kscos/app/route_names.dart';
import 'package:kscos/app/theme.dart';

/// KSCOS: KIOT Smart Campus Ordering System
/// The root application widget that initializes theme, routing, and future services.
class KSCOSApp extends StatelessWidget {
  final GlobalKey<NavigatorState>? navigatorKey;

  const KSCOSApp({
    super.key,
    this.navigatorKey,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KSCOS',
      
      // Navigator & Routing
      navigatorKey: AppRouter.navigatorKey,
      initialRoute: RouteNames.splash,
      onGenerateRoute: AppRouter.generateRoute,

      // Theme Support (Material 3)
      theme: KSCOSTheme.lightTheme,
      darkTheme: KSCOSTheme.darkTheme,
      themeMode: ThemeMode.system,

      // Multi-Input Scroll Behavior
      scrollBehavior: const AppScrollBehavior(),

      // Responsive & Performance Builder
      builder: (context, child) {
        return _ResponsiveBuilder(child: child!);
      },
    );
  }
}

/// Enhanced ScrollBehavior supporting Touch, Mouse, and Desktop interaction.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

/// Global Responsive Wrapper
class _ResponsiveBuilder extends StatelessWidget {
  final Widget child;

  const _ResponsiveBuilder({required this.child});

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.noScaling,
      ),
      child: child,
    );
  }
}
