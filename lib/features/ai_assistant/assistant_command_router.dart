import '../../shared/models/user_role.dart';

/// Supported deterministic commands. The assistant never treats unknown text as an action.
enum AssistantCommandKind {
  searchCatalog,
  addToCart,
  showCart,
  orderStatus,
  orderHistory,
  pickupStatus,
  openXerox,
  openWishlist,
  help,
  ownerDashboard,
  ownerPos,
  incomingOrders,
  inventory,
  analytics,
  ownerDelivery,
  ownerMutation,
  partnerAssignments,
  partnerMutation,
  adminDashboard,
  adminSummary,
  adminMutation,
  checkout,
  cancellation,
  unknown,
}

class AssistantCommandPlan {
  const AssistantCommandPlan({
    required this.kind,
    required this.response,
    this.route,
    this.requiresReview = false,
  });

  final AssistantCommandKind kind;
  final String response;
  final String? route;
  final bool requiresReview;
}

class AssistantCommandRouter {
  const AssistantCommandRouter();

  AssistantCommandPlan resolve(String input, UserRole role) {
    final text = _normalize(input);
    if (text.isEmpty) return _unknown(role);

    if (role == UserRole.student) return _resolveStudent(text);
    if (role == UserRole.shopOwner || role == UserRole.shopEmployee) {
      return _resolveOwner(text);
    }
    if (role == UserRole.deliveryPartner) return _resolvePartner(text);
    if (role == UserRole.admin) return _resolveAdmin(text);
    return _unknown(role);
  }

  AssistantCommandPlan _resolveStudent(String text) {
    if (_matches(text, ['cancel', 'ரத்து', 'cancel my order'])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.cancellation,
        route: '/orders',
        requiresReview: true,
        response: 'Order cancellation needs you to review the eligible order and confirm it in Orders.',
      );
    }
    if (_matches(text, ['checkout', 'place order', 'pay now', 'செக் அவுட்'])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.checkout,
        route: '/checkout',
        requiresReview: true,
        response: 'Review your cart and confirm checkout in the app. I will not place an order from speech alone.',
      );
    }
    if (_matches(text, [
      'track',
      'order status',
      'status of my order',
      'where is my order',
      'என் ஆர்டர்',
      'order enga',
    ])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.orderStatus,
        route: '/orders',
        response:
            'I will load only orders available to your signed-in account.',
      );
    }
    if (_matches(text, [
      'order history',
      'past orders',
      'my orders',
      'orders',
    ])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.orderHistory,
        route: '/orders',
        response: 'Opening your order history.',
      );
    }
    if (_matches(text, [
      'pickup',
      'ready for pickup',
      'pickup ready',
      'எடுக்க',
    ])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.pickupStatus,
        route: '/orders',
        response: 'I will check pickup readiness from your own current orders.',
      );
    }
    if (text == 'cart' ||
        _matches(text, ['show cart', 'open cart', 'basket', 'கார்ட்'])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.showCart,
        route: '/student',
        response: 'Here is the cart saved on this device.',
      );
    }
    if (_matches(text, ['wishlist', 'saved items', 'favorites', 'விருப்ப'])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.openWishlist,
        route: '/wishlist',
        response: 'Opening your saved items.',
      );
    }
    if (_matches(text, [
      'xerox',
      'print',
      'printing',
      'photocopy',
      'ஜெராக்ஸ்',
    ])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.openXerox,
        route: '/xerox-wizard',
        response: 'Opening Xerox services. Review the job and price before submitting.',
      );
    }
    if (_matches(text, ['help', 'support', 'how does this work', 'உதவி'])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.help,
        route: '/about',
        response: 'Opening KSCOS help and service information.',
      );
    }
    if (_matches(text, [
      'add ',
      'add to cart',
      'cart la podu',
      'cart ku add',
    ])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.addToCart,
        route: '/student',
        response: 'I will search the current catalog. Choose an exact available item to add; speech alone will not change your cart.',
      );
    }
    if (_matches(text, [
      'shop',
      'shops',
      'browse',
      'menu',
      'food',
      'product',
      'item',
      'price',
      'available',
      'search',
      'saapadu',
      'sapadu',
      'vila',
      'evlo',
      'shop enga',
      'கடை',
      'விலை',
    ])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.searchCatalog,
        route: '/student',
        response: 'I will search the current shop catalog. Prices and availability are shown only when the server catalog is reachable.',
      );
    }
    return _unknown(UserRole.student);
  }

  AssistantCommandPlan _resolveOwner(String text) {
    if (_matches(text, [
      'cancel order',
      'reassign delivery',
      'adjust stock',
      'change price',
      'mark ready',
      'accept order',
    ])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.ownerMutation,
        route: '/owner',
        requiresReview: true,
        response: 'This changes an order, delivery or shop inventory. Review the exact record and confirm the change on the owner screen.',
      );
    }
    if (_matches(text, ['delivery', 'courier', 'handoff'])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.ownerDelivery,
        route: '/owner',
        response: 'Opening your shop dashboard to review delivery assignments.',
      );
    }
    if (_matches(text, ['pos', 'billing', 'counter sale', 'point of sale'])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.ownerPos,
        route: '/pos',
        response: 'Opening shop-scoped POS.',
      );
    }
    if (_matches(text, ['inventory', 'stock', 'low stock', 'availability'])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.inventory,
        route: '/owner',
        response: 'Opening inventory for your assigned shop.',
      );
    }
    if (_matches(text, ['analytics', 'revenue', 'sales', 'summary'])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.analytics,
        route: '/owner',
        response: 'Opening shop analytics from the owner dashboard.',
      );
    }
    if (_matches(text, ['incoming', 'orders', 'order queue', 'new order'])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.incomingOrders,
        route: '/owner',
        response: 'Opening incoming orders for your assigned shop.',
      );
    }
    return const AssistantCommandPlan(
      kind: AssistantCommandKind.ownerDashboard,
      route: '/owner',
      response: 'Opening your assigned shop dashboard.',
    );
  }

  AssistantCommandPlan _resolvePartner(String text) {
    if (_matches(text, [
      'accept',
      'decline',
      'reject',
      'picked up',
      'delivered',
      'complete',
    ])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.partnerMutation,
        route: '/delivery',
        requiresReview: true,
        response: 'Review the active delivery and confirm its supported action on the delivery screen.',
      );
    }
    return const AssistantCommandPlan(
      kind: AssistantCommandKind.partnerAssignments,
      route: '/delivery',
      response: 'Opening delivery assignments available to your signed-in partner account.',
    );
  }

  AssistantCommandPlan _resolveAdmin(String text) {
    if (_matches(text, [
      'deactivate shop',
      'activate shop',
      'change role',
      'disable account',
      'create coupon',
    ])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.adminMutation,
        route: '/admin',
        requiresReview: true,
        response: 'This changes campus operations. Review the exact target and confirm the action in the administrator dashboard.',
      );
    }
    if (_matches(text, ['summary', 'operations', 'metrics', 'shops'])) {
      return const AssistantCommandPlan(
        kind: AssistantCommandKind.adminSummary,
        route: '/admin',
        response:
            'Opening operational summaries available to your admin account.',
      );
    }
    return const AssistantCommandPlan(
      kind: AssistantCommandKind.adminDashboard,
      route: '/admin',
      response: 'Opening the administrator dashboard.',
    );
  }

  AssistantCommandPlan _unknown(UserRole role) => AssistantCommandPlan(
    kind: AssistantCommandKind.unknown,
    response:
        'I did not recognize that ${role.displayName.toLowerCase()} command. You can type a request or choose a suggested action.',
  );

  static bool _matches(String text, List<String> phrases) =>
      phrases.any(text.contains);

  static String _normalize(String input) =>
      input.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}
