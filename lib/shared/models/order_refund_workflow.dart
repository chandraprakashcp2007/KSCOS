import 'order.dart';
import 'user_role.dart';

class RefundDecision {
  final bool allowed;
  final String reason;

  const RefundDecision._(this.allowed, this.reason);

  const RefundDecision.allow() : this._(true, 'Refund action is eligible.');
  const RefundDecision.deny(String reason) : this._(false, reason);
}

/// UI guard only. The server must repeat every ownership and state check.
class OrderRefundWorkflow {
  const OrderRefundWorkflow._();

  static RefundDecision canRequest({
    required Order order,
    required String actorId,
    required UserRole actorRole,
    required double requestedAmount,
  }) {
    if (actorRole != UserRole.student ||
        actorId.isEmpty ||
        actorId != order.studentId) {
      return const RefundDecision.deny(
        'Only the signed-in owner of this order may request a refund.',
      );
    }
    if (order.paymentStatus != 'paid') {
      return const RefundDecision.deny(
        'A refund can only be requested for a confirmed payment.',
      );
    }
    if (order.status != OrderStatus.completed &&
        order.status != OrderStatus.cancelled) {
      return const RefundDecision.deny(
        'This order has not reached a refundable state.',
      );
    }
    if (order.refundStatus != RefundStatus.notApplicable) {
      return const RefundDecision.deny(
        'A refund request already exists for this order.',
      );
    }
    if (!requestedAmount.isFinite ||
        requestedAmount <= 0 ||
        requestedAmount > order.totalAmount ||
        order.totalAmount <= 0) {
      return const RefundDecision.deny(
        'The requested refund amount is invalid.',
      );
    }
    return const RefundDecision.allow();
  }

  static RefundDecision canResolve({
    required Order order,
    required String actorId,
    required UserRole actorRole,
    required String? assignedShopId,
    required RefundStatus nextStatus,
    required double amount,
    bool cashRefundHandedBack = false,
    bool paymentProviderConfirmed = false,
  }) {
    if (actorId.isEmpty) {
      return const RefundDecision.deny('Sign in before resolving a refund.');
    }
    final authorized =
        actorRole == UserRole.admin ||
        ((actorRole == UserRole.shopOwner ||
                actorRole == UserRole.shopEmployee) &&
            assignedShopId == order.shopId);
    if (!authorized) {
      return const RefundDecision.deny(
        'This account cannot manage refunds for this shop.',
      );
    }
    if (order.refundStatus != RefundStatus.pending &&
        order.refundStatus != RefundStatus.failed) {
      return const RefundDecision.deny(
        'There is no pending refund to resolve.',
      );
    }
    if (!amount.isFinite || amount <= 0 || amount > order.totalAmount) {
      return const RefundDecision.deny('The refund amount is invalid.');
    }
    if (nextStatus == RefundStatus.processed) {
      if (order.paymentMethod == 'online' && !paymentProviderConfirmed) {
        return const RefundDecision.deny(
          'Online refunds require provider confirmation.',
        );
      }
      if (order.paymentMethod != 'online' && !cashRefundHandedBack) {
        return const RefundDecision.deny(
          'Confirm that the cash refund was physically returned.',
        );
      }
      return const RefundDecision.allow();
    }
    if (nextStatus == RefundStatus.failed) {
      return const RefundDecision.allow();
    }
    return const RefundDecision.deny(
      'This refund transition is not supported.',
    );
  }
}
