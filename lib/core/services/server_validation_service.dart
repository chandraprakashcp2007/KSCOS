import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/cart_item.dart';

/// Validation Result model returned by Server Validation Engine
class ServerValidationResult {
  final bool isValid;
  final String? errorMessage;
  final double validatedSubtotal;
  final double validatedDeliveryFee;
  final double validatedDiscount;
  final double validatedGrandTotal;
  final String idempotencyToken;

  const ServerValidationResult({
    required this.isValid,
    this.errorMessage,
    this.validatedSubtotal = 0.0,
    this.validatedDeliveryFee = 15.0,
    this.validatedDiscount = 0.0,
    this.validatedGrandTotal = 0.0,
    required this.idempotencyToken,
  });
}

/// Server-Authoritative Price, Stock, Coupon & Idempotency Validation Engine
class ServerValidationService {
  final Set<String> _processedIdempotencyTokens = {};

  /// Recalculates order subtotal, delivery fee, and discount from trusted server pricing
  ServerValidationResult validateAndCalculateOrder({
    required List<CartItem> items,
    required String? couponCode,
    required String shopId,
    required String idempotencyKey,
  }) {
    // 1. Idempotency Check (Prevent duplicate order submissions)
    final token = _generateHash(idempotencyKey);
    if (_processedIdempotencyTokens.contains(token)) {
      return ServerValidationResult(
        isValid: false,
        errorMessage: 'Duplicate order submission detected (Idempotency token reuse blocked).',
        idempotencyToken: token,
      );
    }

    if (items.isEmpty) {
      return ServerValidationResult(
        isValid: false,
        errorMessage: 'Cart is empty.',
        idempotencyToken: token,
      );
    }

    // 2. Validate Single-Stall Integrity & Item Availability
    double subtotal = 0.0;
    for (final ci in items) {
      if (ci.item.shopId != shopId) {
        return ServerValidationResult(
          isValid: false,
          errorMessage:
              'Cross-stall items detected in cart. Single-stall rule violated.',
          idempotencyToken: token,
        );
      }

      if (!ci.item.isAvailable) {
        return ServerValidationResult(
          isValid: false,
          errorMessage: 'Item "${ci.item.name}" is currently sold out.',
          idempotencyToken: token,
        );
      }

      // Server-authoritative calculation: unit price * quantity
      subtotal += ci.item.price * ci.quantity;
    }

    // 3. Server Coupon Validation
    double discount = 0.0;
    if (couponCode != null && couponCode.isNotEmpty) {
      final code = couponCode.toUpperCase().trim();
      if (code == 'KIOT20' || code == 'KIOTFIRST') {
        if (subtotal >= 50.0) {
          discount = 20.0;
        } else {
          return ServerValidationResult(
            isValid: false,
            errorMessage:
                'Coupon "$code" requires a minimum order subtotal of ₹50.',
            idempotencyToken: token,
          );
        }
      } else if (code == 'EXAMPRINT') {
        if (shopId == 'shop_xerox_centre') {
          discount = 15.0;
        } else {
          return ServerValidationResult(
            isValid: false,
            errorMessage:
                'Coupon "$code" is valid only at Xerox & Digital Printing Centre.',
            idempotencyToken: token,
          );
        }
      } else {
        return ServerValidationResult(
          isValid: false,
          errorMessage: 'Invalid or expired coupon code "$code".',
          idempotencyToken: token,
        );
      }
    }

    const double deliveryFee = 15.0;
    final double grandTotal = (subtotal + deliveryFee - discount).clamp(
      0.0,
      99999.0,
    );

    // Record idempotency token upon successful validation
    _processedIdempotencyTokens.add(token);

    return ServerValidationResult(
      isValid: true,
      validatedSubtotal: subtotal,
      validatedDeliveryFee: deliveryFee,
      validatedDiscount: discount,
      validatedGrandTotal: grandTotal,
      idempotencyToken: token,
    );
  }

  /// Secure QR Token Verification
  bool verifyPickupQrToken({
    required String qrPayload,
    required String expectedToken,
  }) {
    if (!qrPayload.startsWith('KSCOS_VERIFIED_PASS|')) return false;
    final parts = qrPayload.split('|');
    if (parts.length < 4) return false;
    final payloadToken = parts[2];
    return payloadToken == expectedToken;
  }

  /// Secure Delivery OTP Verification
  bool verifyDeliveryOtp({
    required String inputOtp,
    required String expectedOtp,
  }) {
    return inputOtp.trim() == expectedOtp.trim();
  }

  /// Generates a random 4-digit numeric OTP for secure delivery confirmation
  String generateDeliveryOtp() {
    final rand = (DateTime.now().microsecondsSinceEpoch % 9000) + 1000;
    return '$rand';
  }

  String _generateHash(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}

/// Global Provider for Server Validation Service
final serverValidationServiceProvider = Provider<ServerValidationService>((
  ref,
) {
  return ServerValidationService();
});
