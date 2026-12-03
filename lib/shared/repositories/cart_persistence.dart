import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_state.dart';

abstract interface class CartPersistence {
  Future<CartState?> load();
  Future<void> save(CartState state);
  Future<void> clear();
}

class SharedPreferencesCartPersistence implements CartPersistence {
  SharedPreferencesCartPersistence({this.storageKey = 'kscos.student_cart.v1'});

  final String storageKey;

  @override
  Future<CartState?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(storageKey);
    if (encoded == null || encoded.isEmpty) return null;
    final decoded = jsonDecode(encoded);
    if (decoded is! Map) {
      throw const FormatException('Invalid saved cart data.');
    }
    return CartState.fromMap(Map<String, dynamic>.from(decoded));
  }

  @override
  Future<void> save(CartState state) async {
    if (state.items.isEmpty) {
      await clear();
      return;
    }
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      storageKey,
      jsonEncode(state.toMap()),
    );
    if (!saved) throw StateError('The cart could not be saved on this device.');
  }

  @override
  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    final removed = await preferences.remove(storageKey);
    if (!removed) {
      throw StateError('The saved cart could not be cleared on this device.');
    }
  }
}
