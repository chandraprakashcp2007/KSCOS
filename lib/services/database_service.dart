import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';
import '../models/food_model.dart';

class DatabaseService {
  // ==============================
  // Collection References
  // ==============================

  final CollectionReference users =
  FirebaseFirestore.instance.collection('users');

  final CollectionReference foods =
  FirebaseFirestore.instance.collection('foods');

  final CollectionReference carts =
  FirebaseFirestore.instance.collection('carts');

  final CollectionReference orders =
  FirebaseFirestore.instance.collection('orders');

  final CollectionReference shops =
  FirebaseFirestore.instance.collection('shops');

  // ==============================
  // USER
  // ==============================

  Future<void> createUser(UserModel user) async {
    await users.doc(user.id).set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await users.doc(uid).get();

    if (!doc.exists) {
      return null;
    }

    return UserModel.fromMap(
      doc.data() as Map<String, dynamic>,
    );
  }

  Future<void> updateUser(UserModel user) async {
    await users.doc(user.id).update(user.toMap());
  }

  Future<void> deleteUser(String uid) async {
    await users.doc(uid).delete();
  }

  Stream<DocumentSnapshot> userStream(String uid) {
    return users.doc(uid).snapshots();
  }

  // ==============================
  // FOOD
  // ==============================

  Future<void> addFood(FoodModel food) async {
    await foods.doc(food.id).set(food.toMap());
  }

  Future<void> updateFood(FoodModel food) async {
    await foods.doc(food.id).update(food.toMap());
  }

  Future<void> deleteFood(String id) async {
    await foods.doc(id).delete();
  }

  Future<List<FoodModel>> getFoods() async {
    final snapshot = await foods.get();

    return snapshot.docs
        .map(
          (e) => FoodModel.fromMap(
        e.data() as Map<String, dynamic>,
      ),
    )
        .toList();
  }

  Stream<QuerySnapshot> foodStream() {
    return foods.snapshots();
  }

  // ==============================
  // CART
  // ==============================

  Future<void> addToCart(
      String uid,
      Map<String, dynamic> item,
      ) async {
    await carts
        .doc(uid)
        .collection("items")
        .add(item);
  }

  Future<void> removeCartItem(
      String uid,
      String itemId,
      ) async {
    await carts
        .doc(uid)
        .collection("items")
        .doc(itemId)
        .delete();
  }

  Future<void> clearCart(String uid) async {
    final items =
    await carts.doc(uid).collection("items").get();

    for (var doc in items.docs) {
      await doc.reference.delete();
    }
  }

  Stream<QuerySnapshot> cartStream(String uid) {
    return carts
        .doc(uid)
        .collection("items")
        .snapshots();
  }

  // ==============================
  // ORDERS
  // ==============================

  Future<void> placeOrder(
      Map<String, dynamic> order) async {
    await orders.add(order);
  }

  Stream<QuerySnapshot> orderStream(String uid) {
    return orders
        .where("uid", isEqualTo: uid)
        .snapshots();
  }

  Future<void> updateOrderStatus(
      String orderId,
      String status,
      ) async {
    await orders.doc(orderId).update({
      "status": status,
    });
  }

  Future<void> cancelOrder(
      String orderId,
      ) async {
    await orders.doc(orderId).delete();
  }

  // ==============================
  // FAVORITES
  // ==============================

  Future<void> addFavorite(
      String uid,
      String foodId,
      ) async {
    await users
        .doc(uid)
        .collection("favorites")
        .doc(foodId)
        .set({
      "foodId": foodId,
    });
  }

  Future<void> removeFavorite(
      String uid,
      String foodId,
      ) async {
    await users
        .doc(uid)
        .collection("favorites")
        .doc(foodId)
        .delete();
  }

  Stream<QuerySnapshot> favoriteStream(
      String uid,
      ) {
    return users
        .doc(uid)
        .collection("favorites")
        .snapshots();
  }

  // ==============================
  // SHOPS
  // ==============================

  Stream<QuerySnapshot> shopStream() {
    return shops.snapshots();
  }

  Future<void> addShop(
      Map<String, dynamic> shop,
      ) async {
    await shops.add(shop);
  }

  Future<void> updateShop(
      String id,
      Map<String, dynamic> shop,
      ) async {
    await shops.doc(id).update(shop);
  }

  Future<void> deleteShop(
      String id,
      ) async {
    await shops.doc(id).delete();
  }
}