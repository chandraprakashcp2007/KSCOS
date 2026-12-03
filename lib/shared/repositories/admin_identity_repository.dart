import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class IdentityShop {
  const IdentityShop({required this.id, required this.name});

  final String id;
  final String name;

  factory IdentityShop.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    if (id is! String || id.isEmpty || name is! String || name.isEmpty) {
      throw const FormatException(
        'The server returned an invalid shop record.',
      );
    }
    return IdentityShop(id: id, name: name);
  }
}

class ManagedOwner {
  const ManagedOwner({
    required this.id,
    required this.fullName,
    required this.email,
    required this.shopId,
    required this.isEmailVerified,
    required this.createdAt,
    this.wasAlreadyProvisioned = false,
  });

  final String id;
  final String fullName;
  final String email;
  final String? shopId;
  final bool isEmailVerified;
  final DateTime? createdAt;
  final bool wasAlreadyProvisioned;

  String get status => isEmailVerified ? 'Active' : 'Invitation pending';

  factory ManagedOwner.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final fullName = json['full_name'];
    final email = json['email'];
    if (id is! String || fullName is! String || email is! String) {
      throw const FormatException(
        'The server returned an invalid owner record.',
      );
    }
    return ManagedOwner(
      id: id,
      fullName: fullName,
      email: email,
      shopId: json['assigned_shop_id'] as String?,
      isEmailVerified: json['email_confirmed_at'] != null,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
    );
  }
}

class ManagedDeliveryPartner {
  const ManagedDeliveryPartner({
    required this.id,
    required this.fullName,
    required this.email,
    required this.isEmailVerified,
    required this.isApproved,
    required this.isAvailable,
    required this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;
  final bool isEmailVerified;
  final bool isApproved;
  final bool isAvailable;
  final DateTime? createdAt;

  factory ManagedDeliveryPartner.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final fullName = json['full_name'];
    final email = json['email'];
    if (id is! String || fullName is! String || email is! String) {
      throw const FormatException(
        'The server returned an invalid delivery partner record.',
      );
    }
    return ManagedDeliveryPartner(
      id: id,
      fullName: fullName,
      email: email,
      isEmailVerified: json['email_confirmed_at'] != null,
      isApproved: json['is_approved'] == true,
      isAvailable: json['is_available'] == true,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
    );
  }
}

class OwnerInvitationDraft {
  const OwnerInvitationDraft({
    required this.fullName,
    required this.email,
    required this.shopId,
  });

  final String fullName;
  final String email;
  final String shopId;

  String? get validationMessage {
    final normalizedName = fullName.trim();
    if (normalizedName.length < 2 || normalizedName.length > 100) {
      return 'Enter a name between 2 and 100 characters.';
    }
    final normalizedEmail = email.trim().toLowerCase();
    if (!RegExp(r'^[a-z0-9._%+-]+@kiot[.]ac[.]in$').hasMatch(normalizedEmail) ||
        normalizedEmail.split('@').first.startsWith('.') ||
        normalizedEmail.split('@').first.endsWith('.') ||
        normalizedEmail.split('@').first.contains('..')) {
      return 'Use a valid @kiot.ac.in email address.';
    }
    if (shopId.trim().isEmpty) return 'Select a registered shop.';
    return null;
  }

  Map<String, dynamic> toJson() => {
    'fullName': fullName.trim(),
    'email': email.trim().toLowerCase(),
    'shopId': shopId.trim(),
  };
}

abstract interface class AdminIdentityRepository {
  Future<List<IdentityShop>> listShops();
  Future<List<ManagedOwner>> listOwners();
  Future<List<ManagedDeliveryPartner>> listDeliveryPartners();
  Future<ManagedOwner> inviteOwner(OwnerInvitationDraft draft);
  Future<bool> setDeliveryPartnerApproval({
    required String partnerId,
    required bool approved,
  });
}

class SupabaseAdminIdentityRepository implements AdminIdentityRepository {
  SupabaseAdminIdentityRepository(this._client);

  final SupabaseClient _client;

  Future<void> _requireAdmin() async {
    final user = _client.auth.currentUser;
    final email = user?.email?.trim().toLowerCase() ?? '';
    if (user == null ||
        user.emailConfirmedAt == null ||
        !email.endsWith('@kiot.ac.in')) {
      throw const AuthException(
        'A verified KIOT administrator account is required.',
      );
    }
    final profile = await _client
        .from('profiles')
        .select('role')
        .eq('id', user.id)
        .maybeSingle();
    if (profile?['role'] != 'admin') {
      throw const AuthException('Administrator permission is required.');
    }
  }

  Future<Map<String, dynamic>> _invoke(Map<String, dynamic> body) async {
    await _requireAdmin();
    try {
      final response = await _client.functions.invoke(
        'admin-identity-operations',
        body: body,
      );
      final data = response.data;
      if (response.status < 200 || response.status >= 300 || data is! Map) {
        throw StateError('The identity service returned an invalid response.');
      }
      final result = Map<String, dynamic>.from(data);
      if (result['error'] is String) {
        throw StateError(result['error'] as String);
      }
      return result;
    } on FunctionException catch (error) {
      final details = error.details;
      if (details is Map && details['error'] is String) {
        throw StateError(details['error'] as String);
      }
      throw StateError(
        'The trusted identity service is unavailable. Refresh and try again.',
      );
    }
  }

  List<Map<String, dynamic>> _rows(Object? value, String name) {
    if (value is! List) {
      throw FormatException('The identity service returned no $name list.');
    }
    return value
        .map((row) {
          if (row is! Map) {
            throw FormatException(
              'The identity service returned an invalid $name row.',
            );
          }
          return Map<String, dynamic>.from(row);
        })
        .toList(growable: false);
  }

  @override
  Future<List<IdentityShop>> listShops() async {
    final result = await _invoke({'action': 'list_shops'});
    return _rows(
      result['shops'],
      'shops',
    ).map(IdentityShop.fromJson).toList(growable: false);
  }

  @override
  Future<List<ManagedOwner>> listOwners() async {
    final result = await _invoke({'action': 'list_owners'});
    return _rows(
      result['owners'],
      'owners',
    ).map(ManagedOwner.fromJson).toList(growable: false);
  }

  @override
  Future<List<ManagedDeliveryPartner>> listDeliveryPartners() async {
    final result = await _invoke({'action': 'list_delivery_partners'});
    return _rows(
      result['partners'],
      'delivery partners',
    ).map(ManagedDeliveryPartner.fromJson).toList(growable: false);
  }

  @override
  Future<ManagedOwner> inviteOwner(OwnerInvitationDraft draft) async {
    final issue = draft.validationMessage;
    if (issue != null) throw FormatException(issue);
    final result = await _invoke({'action': 'invite_owner', ...draft.toJson()});
    final owner = result['owner'];
    if (owner is! Map) {
      throw const FormatException(
        'The server did not confirm the owner invitation.',
      );
    }
    final json = Map<String, dynamic>.from(owner);
    return ManagedOwner(
      id: json['id'] as String,
      fullName: json['full_name'] as String,
      email: json['email'] as String,
      shopId: json['assigned_shop_id'] as String?,
      isEmailVerified: json['status'] == 'active',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      wasAlreadyProvisioned: result['alreadyExists'] == true,
    );
  }

  @override
  Future<bool> setDeliveryPartnerApproval({
    required String partnerId,
    required bool approved,
  }) async {
    if (partnerId.trim().isEmpty) {
      throw const FormatException('A delivery partner is required.');
    }
    final result = await _invoke({
      'action': 'set_delivery_partner_approval',
      'partnerId': partnerId.trim(),
      'approved': approved,
    });
    if (result['approved'] != approved) {
      throw StateError(
        'The server did not confirm the delivery partner update.',
      );
    }
    return true;
  }
}

final adminIdentityRepositoryProvider = Provider<AdminIdentityRepository?>((
  ref,
) {
  try {
    return SupabaseAdminIdentityRepository(Supabase.instance.client);
  } catch (_) {
    return null;
  }
});
