/// AppStrings - Centralized string registry for the KSCOS application.
/// 
/// This class contains all user-facing text used throughout the app, organized
/// by feature and context for easy localization and maintenance.
final class AppStrings {
  AppStrings._();

  // ====================================================
  // CORE & APP INFO
  // ====================================================
  
  static const String appName = 'KSCOS';
  static const String appFullName = 'KIOT Smart Campus Ordering System';
  static const String appVersion = '1.0.0';
  static const String developerName = 'KSCOS Developer Team';

  // ====================================================
  // AUTHENTICATION
  // ====================================================

  static const String loginTitle = 'Welcome Back';
  static const String loginSubtitle = 'Sign in to access campus services';
  static const String emailLabel = 'Email Address';
  static const String passwordLabel = 'Password';
  static const String forgotPassword = 'Forgot Password?';
  static const String loginButton = 'Login';
  static const String registerPrompt = "Don't have an account? ";
  static const String registerAction = 'Register';
  
  static const String registerTitle = 'Join KSCOS';
  static const String registerSubtitle = 'Create an account to start ordering';
  static const String nameLabel = 'Full Name';
  static const String registerButton = 'Create Account';
  
  static const String otpTitle = 'Verify Account';
  static const String otpSubtitle = 'Enter the code sent to your email';
  static const String verifyButton = 'Verify';

  // ====================================================
  // HOME & NAVIGATION
  // ====================================================

  static const String navHome = 'Home';
  static const String navSearch = 'Search';
  static const String navOrders = 'Orders';
  static const String navProfile = 'Profile';

  static const String welcomeBack = 'Hello, ';
  static const String homeExploreTitle = 'Explore Campus Services';
  static const String searchHint = 'Search for food, stationery, or gifts...';

  // ====================================================
  // CAMPUS SERVICES
  // ====================================================

  static const String serviceFoodCourt = 'Food Court';
  static const String serviceJuiceShop = 'Juice Shop';
  static const String serviceStationery = 'Stationery';
  static const String serviceGiftShop = 'Gift Shop';

  // ====================================================
  // PRODUCTS & CART
  // ====================================================

  static const String categories = 'Categories';
  static const String popularItems = 'Popular Items';
  static const String addToCart = 'Add to Cart';
  static const String checkout = 'Checkout';
  static const String myCart = 'My Cart';
  static const String emptyCartTitle = 'Your cart is empty';
  static const String emptyCartSubtitle = 'Add some delicious items to get started!';

  // ====================================================
  // ORDERS & PAYMENTS
  // ====================================================

  static const String orderHistory = 'Order History';
  static const String orderStatus = 'Order Status';
  static const String orderDetails = 'Order Details';
  static const String trackOrder = 'Track Order';
  
  static const String paymentMethod = 'Payment Method';
  static const String payNow = 'Pay Now';
  static const String campusWallet = 'Campus Wallet';
  static const String insufficientBalance = 'Insufficient balance in wallet';

  // ====================================================
  // PROFILE & SETTINGS
  // ====================================================

  static const String editProfile = 'Edit Profile';
  static const String settings = 'Settings';
  static const String notifications = 'Notifications';
  static const String helpSupport = 'Help & Support';
  static const String logout = 'Logout';
  static const String logoutConfirm = 'Are you sure you want to logout?';

  // ====================================================
  // MESSAGES & ERRORS
  // ====================================================

  static const String errorGeneric = 'Something went wrong. Please try again.';
  static const String errorNetwork = 'Network error. Check your connection.';
  static const String errorAuthFailed = 'Invalid email or password.';
  
  static const String successOrder = 'Order placed successfully!';
  static const String successProfileUpdate = 'Profile updated successfully!';

  // ====================================================
  // AI & ASSISTANT
  // ====================================================

  static const String aiAssistantTitle = 'Campus AI';
  static const String aiGreeting = 'How can I help you today?';
  static const String aiSmartSuggestion = 'Based on your favorites...';

  // ====================================================
  // UTILITIES
  // ====================================================

  /// Returns a personalized greeting based on the current time of day.
  static String getTimeBasedGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }
}
