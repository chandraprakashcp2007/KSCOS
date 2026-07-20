import 'package:flutter/material.dart';
import 'package:kscos/app/route_names.dart';

import 'package:kscos/features/home/presentation/home_screen.dart';
import 'package:kscos/features/splash/presentaion/splash_screen.dart';
import 'package:kscos/features/authentication/presentation/login_screen.dart';
import 'package:kscos/features/authentication/presentation/register_screen.dart';
import 'package:kscos/features/authentication/presentation/forgot_password_screen.dart';
import 'package:kscos/features/search/presentation/search_screen.dart';
import 'package:kscos/features/search/presentation/search_result_screen.dart';
import 'package:kscos/features/notification/presentation/notification_screen.dart';
import 'package:kscos/features/profile/presentation/profile_screen.dart';
import 'package:kscos/features/settings/presentation/settings_screen.dart';
import 'package:kscos/features/profile/presentation/about_kscos_screen.dart';
import 'package:kscos/features/products/presentation/product_listing_screen.dart';
import 'package:kscos/features/products/presentation/product_detail_screen.dart';
import 'package:kscos/features/profile/presentation/favorites_screen.dart';
import 'package:kscos/cart/presentation/cart_screen.dart';
import 'package:kscos/features/payment/presentation/checkout_screen.dart';
import 'package:kscos/features/payment/presentation/payment_screen.dart';
import 'package:kscos/features/orders/presentation/order_success_screen.dart';
import 'package:kscos/features/orders/presentation/order_history_screen.dart';
import 'package:kscos/features/orders/presentation/order_tracking_screen.dart';
import 'package:kscos/features/orders/presentation/qr_pickup_screen.dart';
import 'package:kscos/features/wallet/presentation/wallet_screen.dart';
import 'package:kscos/features/profile/presentation/coupons_screen.dart';
import 'package:kscos/features/shops/presentation/shop_detail_screen.dart';
import 'package:kscos/features/student/presentation/shop_selection_screen.dart';
import 'package:kscos/features/profile/presentation/help_support_screen.dart';


// Admin screens
import 'package:kscos/admin/admin_home.dart';
import 'package:kscos/admin/manage_users.dart';
import 'package:kscos/admin/manage_orders.dart';

// Screens folder
import 'package:kscos/screens/ai_recommendation_screen.dart';

class AppRouter {
  /// Global navigator key for context-less navigation
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// Main route generator
  static Route<dynamic> generateRoute(RouteSettings settings) {
    final args = settings.arguments;

    switch (settings.name) {
      // Core Routes
      case RouteNames.splash:
        return _createFadeRoute(const SplashScreen());

      case RouteNames.login:
        return _createFadeRoute(const LoginScreen());

      case RouteNames.register:
        return _createSlideRoute(const RegisterScreen());

      case RouteNames.forgotPassword:
        return _createSlideRoute(const ForgotPasswordScreen());

      case RouteNames.home:
        return _createFadeRoute(const HomeScreen());


      case RouteNames.search:
        return _createFadeRoute(const SearchScreen());

      case RouteNames.searchResults:
        return _createSlideRoute(const SearchResultScreen());

      case RouteNames.notifications:
        return _createSlideRoute(const NotificationScreen());

      case RouteNames.profile:
        return _createFadeRoute(const ProfileScreen());

      case RouteNames.settings:
        return _createSlideRoute(const SettingsScreen());

      case RouteNames.aboutKSCOS:
        return _createSlideRoute(const AboutKscosScreen());

      // Campus Services
      case RouteNames.foodCourt:
      case RouteNames.juiceShop:
      case RouteNames.stationery:
      case RouteNames.giftShop:
        if (args is Map<String, dynamic>) {
          return _createFadeRoute(ShopDetailScreen(
            shopId: args['shopId'] ?? '',
            shopName: args['shopName'] ?? '',
            shopImage: args['shopImage'] ?? '',
          ));
        }
        return _createFadeRoute(const ShopSelectionScreen());

      // Products
      case RouteNames.products:
        if (args is Map<String, dynamic>) {
          return _createSlideRoute(ProductListingScreen(
            shopId: args['shopId'] ?? "shop_001",
            shopName: args['shopName'] ?? "Main Food Court",
            shopImage: args['shopImage'] ?? "",
          ));
        }
        return _createSlideRoute(const ProductListingScreen());

      case RouteNames.productDetails:
        if (args is String) {
          return _createSlideRoute(ProductDetailScreen(productId: args));
        } else if (args is Map<String, dynamic>) {
          return _createSlideRoute(ProductDetailScreen(productId: args['productId'] ?? ''));
        }
        return _buildUnknownPage();

      case RouteNames.favorites:
        return _createSlideRoute(const FavoritesScreen());

      // Cart & Payment
      case RouteNames.cart:
        return _createSlideRoute(const CartScreen());

      case RouteNames.checkout:
        return _createSlideRoute(const CheckoutScreen());

      case RouteNames.payment:
        return _createSlideRoute(const PaymentScreen());

      case RouteNames.orderSuccess:
      case RouteNames.paymentSuccess:
        return _createFadeRoute(const OrderSuccessScreen());

      // Orders
      case RouteNames.orders:
      case RouteNames.orderHistory:
        return _createSlideRoute(const OrderHistoryScreen());

      case RouteNames.liveTracking:
        return _createSlideRoute(const OrderTrackingScreen());

      case RouteNames.qrPickup:
        return _createSlideRoute(const QrPickupScreen());

      // Wallet & Rewards
      case RouteNames.wallet:
        return _createSlideRoute(const WalletScreen());

      case RouteNames.coupons:
        return _createSlideRoute(const CouponsScreen());

      // AI
      case RouteNames.aiRecommendations:
        return _createFadeRoute(const AIRecommendationScreen());

      // Admin
      case RouteNames.adminDashboard:
        return _createFadeRoute(const AdminHome());
      
      case RouteNames.userManagement:
        return _createSlideRoute(const ManageUsers());
        
      case RouteNames.orderManagement:
        return _createSlideRoute(const ManageOrders());

      // Fallback for any unknown route
      default:
        return _buildUnknownPage();
    }
  }

  // MARK: - Transitions

  static PageRouteBuilder _createFadeRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  static PageRouteBuilder _createSlideRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutQuart;
        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 350),
    );
  }

  static PageRouteBuilder _createScaleRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.fastOutSlowIn),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  static Route<dynamic> _buildUnknownPage() {
    return MaterialPageRoute(
      builder: (_) => const NotFoundScreen(),
    );
  }

  // MARK: - Navigation Helpers

  static Future<T?> push<T>(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!.pushNamed<T>(routeName, arguments: arguments);
  }

  static Future<T?> pushReplacement<T>(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!.pushReplacementNamed<T, dynamic>(routeName, arguments: arguments);
  }

  static Future<T?> pushAndRemoveUntil<T>(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!.pushNamedAndRemoveUntil<T>(
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  static void pop<T>([T? result]) {
    if (canPop()) {
      navigatorKey.currentState!.pop<T>(result);
    }
  }

  static bool canPop() {
    return navigatorKey.currentState != null && navigatorKey.currentState!.canPop();
  }
}

// MARK: - Unknown Route Screen

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.surface,
              theme.colorScheme.surfaceVariant.withOpacity(0.5),
            ],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 404 Illustration Placeholder (Icon with background)
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.explore_off_outlined,
                    size: 100,
                    color: theme.colorScheme.error,
                  ),
                ),
                const SizedBox(height: 48),
                Text(
                  'Page Not Found',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'The requested page does not exist or you don\'t have permission to access it.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 64),
                ElevatedButton.icon(
                  onPressed: () {
                    AppRouter.pushAndRemoveUntil(RouteNames.home);
                  },
                  icon: const Icon(Icons.home_rounded),
                  label: const Text('Go Home'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
