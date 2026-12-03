import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../services/supabase_auth_service.dart';
import '../services/app_preferences_service.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/home/student_home_screen.dart';
import '../../features/shop/shop_detail_screen.dart';
import '../../features/xerox/xerox_wizard_screen.dart';
import '../../features/xerox/xerox_job_screens.dart';
import '../../features/cart/checkout_screen.dart';
import '../../features/orders/order_tracking_screen.dart';
import '../../features/auth/role_selection_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/create_account_screen.dart';
import '../../features/auth/email_verification_pending_screen.dart';
import '../../features/auth/password_recovery_screen.dart';
import '../../features/account/profile_screen.dart';
import '../../features/account/settings_screen.dart';
import '../../features/account/about_screen.dart';
import '../../features/owner/owner_dashboard_screen.dart';
import '../../features/pos/pos_screen.dart';
import '../../features/delivery/delivery_screen.dart';
import '../../features/admin/admin_dashboard_screen.dart';
import '../../features/admin/admin_identity_management_screen.dart';
import '../../features/ai_assistant/ai_assistant_screen.dart';
import '../../features/ai_assistant/kscos_story_screen.dart';
import '../../features/notifications/notification_center_screen.dart';
import '../../features/wishlist/wishlist_screen.dart';
import '../../features/orders/reorder_workflow.dart';
import '../../shared/models/user_role.dart';

/// App Route Names & Constants
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String studentHome = '/student';
  static const String shopDetail = '/shop/:shopId';
  static const String xeroxWizard = '/xerox-wizard';
  static const String xeroxJobs = '/xerox-jobs';
  static const String ownerXeroxQueue = '/owner/xerox';
  static const String checkout = '/checkout';
  static const String orderTracking = '/orders';
  static const String orderDetails = '/orders/detail/:orderId';
  static const String reorderReview = '/orders/reorder-review';
  static const String roleSelection = '/roles';
  static const String ownerDashboard = '/owner';
  static const String posBilling = '/pos';
  static const String deliveryHome = '/delivery';
  static const String adminDashboard = '/admin';
  static const String adminIdentityManagement = '/admin/accounts';
  static const String aiAssistant = '/ai-assistant';
  static const String aiAssistantStory = '/ai-assistant/story';
  static const String createAccount = '/create-account';
  static const String emailVerified = '/auth-verified';
  static const String emailVerificationPending = '/auth-pending';
  static const String passwordRecovery = '/reset-password';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String about = '/about';
  static const String notifications = '/notifications';
  static const String wishlist = '/wishlist';

  // Role-Specific Login Routes
  static const String loginStudent = '/login/student';
  static const String loginOwner = '/login/owner';
  static const String loginEmployee = '/login/employee';
  static const String loginDelivery = '/login/delivery';
  static const String loginAdmin = '/login/admin';

  static String shopDetailPath(String shopId) => '/shop/$shopId';
  static String orderDetailsPath(String orderId) =>
      '/orders/detail/${Uri.encodeComponent(orderId)}';
  static String xeroxJobPath(String jobId) =>
      '/xerox-jobs/${Uri.encodeComponent(jobId)}';
}

/// Global GoRouter Provider with role-based routing & custom page transitions
final appRouterProvider = Provider<GoRouter>((ref) {
  final authService = ref.read(supabaseAuthServiceProvider)
    ..attachAuthListener();
  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: authService,
    redirect: (context, state) => _authorizeRoute(ref, state.matchedLocation),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => SplashScreen(
          onAnimationComplete: () {
            final hasCompletedOnboarding = ref
                .read(appPreferencesServiceProvider)
                .hasCompletedOnboarding;
            if (hasCompletedOnboarding) {
              context.go(AppRoutes.studentHome);
            } else {
              context.go(AppRoutes.onboarding);
            }
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const OnboardingScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.studentHome,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const StudentHomeScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.shopDetail,
        pageBuilder: (context, state) {
          final shopId =
              state.pathParameters['shopId'] ?? 'shop_main_food_court';
          return CustomTransitionPage(
            key: state.pageKey,
            child: ShopDetailScreen(shopId: shopId),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position:
                        Tween<Offset>(
                          begin: const Offset(1, 0),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          ),
                        ),
                    child: child,
                  );
                },
          );
        },
      ),
      GoRoute(
        path: AppRoutes.xeroxJobs,
        builder: (context, state) => const XeroxJobHistoryScreen(),
      ),
      GoRoute(
        path: '/xerox-jobs/:jobId',
        builder: (context, state) =>
            XeroxJobHistoryScreen(focusJobId: state.pathParameters['jobId']),
      ),
      GoRoute(
        path: AppRoutes.reorderReview,
        builder: (context, state) {
          final plan = state.extra;
          if (plan is! ReorderReviewPlan) {
            return const Scaffold(
              body: Center(
                child: Text(
                  'Reorder review is unavailable. Start again from an order.',
                ),
              ),
            );
          }
          return ReorderReviewScreen(plan: plan);
        },
      ),
      GoRoute(
        path: AppRoutes.ownerXeroxQueue,
        builder: (context, state) {
          final shopId =
              ref
                  .read(supabaseAuthServiceProvider)
                  .currentSession
                  .assignedShopId ??
              '';
          return XeroxOwnerQueueScreen(shopId: shopId);
        },
      ),
      GoRoute(
        path: AppRoutes.xeroxWizard,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const XeroxWizardScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(0, 1),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const CheckoutScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(1, 0),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.orderDetails,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: OrderTrackingScreen(orderId: state.pathParameters['orderId']),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
      GoRoute(
        path: AppRoutes.orderTracking,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const OrderTrackingScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.roleSelection,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const RoleSelectionScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            );
          },
        ),
      ),

      // 5 Role-Specific Authentication Login Routes
      GoRoute(
        path: AppRoutes.loginStudent,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const RoleLoginScreen(targetRole: UserRole.student),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.loginOwner,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const RoleLoginScreen(targetRole: UserRole.shopOwner),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.loginEmployee,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const RoleLoginScreen(targetRole: UserRole.shopEmployee),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.loginDelivery,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const RoleLoginScreen(targetRole: UserRole.deliveryPartner),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.loginAdmin,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const RoleLoginScreen(targetRole: UserRole.admin),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            );
          },
        ),
      ),

      GoRoute(
        path: AppRoutes.ownerDashboard,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const OwnerDashboardScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.posBilling,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const PosBillingScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(1, 0),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.deliveryHome,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const DeliveryScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.adminDashboard,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const AdminDashboardScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.adminIdentityManagement,
        builder: (context, state) => const AdminIdentityManagementScreen(),
      ),
      GoRoute(
        path: AppRoutes.createAccount,
        builder: (context, state) => const CreateAccountScreen(),
      ),
      GoRoute(
        path: AppRoutes.emailVerificationPending,
        builder: (context, state) => EmailVerificationPendingScreen(
          email: state.extra is String ? state.extra! as String : '',
        ),
      ),
      GoRoute(
        path: AppRoutes.emailVerified,
        builder: (context, state) => const EmailVerificationReturnScreen(),
      ),
      GoRoute(
        path: AppRoutes.passwordRecovery,
        builder: (context, state) => const PasswordRecoveryScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.about,
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationCenterScreen(),
      ),
      GoRoute(
        path: AppRoutes.wishlist,
        builder: (context, state) => const WishlistScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiAssistantStory,
        builder: (context, state) => const KscosStoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiAssistant,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const AiAssistantScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(0, 1),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
              child: child,
            );
          },
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

Future<String?> _authorizeRoute(Ref ref, String location) async {
  if (location.startsWith('/login/') ||
      location == AppRoutes.roleSelection ||
      location == AppRoutes.onboarding ||
      location == AppRoutes.splash ||
      location == AppRoutes.createAccount ||
      location == AppRoutes.emailVerified ||
      location == AppRoutes.emailVerificationPending ||
      location == AppRoutes.passwordRecovery) {
    return null;
  }

  final requiredRoles = switch (location) {
    '/student' ||
    '/checkout' ||
    '/orders' ||
    '/notifications' ||
    '/wishlist' ||
    '/xerox-wizard' ||
    '/xerox-jobs' ||
    '/orders/reorder-review' => const {UserRole.student},
    '/ai-assistant' || '/ai-assistant/story' => const {
      UserRole.student,
      UserRole.shopOwner,
      UserRole.shopEmployee,
      UserRole.deliveryPartner,
      UserRole.admin,
    },
    _
        when location.startsWith('/orders/detail/') ||
            location.startsWith('/xerox-jobs/') =>
      const {UserRole.student},
    '/owner' ||
    '/pos' ||
    '/owner/xerox' => const {UserRole.shopOwner, UserRole.shopEmployee},
    '/delivery' => const {UserRole.deliveryPartner},
    '/admin' || '/admin/accounts' => const {UserRole.admin},
    '/profile' || '/settings' || '/about' => const {
      UserRole.student,
      UserRole.shopOwner,
      UserRole.shopEmployee,
      UserRole.deliveryPartner,
      UserRole.admin,
    },
    _ when location.startsWith('/shop/') => const {UserRole.student},
    _ => const <UserRole>{},
  };
  if (requiredRoles.isEmpty) return null;

  final requestedRole = requiredRoles.first;
  final loginRoute = requestedRole.loginRoutePath;
  try {
    final session = await ref
        .read(supabaseAuthServiceProvider)
        .restoreSession();
    final role = session?.role;
    if (role == null) return loginRoute;
    if (requiredRoles.contains(role)) return null;

    return switch (role) {
      UserRole.student => AppRoutes.studentHome,
      UserRole.shopOwner || UserRole.shopEmployee => AppRoutes.ownerDashboard,
      UserRole.deliveryPartner => AppRoutes.deliveryHome,
      UserRole.admin => AppRoutes.adminDashboard,
    };
  } catch (_) {
    return loginRoute;
  }
}
