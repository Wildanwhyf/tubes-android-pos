class CartItem {
  final int productId;
  final String name;
  final int price;
  final String imageUrl;
  int quantity;

  CartItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.imageUrl,
    this.quantity = 1,
  });

  int get subtotal => price * quantity;
}
