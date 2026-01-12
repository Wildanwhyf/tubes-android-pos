import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pos/model/keranjangModel.dart';

class Keranjangcontroller {
  final SupabaseClient supabase = Supabase.instance.client;

  List<dynamic> products = [];
  List<CartItem> cart = [];

  Future<void> fetchProducts() async {
    products = await supabase
        .from('product')
        .select('id, productName, productPrice, productImage');
  }

  void addToCart(dynamic p) {
    final index = cart.indexWhere((e) => e.productId == p['id']);

    if (index >= 0) {
      cart[index].quantity++;
    } else {
      cart.add(
        CartItem(
          productId: p['id'],
          name: p['productName'],
          price: p['productPrice'],
          imageUrl: p['productImage'],
        ),
      );
    }
  }

  int get cartCount => cart.length;
  int get totalPrice => cart.fold(0, (sum, item) => sum + item.subtotal);  
}
