import 'package:supabase_flutter/supabase_flutter.dart';

class TransactionHistoryController {
  final SupabaseClient supabase = Supabase.instance.client;

  Future<List<dynamic>> fetchSales() async {
    try {
      final response = await supabase
          .from('sales')
          .select()
          .order('created_at', ascending: false);

      return response;
    } catch (e) {
      throw Exception('Gagal mengambil data transaksi: $e');
    }
  }
}
