import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/features/ai_assistant/assistant_command_router.dart';
import 'package:kscos_canteen/shared/models/user_role.dart';

void main() {
  const router = AssistantCommandRouter();

  test('recognizes Tamil and Tanglish student catalog and print intents', () {
    expect(
      router.resolve('saapadu evlo', UserRole.student).kind,
      AssistantCommandKind.searchCatalog,
    );
    expect(
      router.resolve('ஜெராக்ஸ்', UserRole.student).kind,
      AssistantCommandKind.openXerox,
    );
    expect(
      router.resolve('order enga', UserRole.student).kind,
      AssistantCommandKind.orderStatus,
    );
  });

  test('never mutates a cart from an add command without item selection', () {
    final plan = router.resolve('add dosa to cart', UserRole.student);
    expect(plan.kind, AssistantCommandKind.addToCart);
    expect(plan.route, '/student');
    expect(plan.requiresReview, isFalse);
    expect(plan.response, contains('Choose an exact available item'));
  });

  test('checkout and cancellation always require a separate review', () {
    expect(router.resolve('checkout', UserRole.student).requiresReview, isTrue);
    expect(
      router.resolve('cancel my order', UserRole.student).requiresReview,
      isTrue,
    );
  });

  test('owner commands stay on owner routes', () {
    expect(
      router.resolve('show inventory', UserRole.shopOwner).route,
      '/owner',
    );
    expect(router.resolve('open POS', UserRole.shopEmployee).route, '/pos');
    expect(
      router.resolve('view analytics', UserRole.shopOwner).kind,
      AssistantCommandKind.analytics,
    );
  });

  test('delivery mutations require review and use the partner route', () {
    final plan = router.resolve('mark delivered', UserRole.deliveryPartner);
    expect(plan.kind, AssistantCommandKind.partnerMutation);
    expect(plan.route, '/delivery');
    expect(plan.requiresReview, isTrue);
  });

  test('owner and admin mutations require review before entering management screens', () {
    final reassign = router.resolve('reassign delivery', UserRole.shopOwner);
    expect(reassign.kind, AssistantCommandKind.ownerMutation);
    expect(reassign.requiresReview, isTrue);
    final deactivate = router.resolve('deactivate shop', UserRole.admin);
    expect(deactivate.kind, AssistantCommandKind.adminMutation);
    expect(deactivate.requiresReview, isTrue);
  });

  test('student cannot use admin or delivery commands', () {
    expect(
      router.resolve('open admin dashboard', UserRole.student).kind,
      AssistantCommandKind.unknown,
    );
    expect(
      router.resolve('accept delivery', UserRole.student).kind,
      AssistantCommandKind.unknown,
    );
  });
}
