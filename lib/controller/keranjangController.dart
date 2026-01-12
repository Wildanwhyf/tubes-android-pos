import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pos/model/keranjangModel.dart';

class KeranjangController {
  final SupabaseClient supabase = Supabase.instance.client;
  final List<CartItem> cart;

  KeranjangController(this.cart);

  int get total => cart.fold(0, (sum, item) => sum + item.subtotal);
  bool get isCartEmpty => cart.isEmpty;

  void decreaseItem(CartItem item) {
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      cart.remove(item);
    }
  }

  Future<int?> checkout(int paid) async {
    if (paid < total) return null;
    if (cart.isEmpty) return null;
    final change = paid - total;

    // insert sales
    final sale = await supabase
        .from('sales')
        .insert({
          'totalAmount': total,
          'paidAmount': paid,
          'changeAmount': change,
        })
        .select()
        .single();

    final saleId = sale['id'];

    // insert salesProduct
    for (final item in cart) {
      await supabase.from('salesProduct').insert({
        'idSales': saleId,
        'idProduct': item.productId,
        'quantity': item.quantity,
        'subtotal': item.subtotal,
      });
    }

    cart.clear();
    return change;
  }
}
