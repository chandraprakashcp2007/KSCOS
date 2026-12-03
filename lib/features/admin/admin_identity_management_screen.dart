import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/supabase_auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/luxe_button.dart';
import '../../core/widgets/luxe_card.dart';
import '../../core/widgets/luxe_text_field.dart';
import '../../shared/models/user_role.dart';
import '../../shared/repositories/admin_identity_repository.dart';

class AdminIdentityManagementScreen extends ConsumerStatefulWidget {
  const AdminIdentityManagementScreen({super.key});

  @override
  ConsumerState<AdminIdentityManagementScreen> createState() =>
      _AdminIdentityManagementScreenState();
}

class _AdminIdentityManagementScreenState
    extends ConsumerState<AdminIdentityManagementScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  String? _selectedShopId;
  List<IdentityShop> _shops = const [];
  List<ManagedOwner> _owners = const [];
  List<ManagedDeliveryPartner> _partners = const [];
  final Set<String> _busyPartnerIds = {};
  bool _loading = false;
  bool _sendingInvite = false;
  String? _shopError;
  String? _ownerError;
  String? _partnerError;
  String? _inviteError;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final repository = ref.read(adminIdentityRepositoryProvider);
    if (repository == null) {
      if (!mounted) return;
      setState(() {
        _shopError = 'The authenticated identity service is unavailable.';
        _ownerError = _shopError;
        _partnerError = _shopError;
      });
      return;
    }
    setState(() {
      _loading = true;
      _shopError = null;
      _ownerError = null;
      _partnerError = null;
    });
    try {
      _shops = await repository.listShops();
      if (_selectedShopId == null ||
          !_shops.any((shop) => shop.id == _selectedShopId)) {
        _selectedShopId = _shops.isEmpty ? null : _shops.first.id;
      }
    } catch (error) {
      _shopError = _message(error);
    }
    try {
      _owners = await repository.listOwners();
    } catch (error) {
      _ownerError = _message(error);
    }
    try {
      _partners = await repository.listDeliveryPartners();
    } catch (error) {
      _partnerError = _message(error);
    }
    if (mounted) setState(() => _loading = false);
  }

  String _message(Object error) {
    if (error is FormatException) return error.message;
    if (error is StateError) return error.message;
    return 'The server request failed. Check the connection and retry.';
  }

  Future<void> _sendOwnerInvite() async {
    if (_sendingInvite) return;
    final draft = OwnerInvitationDraft(
      fullName: _nameController.text,
      email: _emailController.text,
      shopId: _selectedShopId ?? '',
    );
    final issue = draft.validationMessage;
    if (issue != null) {
      setState(() => _inviteError = issue);
      return;
    }
    final repository = ref.read(adminIdentityRepositoryProvider);
    if (repository == null) {
      setState(
        () => _inviteError = 'The trusted identity service is unavailable.',
      );
      return;
    }
    setState(() {
      _sendingInvite = true;
      _inviteError = null;
    });
    try {
      final owner = await repository.inviteOwner(draft);
      if (!mounted) return;
      _nameController.clear();
      _emailController.clear();
      var shopName = 'the selected shop';
      for (final shop in _shops) {
        if (shop.id == owner.shopId) shopName = shop.name;
      }
      final message = owner.wasAlreadyProvisioned
          ? 'This owner already exists for $shopName. No duplicate invitation was sent.'
          : 'The server confirmed an invitation for $shopName. Status: ${owner.status.toLowerCase()}.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
      await _load();
    } catch (error) {
      if (!mounted) return;
      setState(() => _inviteError = _message(error));
    } finally {
      if (mounted) setState(() => _sendingInvite = false);
    }
  }

  Future<void> _confirmPartnerApproval(
    ManagedDeliveryPartner partner, {
    required bool approved,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          approved ? 'Approve delivery partner?' : 'Withdraw approval?',
        ),
        content: Text(
          approved
              ? 'The server will allow this verified partner to go online and accept assignments.'
              : 'The server will disable this partner’s availability and assignment access.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(approved ? 'Approve' : 'Withdraw'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _setPartnerApproval(partner, approved: approved);
    }
  }

  Future<void> _setPartnerApproval(
    ManagedDeliveryPartner partner, {
    required bool approved,
  }) async {
    if (_busyPartnerIds.contains(partner.id)) return;
    final repository = ref.read(adminIdentityRepositoryProvider);
    if (repository == null) {
      _showMessage('The trusted identity service is unavailable.');
      return;
    }
    setState(() => _busyPartnerIds.add(partner.id));
    try {
      await repository.setDeliveryPartnerApproval(
        partnerId: partner.id,
        approved: approved,
      );
      await _load();
      if (!mounted) return;
      _showMessage(
        approved
            ? 'Partner approval was confirmed by the server.'
            : 'Partner approval was withdrawn by the server.',
      );
    } catch (error) {
      if (!mounted) return;
      _showMessage(_message(error));
    } finally {
      if (mounted) setState(() => _busyPartnerIds.remove(partner.id));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authenticatedUserSessionProvider);
    if (!session.isAuthenticated || session.role != UserRole.admin) {
      return Scaffold(
        backgroundColor: AppColors.obsidianCanvas,
        appBar: AppBar(title: const Text('Administrator access required')),
        body: const Center(
          child: Text('Sign in with an administrator account to continue.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      appBar: AppBar(
        title: const Text('Owner & partner access'),
        actions: [
          IconButton(
            tooltip: 'Refresh identity records',
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              LuxeCard(
                backgroundColor: AppColors.charcoalCard,
                borderRadius: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Invite a shop owner'),
                    const SizedBox(height: 8),
                    const Text(
                      'The trusted server sends the invitation and assigns the owner role after validating the administrator and registered shop.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    AbsorbPointer(
                      absorbing: _sendingInvite,
                      child: LuxeTextField(
                        controller: _nameController,
                        labelText: 'Owner name',
                        prefixIcon: Icons.person_outline,
                      ),
                    ),
                    const SizedBox(height: 12),
                    AbsorbPointer(
                      absorbing: _sendingInvite,
                      child: LuxeTextField(
                        controller: _emailController,
                        labelText: 'KIOT email',
                        hintText: 'e.g. owner@kiot.ac.in',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_shopError != null)
                      _inlineError(_shopError!, onRetry: _load)
                    else if (_shops.isEmpty)
                      const Text(
                        'No live shops are available. Sample shop data cannot be used for owner assignment.',
                        style: TextStyle(color: AppColors.textSecondary),
                      )
                    else
                      DropdownButtonFormField<String>(
                        initialValue: _selectedShopId,
                        decoration: const InputDecoration(
                          labelText: 'Assigned shop',
                          prefixIcon: Icon(Icons.storefront_outlined),
                        ),
                        items: [
                          for (final shop in _shops)
                            DropdownMenuItem(
                              value: shop.id,
                              child: Text(shop.name),
                            ),
                        ],
                        onChanged: _sendingInvite
                            ? null
                            : (value) =>
                                  setState(() => _selectedShopId = value),
                      ),
                    if (_inviteError != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _inviteError!,
                        key: const Key('owner-invite-error'),
                        style: const TextStyle(color: AppColors.nonVegRed),
                      ),
                    ],
                    const SizedBox(height: 14),
                    LuxeButton(
                      label: 'SEND OWNER INVITATION',
                      isLoading: _sendingInvite,
                      onPressed:
                          _sendingInvite || _shops.isEmpty || _shopError != null
                          ? null
                          : _sendOwnerInvite,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _sectionTitle('Registered owners'),
              const SizedBox(height: 8),
              if (_ownerError != null)
                _inlineError(_ownerError!, onRetry: _load)
              else if (_loading && _owners.isEmpty)
                const Center(child: CircularProgressIndicator())
              else if (_owners.isEmpty)
                const _EmptyState(
                  text: 'No owner accounts were returned by the server.',
                )
              else
                for (final owner in _owners)
                  _identityCard(
                    title: owner.fullName,
                    subtitle: owner.email,
                    status: owner.status,
                    trailing: Text(
                      _shopName(owner.shopId),
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
              const SizedBox(height: 6),
              const Text(
                'Disabling owner accounts is unavailable because no trusted revoke operation exists.',
                style: TextStyle(color: AppColors.textTertiary, fontSize: 12),
              ),
              const SizedBox(height: 20),
              _sectionTitle('Delivery partner approvals'),
              const SizedBox(height: 8),
              const Text(
                'Only verified partner profiles returned by the server are shown. The current backend stores an approval boolean; it does not expose a distinct rejected status or rejection reason.',
                style: TextStyle(color: AppColors.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 8),
              if (_partnerError != null)
                _inlineError(_partnerError!, onRetry: _load)
              else if (_loading && _partners.isEmpty)
                const Center(child: CircularProgressIndicator())
              else if (_partners.isEmpty)
                const _EmptyState(
                  text: 'No delivery partner profiles were returned by the server.',
                )
              else
                for (final partner in _partners)
                  _identityCard(
                    title: partner.fullName,
                    subtitle: partner.email,
                    status: !partner.isEmailVerified
                        ? 'Email unverified'
                        : partner.isApproved
                        ? (partner.isAvailable
                              ? 'Approved · online'
                              : 'Approved')
                        : 'Not approved',
                    trailing: !partner.isEmailVerified
                        ? null
                        : TextButton(
                            onPressed: _busyPartnerIds.contains(partner.id)
                                ? null
                                : () => _confirmPartnerApproval(
                                    partner,
                                    approved: !partner.isApproved,
                                  ),
                            child: _busyPartnerIds.contains(partner.id)
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    partner.isApproved ? 'WITHDRAW' : 'APPROVE',
                                  ),
                          ),
                  ),
              const SizedBox(height: 6),
              const Text(
                'Partner application intake and rejection reasons are not connected to a server contract.',
                style: TextStyle(color: AppColors.textTertiary, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _shopName(String? id) {
    for (final shop in _shops) {
      if (shop.id == id) return shop.name;
    }
    return 'Shop assignment unavailable';
  }

  Widget _sectionTitle(String title) => Text(
    title,
    style: AppTypography.titleMedium.copyWith(color: AppColors.goldChampagne),
  );

  Widget _inlineError(String message, {required VoidCallback onRetry}) =>
      LuxeCard(
        backgroundColor: AppColors.charcoalCard,
        borderRadius: 14,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message, style: const TextStyle(color: AppColors.nonVegRed)),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _loading ? null : onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ),
          ],
        ),
      );

  Widget _identityCard({
    required String title,
    required String subtitle,
    required String status,
    required Widget? trailing,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: LuxeCard(
      backgroundColor: AppColors.charcoalCard,
      borderRadius: 14,
      child: Row(
        children: [
          const Icon(
            Icons.verified_user_outlined,
            color: AppColors.goldChampagne,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  status,
                  style: const TextStyle(color: AppColors.goldChampagne),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing],
        ],
      ),
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => LuxeCard(
    backgroundColor: AppColors.charcoalCard,
    borderRadius: 14,
    child: Row(
      children: [
        const Icon(Icons.info_outline, color: AppColors.textTertiary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
      ],
    ),
  );
}
