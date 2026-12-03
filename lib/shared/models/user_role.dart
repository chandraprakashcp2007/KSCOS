/// Available User Roles in KSCOS Campus Super App
enum UserRole { student, shopOwner, shopEmployee, deliveryPartner, admin }

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.student:
        return 'Student';
      case UserRole.shopOwner:
        return 'Shop Owner';
      case UserRole.shopEmployee:
        return 'Shop Employee';
      case UserRole.deliveryPartner:
        return 'Delivery Partner';
      case UserRole.admin:
        return 'Administrator';
    }
  }

  String get routePath {
    switch (this) {
      case UserRole.student:
        return '/student';
      case UserRole.shopOwner:
        return '/owner';
      case UserRole.shopEmployee:
        return '/employee';
      case UserRole.deliveryPartner:
        return '/delivery';
      case UserRole.admin:
        return '/admin';
    }
  }

  String get loginRoutePath {
    switch (this) {
      case UserRole.student:
        return '/login/student';
      case UserRole.shopOwner:
        return '/login/owner';
      case UserRole.shopEmployee:
        return '/login/employee';
      case UserRole.deliveryPartner:
        return '/login/delivery';
      case UserRole.admin:
        return '/login/admin';
    }
  }
}
