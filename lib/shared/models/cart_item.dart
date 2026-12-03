import 'menu_item.dart';

/// Single item in Cart with quantity and selected configuration options
class CartItem {
  final MenuItem item;
  final int quantity;
  final String? selectedOption;
  final Map<String, dynamic>? printDetails; // Page count, copies, color vs B&W

  const CartItem({
    required this.item,
    required this.quantity,
    this.selectedOption,
    this.printDetails,
  });

  double get totalPrice => item.price * quantity;

  CartItem copyWith({
    MenuItem? item,
    int? quantity,
    String? selectedOption,
    Map<String, dynamic>? printDetails,
  }) {
    return CartItem(
      item: item ?? this.item,
      quantity: quantity ?? this.quantity,
      selectedOption: selectedOption ?? this.selectedOption,
      printDetails: printDetails ?? this.printDetails,
    );
  }
}
