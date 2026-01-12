import 'package:supabase_flutter/supabase_flutter.dart';

class managerController {
  final supabase = Supabase.instance.client;

  //Fetch Product
  Future<List<dynamic>> fetchProduct({String search = ''}) async {
    var response = supabase
        .from('product')
        .select('id, productImage, productName, productPrice');
    //Search
    if (search.isNotEmpty) {
      response = response.ilike('productName', '%$search%');
    }

    return await response;
  }

  //Delete Product
  Future<void> deleteProduct(int productId) async {
    await supabase.from('product').delete().eq('id', productId);
  }
}
