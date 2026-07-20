import 'package:flutter/material.dart';

/// AppIcons - Centralized icon registry for the KSCOS application.
/// 
/// This class provides a semantic mapping to Material Icons and custom icons,
/// ensuring consistency in iconography across the entire design system.
final class AppIcons {
  AppIcons._();

  // ====================================================
  // NAVIGATION
  // ====================================================
  
  static const IconData home = Icons.home_rounded;
  static const IconData search = Icons.search_rounded;
  static const IconData orders = Icons.receipt_long_rounded;
  static const IconData profile = Icons.person_rounded;
  static const IconData back = Icons.arrow_back_ios_new_rounded;
  static const IconData close = Icons.close_rounded;
  static const IconData menu = Icons.menu_rounded;
  static const IconData notifications = Icons.notifications_rounded;
  static const IconData more = Icons.more_vert_rounded;

  // ====================================================
  // AUTHENTICATION
  // ====================================================

  static const IconData email = Icons.email_outlined;
  static const IconData password = Icons.lock_outline_rounded;
  static const IconData visibilityOn = Icons.visibility_rounded;
  static const IconData visibilityOff = Icons.visibility_off_rounded;
  static const IconData login = Icons.login_rounded;
  static const IconData logout = Icons.logout_rounded;

  // ====================================================
  // SERVICES & CATEGORIES
  // ====================================================

  static const IconData foodCourt = Icons.restaurant_rounded;
  static const IconData juiceShop = Icons.local_drink_rounded;
  static const IconData stationery = Icons.menu_book_rounded;
  static const IconData giftShop = Icons.card_giftcard_rounded;

  // ====================================================
  // ACTIONS
  // ====================================================

  static const IconData add = Icons.add_rounded;
  static const IconData remove = Icons.remove_rounded;
  static const IconData delete = Icons.delete_outline_rounded;
  static const IconData edit = Icons.edit_rounded;
  static const IconData favorite = Icons.favorite_rounded;
  static const IconData favoriteBorder = Icons.favorite_border_rounded;
  static const IconData share = Icons.share_rounded;
  static const IconData filter = Icons.tune_rounded;
  static const IconData sort = Icons.sort_rounded;

  // ====================================================
  // STATUS & FEEDBACK
  // ====================================================

  static const IconData success = Icons.check_circle_rounded;
  static const IconData error = Icons.error_rounded;
  static const IconData info = Icons.info_rounded;
  static const IconData warning = Icons.warning_rounded;
  static const IconData star = Icons.star_rounded;
  static const IconData starHalf = Icons.star_half_rounded;
  static const IconData starOutline = Icons.star_outline_rounded;

  // ====================================================
  // COMMERCE
  // ====================================================

  static const IconData cart = Icons.shopping_cart_rounded;
  static const IconData checkout = Icons.payment_rounded;
  static const IconData wallet = Icons.account_balance_wallet_rounded;
  static const IconData promo = Icons.confirmation_number_rounded;
  static const IconData location = Icons.location_on_rounded;
  static const IconData qrCode = Icons.qr_code_scanner_rounded;

  // ====================================================
  // SETTINGS & MISC
  // ====================================================

  static const IconData settings = Icons.settings_rounded;
  static const IconData help = Icons.help_outline_rounded;
  static const IconData about = Icons.info_outline_rounded;
  static const IconData darkTheme = Icons.dark_mode_rounded;
  static const IconData lightTheme = Icons.light_mode_rounded;
  static const IconData language = Icons.language_rounded;
  static const IconData aiAssistant = Icons.auto_awesome_rounded;

  // ====================================================
  // ROLE SPECIFIC
  // ====================================================

  static const IconData admin = Icons.admin_panel_settings_rounded;
  static const IconData shopOwner = Icons.storefront_rounded;
  static const IconData user = Icons.person_outline_rounded;
}
