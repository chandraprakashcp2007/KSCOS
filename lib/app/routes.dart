import 'package:flutter/material.dart';

// Import Models
import '../features/profile/presentation/settings_screen.dart';
import '../models/food_model.dart';

// Import Authentication Screens
import '../screens/splash_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/forgot_password_screen.dart';

// Import Student Screens
import '../screens/home_screen.dart';
import '../screens/shop_screen.dart';
import '../screens/search_screen.dart';
import '../screens/food_details_screen.dart';
import '../screens/cart_screen.dart';
import '../screens/checkout_screen.dart';
import '../screens/payment_screen.dart';
import '../screens/order_success_screen.dart';
import '../screens/order_tracking_screen.dart';
import '../screens/order_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/notification_screen.dart';

// Import Admin Screens
import '../admin/admin_home.dart';
import '../admin/manage_users.dart';
import '../admin/manage_orders.dart';

// Import Feature-based Screens (Clean Architecture Folders)
import '../features/search/presentation/search_result_screen.dart';
import '../features/favorites/presentation/favorites_screen.dart';
import '../features/profile/presentation/about_kscos_screen.dart';
import '../features/profile/presentation/help_support_screen.dart';
import '../features/product/presentation/product_listing_screen.dart';
import '../features/orders/presentation/qr_pickup_screen.dart';
import '../features/payment/presentation/wallet_screen.dart';
import '../features/shops/presentation/shop_detail_screen.dart';
import '../features/profile/presentation/coupons_screen.dart';
import '../screens/ai_recommendation_screen.dart';

/// AppRoutes - Central repository for all route name constants in KSCOS.
/// Organized by modules for enterprise-level scalability.
class AppRoutes {
  AppRoutes._();

  // Authentication Module
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  // Student Primary Module
  static const String home = '/home';
  static const String search = '/search';
  static const String searchResult = '/search-result';
  static const String notifications = '/notifications';
  static const String favorites = '/favorites';

  // Campus Services / Shops
  static const String foodCourt = '/food-court';
  static const String juiceShop = '/juice-shop';
  static const String miniFoodCourt = '/mini-food-court';
  static const String stationery = '/stationery';
  static const String giftShop = '/gift-shop';
  static const String shopDetails = '/shop-details';

  // Product Module
  static const String productList = '/product-list';
  static const String productDetail = '/product-detail';

  // Order & Checkout Module
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String payment = '/payment';
  static const String orderSuccess = '/order-success';
  static const String orderTracking = '/order-tracking';
  static const String orderHistory = '/order-history';
  static const String qrPickup = '/qr-pickup';

  // User Profile & Settings
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String aboutKscos = '/about-kscos';
  static const String helpSupport = '/help-support';
  static const String rewards = '/rewards';
  static const String coupons = '/coupons';
  static const String campusWallet = '/campus-wallet';

  // AI & Advanced Features
  static const String aiAssistant = '/ai-assistant';
  static const String comingSoon = '/coming-soon';

  // Admin Module
  static const String adminLogin = '/admin-login';
  static const String adminDashboard = '/admin-dashboard';
  static const String studentManagement = '/admin/students';
  static const String shopManagement = '/admin/shops';
  static const String analytics = '/admin/analytics';
  static const String reports = '/admin/reports';

  // Shop Owner Module
  static const String ownerLogin = '/owner-login';
  static const String ownerDashboard = '/owner-dashboard';
  static const String kitchen = '/owner/kitchen';
  static const String inventory = '/owner/inventory';
  static const String sales = '/owner/sales';

  // Error Pages
  static const String error404 = '/404';
}

/// AppRouter - The core navigation engine for KSCOS.
/// Handles route mapping, custom transitions, and deep linking readiness.
class AppRouter {
  AppRouter._();

  /// Centralized Route Map for Static Routes
  /// Suitable for Navigator.pushNamed(...)
  static Map<String, WidgetBuilder> get routes => {
        // --- Authentication ---
        AppRoutes.splash: (context) => const SplashScreen(),
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.register: (context) => const RegisterScreen(),
        AppRoutes.forgotPassword: (context) => const ForgotPasswordScreen(),

        // --- Student Dashboard ---
        AppRoutes.home: (context) => const HomeScreen(),
        AppRoutes.search: (context) => const SearchScreen(),
        AppRoutes.searchResult: (context) => const SearchResultScreen(),
        AppRoutes.notifications: (context) => const NotificationScreen(),
        AppRoutes.favorites: (context) => const FavoritesScreen(),

        // --- Shop Selection ---
        AppRoutes.foodCourt: (context) => const ShopScreen(),
        AppRoutes.juiceShop: (context) => _buildComingSoon('Juice Shop'),
        AppRoutes.miniFoodCourt: (context) => _buildComingSoon('Mini Food Court'),
        AppRoutes.stationery: (context) => _buildComingSoon('Stationery'),
        AppRoutes.giftShop: (context) => _buildComingSoon('Gift Shop'),

        // --- Product Module ---
        AppRoutes.productList: (context) => const ProductListingScreen(),

        // --- Order & Checkout ---
        AppRoutes.cart: (context) => const CartScreen(),
        AppRoutes.checkout: (context) => const CheckoutScreen(),
        AppRoutes.payment: (context) => const PaymentScreen(),
        AppRoutes.orderSuccess: (context) => const OrderSuccessScreen(),
        AppRoutes.orderHistory: (context) => const OrderScreen(),
        AppRoutes.qrPickup: (context) => const QrPickupScreen(),

        // --- Profile & Account ---
        AppRoutes.profile: (context) => const ProfileScreen(),
        AppRoutes.settings: (context) => const SettingsScreen(),
        AppRoutes.aboutKscos: (context) => const AboutKscosScreen(),
        AppRoutes.helpSupport: (context) => const HelpSupportScreen(),
        AppRoutes.rewards: (context) => _buildComingSoon('Rewards System'),
        AppRoutes.coupons: (context) => const CouponsScreen(),
        AppRoutes.campusWallet: (context) => const WalletScreen(),

        // --- AI Features ---
        AppRoutes.aiAssistant: (context) => const AIRecommendationScreen(),
        AppRoutes.comingSoon: (context) => _buildComingSoon('Feature'),

        // --- Admin Console ---
        AppRoutes.adminLogin: (context) => _buildComingSoon('Admin Login'),
        AppRoutes.adminDashboard: (context) => const AdminHome(),
        AppRoutes.studentManagement: (context) => const ManageUsers(),
        AppRoutes.shopManagement: (context) => _buildComingSoon('Shop Management'),
        AppRoutes.analytics: (context) => _buildComingSoon('Analytics Dashboard'),
        AppRoutes.reports: (context) => _buildComingSoon('System Reports'),

        // --- Shop Owner ---
        AppRoutes.ownerLogin: (context) => _buildComingSoon('Owner Login'),
        AppRoutes.ownerDashboard: (context) => _buildComingSoon('Owner Dashboard'),
        AppRoutes.kitchen: (context) => const ManageOrders(),
        AppRoutes.inventory: (context) => _buildComingSoon('Inventory Management'),
        AppRoutes.sales: (context) => _buildComingSoon('Sales Insights'),
      };

  /// Dynamic Route Generator for handling Arguments and Custom Transitions
  /// Suitable for Navigator.onGenerateRoute configuration
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    // For handling route parameters via settings.arguments
    final args = settings.arguments;

    switch (settings.name) {
      // Products with dynamic arguments
      case AppRoutes.productDetail:
        if (args is FoodModel) {
          return _buildHeroRoute(FoodDetailsScreen(food: args), settings);
        }
        return _buildErrorRoute(settings);

      // Order Tracking with dynamic ID
      case AppRoutes.orderTracking:
        if (args is String) {
          return _buildSlideRoute(OrderTrackingScreen(orderId: args), settings);
        }
        return _buildSlideRoute(const OrderTrackingScreen(orderId: '0'), settings);

      case AppRoutes.shopDetails:
        if (args is Map<String, dynamic>) {
          return _buildSlideRoute(
            ShopDetailScreen(
              shopId: args['shopId'] ?? '',
              shopName: args['shopName'] ?? '',
              shopImage: args['shopImage'] ?? '',
            ),
            settings,
          );
        }
        return _buildErrorRoute(settings);

      // Handle standard routes from the map
      default:
        final builder = routes[settings.name];
        if (builder != null) {
          return MaterialPageRoute(
            builder: (context) => builder(context),
            settings: settings,
          );
        }
        return _buildUnknownRoute(settings);
    }
  }

  /// Default Route (Platform specific)
  static Route<dynamic> _buildDefaultRoute(Widget page, RouteSettings settings) {
    return MaterialPageRoute(
      builder: (context) => page,
      settings: settings,
    );
  }

  /// Premium Fade Transition
  static Route<dynamic> _buildFadeRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  /// Premium Slide Transition (Right to Left)
  static Route<dynamic> _buildSlideRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;
        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
      transitionDuration: const Duration(milliseconds: 400),
    );
  }

  /// Hero Compatible Route
  static Route<dynamic> _buildHeroRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 500),
    );
  }

  /// Placeholder for Coming Soon Screens
  static Widget _buildComingSoon(String featureName) {
    return _ComingSoonPage(featureName: featureName);
  }

  /// Unknown Route Handler
  static Route<dynamic> _buildUnknownRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (context) => const _UnknownRouteScreen(),
      settings: settings,
    );
  }

  /// Fallback Error Route
  static Route<dynamic> _buildErrorRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('Routing Error')),
        body: Center(child: Text('Invalid arguments for route: ${settings.name}')),
      ),
    );
  }
}

/// Internal Reusable Coming Soon Widget
class _ComingSoonPage extends StatelessWidget {
  final String featureName;

  const _ComingSoonPage({required this.featureName});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(featureName),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.auto_awesome,
                  size: 64,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Coming Soon',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                color: theme.colorScheme.surfaceContainerHighest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(
                    'The $featureName module is currently under development to provide you with the best smart campus experience.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ),
              const SizedBox(height: 48),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Go Back'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(200, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Internal Premium Unknown Route (404) Widget
class _UnknownRouteScreen extends StatelessWidget {
  const _UnknownRouteScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.explore_off_rounded,
                  size: 80,
                  color: theme.colorScheme.error,
                ),
              ),
              const SizedBox(height: 40),
              Text(
                '404',
                style: theme.textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: theme.colorScheme.error,
                  letterSpacing: -2,
                ),
              ),
              Text(
                'Page Not Found',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 0,
                color: theme.colorScheme.surfaceContainerHighest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      Text(
                        'Oops! It seems you\'ve wandered off the campus path.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'The requested page doesn\'t exist or you don\'t have permission to access it.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.splash,
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.home_rounded),
                  label: const Text('Return to Home Base'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'KIOT Smart Campus Ordering System',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// PRODUCTION ROUTING GUIDELINES & FUTURE EXTENSIONS
// =============================================================================
/*
  1. ROLE BASED ACCESS CONTROL (RBAC):
     Before returning a route in onGenerateRoute, check user roles:
     if (isGuest && isProtectedRoute) return loginRoute;

  2. ANALYTICS TRACKING:
     Add a NavigatorObserver to track route changes for business intelligence:
     navigatorObservers: [AnalyticsObserver()],

  3. DEEP LINKING:
     Handle deep links in onGenerateRoute by parsing Uri.
     case '/order-details/:id': parse id and return OrderDetails(id);

  4. GOROUTER MIGRATION:
     This structure is designed to be easily portable to go_router if
     complex nested routing or browser URL synchronization is required.

  5. PERFORMANCE:
     Use 'const' constructors for all screens to minimize widget rebuilds.
     The route map provides O(1) lookup for static pages.
*/
