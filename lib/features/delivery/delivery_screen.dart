import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/router/app_router.dart';
import '../../core/services/supabase_auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/luxe_card.dart';
import '../../shared/models/order_workflow.dart';
import '../../shared/repositories/delivery_assignment_repository.dart';

class DeliveryScreen extends ConsumerStatefulWidget {
  const DeliveryScreen({super.key});

  @override
  ConsumerState<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends ConsumerState<DeliveryScreen> {
  DeliveryPartner? _partner;
  List<DeliveryAssignment> _availableJobs = const [];
  List<DeliveryAssignment> _myAssignments = const [];
  Object? _error;
  bool _loading = true;
  bool _busy = false;
  int _refreshGeneration = 0;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final generation = ++_refreshGeneration;
    final session = ref.read(authenticatedUserSessionProvider);
    final repository = ref.read(deliveryAssignmentRepositoryProvider);
    if (!session.isAuthenticated || repository == null) {
      if (mounted && generation == _refreshGeneration) {
        setState(() {
          _loading = false;
          _error = StateError(
            'Sign in with an approved delivery partner account to load assignments.',
          );
        });
      }
      return;
    }
    try {
      final partner = await repository.getPartnerProfile(session.userId);
      final mine = await repository.listForPartner(session.userId);
      final available = partner.isAvailable
          ? await repository.listAvailableJobs(session.userId)
          : const <DeliveryAssignment>[];
      if (!mounted || generation != _refreshGeneration) return;
      setState(() {
        _partner = partner;
        _myAssignments = mine;
        _availableJobs = available;
        _error = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || generation != _refreshGeneration) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  Future<void> _runAction(
    Future<Object?> Function(
      DeliveryAssignmentRepository repository,
      String partnerId,
    )
    action, {
    String? successMessage,
  }) async {
    if (_busy) return;
    final session = ref.read(authenticatedUserSessionProvider);
    final repository = ref.read(deliveryAssignmentRepositoryProvider);
    if (!session.isAuthenticated || repository == null) return;
    setState(() => _busy = true);
    try {
      await action(repository, session.userId);
      await _refresh();
      if (!mounted) return;
      if (successMessage != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(successMessage)));
      }
    } catch (error) {
      await _refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'The delivery action was not confirmed. Assignment state was refreshed; review it before retrying. $error',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool?> _confirmJobAcceptance(
    DeliveryAssignment assignment,
  ) => showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Accept delivery job?'),
      content: Text(
        'Accept delivery for order ${assignment.orderId} from shop ${assignment.shopId}?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Keep available'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Accept job'),
        ),
      ],
    ),
  );

  Future<String?> _askForConfirmationCode() async {
    final controller = TextEditingController();
    try {
      return await showDialog<String>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('Confirm delivery'),
            content: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 6,
              onChanged: (_) => setDialogState(() {}),
              decoration: const InputDecoration(
                labelText: 'Student handoff code',
                helperText: 'Enter the six-digit code sent with the order.',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed:
                    isValidDeliveryConfirmationCode(controller.text.trim())
                    ? () => Navigator.pop(dialogContext, controller.text.trim())
                    : null,
                child: const Text('Verify'),
              ),
            ],
          ),
        ),
      );
    } finally {
      controller.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authenticatedUserSessionProvider);
    final repositoryConfigured =
        ref.watch(deliveryAssignmentRepositoryProvider) != null;

    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.obsidianCanvas,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 18,
          ),
          onPressed: () => context.go(AppRoutes.roleSelection),
        ),
        title: Text(
          'DELIVERY PARTNER',
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.goldChampagne,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Open KSCOS assistant',
            onPressed: () => context.push(AppRoutes.aiAssistant),
            icon: const Icon(
              Icons.assistant_rounded,
              color: AppColors.goldChampagne,
            ),
          ),
          IconButton(
            tooltip: 'Refresh assignments',
            onPressed: _loading ? null : _refresh,
            icon: const Icon(Icons.refresh, color: AppColors.textPrimary),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : !session.isAuthenticated || !repositoryConfigured
            ? _buildUnavailable(
                'Sign in to an approved delivery partner account. The delivery service is not configured.',
              )
            : _error != null
            ? _buildError()
            : _buildAssignments(),
      ),
    );
  }

  Widget _buildUnavailable(String message) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: LuxeCard(
        backgroundColor: AppColors.charcoalCard,
        borderRadius: 20,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.delivery_dining_rounded,
              size: 52,
              color: AppColors.goldChampagne,
            ),
            const SizedBox(height: 16),
            Text(
              'Delivery service unavailable',
              style: AppTypography.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildError() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            color: AppColors.goldChampagne,
            size: 44,
          ),
          const SizedBox(height: 12),
          const Text(
            'Assignments could not be loaded',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            '$_error',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: _refresh, child: const Text('Retry')),
        ],
      ),
    ),
  );

  Widget _buildAssignments() {
    final partner = _partner;
    if (partner == null) {
      return _buildUnavailable('Partner status is not available.');
    }
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LuxeCard(
            backgroundColor: AppColors.charcoalCard,
            borderRadius: 18,
            child: Row(
              children: [
                const Icon(
                  Icons.person_pin_circle_outlined,
                  color: AppColors.goldChampagne,
                  size: 30,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        partner.displayName,
                        style: AppTypography.titleSmall.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        partner.isApproved
                            ? (partner.isAvailable
                                  ? 'Available for assignments'
                                  : 'Currently offline')
                            : 'Approval is required before accepting jobs',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: partner.isAvailable,
                  onChanged: _busy || !partner.isApproved
                      ? null
                      : (value) => _runAction(
                          (repository, id) => repository.setAvailability(
                            partnerId: id,
                            available: value,
                          ),
                          successMessage: value
                              ? 'You are online for delivery offers.'
                              : 'You are now offline.',
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'YOUR ASSIGNMENTS',
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.goldChampagne,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          if (_myAssignments.isEmpty)
            _emptyCard('No active or previous assignments.')
          else
            ..._myAssignments.map(
              (assignment) => _assignmentCard(assignment, isMine: true),
            ),
          const SizedBox(height: 16),
          Text(
            'AVAILABLE JOBS',
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.goldChampagne,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          if (!partner.isAvailable)
            _emptyCard('Go online to see available delivery offers.')
          else if (_availableJobs.isEmpty)
            _emptyCard('No delivery offers are available right now.')
          else
            ..._availableJobs.map(
              (assignment) => _assignmentCard(assignment, isMine: false),
            ),
          const SizedBox(height: 16),
          const Text(
            'Live GPS and push notifications are not connected. Refresh to check for new assignments.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textTertiary, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _emptyCard(String message) => LuxeCard(
    backgroundColor: AppColors.charcoalCard,
    borderRadius: 16,
    child: Text(
      message,
      style: const TextStyle(color: AppColors.textSecondary),
    ),
  );

  Widget _assignmentCard(
    DeliveryAssignment assignment, {
    required bool isMine,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LuxeCard(
        backgroundColor: AppColors.charcoalCard,
        borderRadius: 16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order ${assignment.orderId}',
              style: AppTypography.titleSmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${assignment.shopId} • ${assignment.status.label}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            if (assignment.history.isNotEmpty) ...[
              const SizedBox(height: 10),
              ...assignment.history.map((event) {
                final occurredAt = event.occurredAt.toLocal();
                final timestamp =
                    '${occurredAt.day}/${occurredAt.month}/${occurredAt.year} '
                    '${occurredAt.hour.toString().padLeft(2, '0')}:'
                    '${occurredAt.minute.toString().padLeft(2, '0')}';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.circle,
                        size: 7,
                        color: AppColors.goldChampagne,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${event.action.replaceAll('_', ' ')} • $timestamp',
                          style: const TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (!isMine)
                  FilledButton(
                    onPressed: _busy
                        ? null
                        : () async {
                            final confirmed = await _confirmJobAcceptance(
                              assignment,
                            );
                            if (confirmed != true || !mounted) return;
                            await _runAction(
                              (repository, id) => repository.accept(
                                assignmentId: assignment.id,
                                partnerId: id,
                              ),
                              successMessage: 'Delivery job accepted.',
                            );
                          },
                    child: const Text('Accept job'),
                  ),
                if (!isMine)
                  OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () => _runAction(
                            (repository, id) => repository.reject(
                              assignmentId: assignment.id,
                              partnerId: id,
                              reason: 'Partner declined the offer.',
                            ),
                            successMessage: 'Offer declined.',
                          ),
                    child: const Text('Decline'),
                  ),
                if (isMine &&
                    assignment.status == DeliveryAssignmentStatus.accepted)
                  FilledButton(
                    onPressed: _busy
                        ? null
                        : () => _runAction(
                            (repository, id) => repository.confirmPickup(
                              assignmentId: assignment.id,
                              partnerId: id,
                            ),
                            successMessage:
                                'Pickup confirmed by the campus service.',
                          ),
                    child: const Text('Confirm pickup'),
                  ),
                if (isMine &&
                    assignment.status == DeliveryAssignmentStatus.pickedUp)
                  FilledButton(
                    onPressed: _busy
                        ? null
                        : () async {
                            final code = await _askForConfirmationCode();
                            if (code == null || !mounted) return;
                            await _runAction(
                              (repository, id) => repository.confirmDelivery(
                                assignmentId: assignment.id,
                                partnerId: id,
                                confirmationCode: code,
                              ),
                              successMessage: 'Delivery verified and recorded.',
                            );
                          },
                    child: const Text('Verify delivery'),
                  ),
                if (isMine &&
                    assignment.status == DeliveryAssignmentStatus.accepted)
                  OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () => _runAction(
                            (repository, id) => repository.reject(
                              assignmentId: assignment.id,
                              partnerId: id,
                              reason: 'Partner released before pickup.',
                            ),
                            successMessage:
                                'Job returned to the available queue.',
                          ),
                    child: const Text('Release job'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
