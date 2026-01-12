import 'package:supabase_flutter/supabase_flutter.dart';

class HistoryDetailController {
  final SupabaseClient supabase = Supabase.instance.client;

  Future<List<dynamic>> fetchSalesDetail(int salesId) async {
    try {
      final response = await supabase
          .from('salesProduct')
          .select('''
            quantity,
            subtotal,
            product (
              productName,
              productImage,
              productPrice
            )
          ''')
          .eq('idSales', salesId);

      return response;
    } catch (e) {
      throw Exception('Gagal mengambil detail transaksi: $e');
    }
  }
}
