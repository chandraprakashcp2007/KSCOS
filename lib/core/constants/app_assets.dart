/// AppAssets - Centralized asset registry for the KSCOS application.
/// 
/// This class provides constant paths to all images, icons, animations (Lottie/Rive),
/// and other static assets used in the application.
final class AppAssets {
  AppAssets._();

  // ====================================================
  // BASE PATHS
  // ====================================================
  
  static const String _basePath = 'assets';
  static const String _imagePath = '$_basePath/images';
  static const String _iconPath = '$_basePath/icons';
  static const String _lottiePath = '$_basePath/lottie';
  static const String _rivePath = '$_basePath/rive';
  static const String _logoPath = '$_basePath/logos';

  // ====================================================
  // LOGOS
  // ====================================================

  static const String logoMain = '$_logoPath/app_logo.png';
  static const String logoText = '$_logoPath/app_logo_text.png';
  static const String logoWhite = '$_logoPath/app_logo_white.png';

  // ====================================================
  // AUTHENTICATION
  // ====================================================

  static const String authBackground = '$_imagePath/auth_bg.jpg';
  static const String loginIllustration = '$_imagePath/login_illus.svg';
  static const String registerIllustration = '$_imagePath/register_illus.svg';

  // ====================================================
  // ONBOARDING
  // ====================================================

  static const String onboarding1 = '$_imagePath/onboarding_1.png';
  static const String onboarding2 = '$_imagePath/onboarding_2.png';
  static const String onboarding3 = '$_imagePath/onboarding_3.png';

  // ====================================================
  // PLACEHOLDERS & EMPTY STATES
  // ====================================================

  static const String placeholderProduct = '$_imagePath/placeholder_product.png';
  static const String placeholderUser = '$_imagePath/placeholder_user.png';
  static const String emptyCart = '$_imagePath/empty_cart.svg';
  static const String emptyOrders = '$_imagePath/empty_orders.svg';
  static const String errorIllustration = '$_imagePath/error_illus.svg';

  // ====================================================
  // CATEGORIES
  // ====================================================

  static const String catFood = '$_imagePath/cat_food.png';
  static const String catJuice = '$_imagePath/cat_juice.png';
  static const String catStationery = '$_imagePath/cat_stationery.png';
  static const String catGift = '$_imagePath/cat_gift.png';

  // ====================================================
  // ANIMATIONS (Lottie/Rive)
  // ====================================================

  static const String animLoading = '$_lottiePath/loading.json';
  static const String animSuccess = '$_lottiePath/success_check.json';
  static const String animError = '$_lottiePath/error_cross.json';
  static const String animSplash = '$_lottiePath/splash_anim.json';
  static const String animAI = '$_rivePath/ai_assistant.riv';

  // ====================================================
  // CAMPUS / BACKGROUNDS
  // ====================================================

  static const String campusMap = '$_imagePath/campus_map.png';
  static const String backgroundPattern = '$_imagePath/pattern_bg.png';

  // ====================================================
  // SOCIAL ICONS
  // ====================================================

  static const String iconGoogle = '$_iconPath/google.svg';
  static const String iconApple = '$_iconPath/apple.svg';
  static const String iconFacebook = '$_iconPath/facebook.svg';
}

// ====================================================
// EXTENSIONS
// ====================================================

extension AssetExtensions on String {
  /// Prepends the correct asset path if not already present.
  /// (Useful if dynamic asset names are used).
  String toAssetPath() {
    if (startsWith('assets/')) return this;
    return 'assets/$this';
  }
}
