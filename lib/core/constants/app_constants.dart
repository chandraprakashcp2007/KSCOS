/// AppConstants - The single source of truth for global configuration in KSCOS.
/// 
/// This class defines application metadata, storage keys, validation rules,
/// and other non-ui constants used across different layers of the system.
final class AppConstants {
  AppConstants._();

  // ====================================================
  // APPLICATION INFO
  // ====================================================
  
  static const String appName = 'KSCOS';
  static const String packageName = 'com.kiot.kscos';
  static const String contactEmail = 'support@kiot.edu';
  static const String websiteUrl = 'https://kscos.kiot.edu';

  // ====================================================
  // STORAGE KEYS (SharedPrefs / Secure Storage)
  // ====================================================

  static const String keyAuthToken = 'auth_token';
  static const String keyUserRole = 'user_role';
  static const String keyIsFirstTime = 'is_first_time';
  static const String keyThemeMode = 'theme_mode';
  static const String keyLanguage = 'language_code';
  static const String keyUserData = 'user_data';

  // ====================================================
  // FIREBASE COLLECTIONS
  // ====================================================

  static const String colUsers = 'users';
  static const String colShops = 'shops';
  static const String colProducts = 'products';
  static const String colOrders = 'orders';
  static const String colCategories = 'categories';
  static const String colNotifications = 'notifications';

  // ====================================================
  // VALIDATION RULES
  // ====================================================

  static const int minPasswordLength = 8;
  static const int maxNameLength = 50;
  static const int maxProductDescriptionLength = 500;
  
  static final RegExp emailRegex = RegExp(
    r'^(([^<>()[\]\\.,;:\s@"]+(\.[^<>()[\]\\.,;:\s@"]+)*)|(".+"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$',
  );

  // ====================================================
  // PAGINATION & LIMITS
  // ====================================================

  static const int defaultPageSize = 20;
  static const int maxImageUploadSize = 5 * 1024 * 1024; // 5MB

  // ====================================================
  // ENUMS (Represented as Constants/Static values)
  // ====================================================

  static const List<String> userRoles = ['student', 'shop_owner', 'admin'];
  static const List<String> orderStatuses = [
    'pending',
    'accepted',
    'preparing',
    'ready',
    'completed',
    'cancelled'
  ];
}

// ====================================================
// ENUMS
// ====================================================

enum UserRole { student, shopOwner, admin }

enum OrderStatus { pending, accepted, preparing, ready, completed, cancelled }

enum PaymentStatus { pending, success, failed, refunded }
