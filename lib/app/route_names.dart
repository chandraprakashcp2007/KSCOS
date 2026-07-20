final class RouteNames {
  RouteNames._();

  // Core
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String otpVerification = '/otp-verification';
  static const String home = '/home';
  static const String search = '/search';
  static const String searchResults = '/search-results';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String settings = '/settings';
  static const String aboutKSCOS = '/about-kscos';

  // Campus Services
  static const String foodCourt = '/food-court';
  static const String juiceShop = '/juice-shop';
  static const String stationery = '/stationery';
  static const String giftShop = '/gift-shop';

  // Products
  static const String products = '/products';
  static const String productDetails = '/product-details';
  static const String favorites = '/favorites';
  static const String wishlist = '/wishlist';
  static const String categories = '/categories';

  // Cart
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String payment = '/payment';
  static const String paymentSuccess = '/payment-success';
  static const String paymentFailed = '/payment-failed';
  static const String orderSuccess = '/order-success';

  // Orders
  static const String orders = '/orders';
  static const String orderDetails = '/order-details';
  static const String liveTracking = '/live-tracking';
  static const String qrPickup = '/qr-pickup';
  static const String orderHistory = '/order-history';

  // Wallet
  static const String wallet = '/wallet';
  static const String rewards = '/rewards';
  static const String coupons = '/coupons';
  static const String transactions = '/transactions';

  // Shop Owner
  static const String shopOwnerLogin = '/shop-owner-login';
  static const String shopOwnerDashboard = '/shop-owner-dashboard';
  static const String shopManagement = '/shop-management';
  static const String inventory = '/inventory';
  static const String menuManagement = '/menu-management';
  static const String productManagement = '/product-management';
  static const String kitchen = '/kitchen';
  static const String salesAnalytics = '/sales-analytics';
  static const String customerReviews = '/customer-reviews';

  // Admin
  static const String adminLogin = '/admin-login';
  static const String adminDashboard = '/admin-dashboard';
  static const String userManagement = '/user-management';
  static const String shopManagementAdmin = '/shop-management-admin';
  static const String productManagementAdmin = '/product-management-admin';
  static const String orderManagement = '/order-management';
  static const String paymentManagement = '/payment-management';
  static const String analytics = '/analytics';
  static const String reports = '/reports';
  static const String security = '/security';

  // AI
  static const String aiAssistant = '/ai-assistant';
  static const String aiRecommendations = '/ai-recommendations';
  static const String smartSuggestions = '/smart-suggestions';

  // Developer
  static const String developer = '/developer';
  static const String licenses = '/licenses';
  static const String privacyPolicy = '/privacy-policy';
  static const String termsAndConditions = '/terms-and-conditions';

  /// Returns every registered route.
  static List<String> get allRoutes => [
        splash,
        onboarding,
        login,
        register,
        forgotPassword,
        otpVerification,
        home,
        search,
        searchResults,
        notifications,
        profile,
        editProfile,
        settings,
        aboutKSCOS,
        foodCourt,
        juiceShop,
        stationery,
        giftShop,
        products,
        productDetails,
        favorites,
        wishlist,
        categories,
        cart,
        checkout,
        payment,
        paymentSuccess,
        paymentFailed,
        orderSuccess,
        orders,
        orderDetails,
        liveTracking,
        qrPickup,
        orderHistory,
        wallet,
        rewards,
        coupons,
        transactions,
        shopOwnerLogin,
        shopOwnerDashboard,
        shopManagement,
        inventory,
        menuManagement,
        productManagement,
        kitchen,
        salesAnalytics,
        customerReviews,
        adminLogin,
        adminDashboard,
        userManagement,
        shopManagementAdmin,
        productManagementAdmin,
        orderManagement,
        paymentManagement,
        analytics,
        reports,
        security,
        aiAssistant,
        aiRecommendations,
        smartSuggestions,
        developer,
        licenses,
        privacyPolicy,
        termsAndConditions,
      ];

  /// Returns true if route exists.
  static bool isValidRoute(String route) => allRoutes.contains(route);
}
