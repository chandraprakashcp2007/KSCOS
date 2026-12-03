import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

class AccountProfileService {
  static const profilePhotoBucket = 'kscos-profile-photos';

  SupabaseClient get _client => Supabase.instance.client;

  static String? validateFullName(String value) {
    final name = value.trim();
    if (name.length < 2) return 'Enter your full name.';
    if (name.length > 100) return 'Name must be 100 characters or fewer.';
    return null;
  }

  static String? validatePhoneNumber(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) return null;
    if (!RegExp(r'^\+?[0-9 ()-]+$').hasMatch(phone)) {
      return 'Enter a valid phone number.';
    }
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 8 || digits.length > 15) {
      return 'Phone number must contain 8 to 15 digits.';
    }
    return null;
  }

  Future<Map<String, dynamic>> loadMyProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Sign in to view your profile.');
    }
    final row = await _client
        .from('profiles')
        .select(
          'kscos_id, full_name, phone_number, department, academic_year, delivery_address, avatar_url, role',
        )
        .eq('id', user.id)
        .single();
    final avatarPath = row['avatar_url'] as String?;
    String? signedAvatarUrl;
    if (avatarPath != null && avatarPath.isNotEmpty) {
      signedAvatarUrl = await _client.storage
          .from(profilePhotoBucket)
          .createSignedUrl(avatarPath, 60 * 60);
    }
    return {
      ...row,
      'avatar_signed_url': signedAvatarUrl,
      'email': user.email ?? '',
      'email_verified': user.emailConfirmedAt != null,
      'account_created_at': user.createdAt,
      'account_status': user.emailConfirmedAt == null
          ? 'Email verification pending'
          : 'Authenticated',
    };
  }

  Future<void> updateMyProfile({
    required String fullName,
    String? phoneNumber,
    String? department,
    String? academicYear,
    String? deliveryAddress,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Sign in to update your profile.');
    }
    final nameIssue = validateFullName(fullName);
    if (nameIssue != null) throw ArgumentError(nameIssue);
    final phoneIssue = validatePhoneNumber(phoneNumber);
    if (phoneIssue != null) throw ArgumentError(phoneIssue);
    await _client
        .from('profiles')
        .update({
          'full_name': fullName.trim(),
          'phone_number': _optional(phoneNumber),
          'department': _optional(department),
          'academic_year': _optional(academicYear),
          'delivery_address': _optional(deliveryAddress),
        })
        .eq('id', user.id)
        .select('id')
        .single();
  }

  Future<void> uploadMyAvatar({
    required Uint8List bytes,
    required String extension,
    required String contentType,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Sign in to update your profile photo.');
    }
    if (bytes.isEmpty || bytes.length > 5 * 1024 * 1024) {
      throw ArgumentError('Choose a profile photo smaller than 5 MB.');
    }
    if (!const {
      'jpg',
      'jpeg',
      'png',
      'webp',
    }.contains(extension.toLowerCase())) {
      throw ArgumentError('Choose a JPG, PNG, or WebP image.');
    }
    final path = '${user.id}/profile.${extension.toLowerCase()}';
    await _client.storage
        .from(profilePhotoBucket)
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(upsert: true, contentType: contentType),
        );
    await _client
        .from('profiles')
        .update({'avatar_url': path})
        .eq('id', user.id);
  }

  String? _optional(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
