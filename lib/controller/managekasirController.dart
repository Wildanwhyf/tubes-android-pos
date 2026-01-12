import 'package:supabase_flutter/supabase_flutter.dart';

class managekasirController {
  final supabase = Supabase.instance.client;

  Future<List<dynamic>> fetchAccount({String search = ''}) async {
    var response = supabase
        .from('account')
        .select('id, name, password, role')
        .eq('role', 'kasir');

    //Search
    if (search.isNotEmpty) {
      response = response.ilike('name', '%$search%');
    }

    return await response;
  }

  //Delete Account
  Future<void> deleteAccount(int accountId) async {
      await supabase.from('account').delete().eq('id', accountId);
  }

  Future<String?> addKasir({
    required String name,
    required String password,
  }) async {
    if (name.trim().isEmpty) {
      return 'Nama kasir tidak boleh kosong';
    }

    if (password.trim().isEmpty) {
      return 'Password tidak boleh kosong';
    }

    try {
      await supabase.from('account').insert({
        'name': name.trim(),
        'password': password.trim(),
        'role': 'kasir',
      });

      return null;
    } catch (e) {
      return 'Gagal menambah kasir: $e';
    }
  }
}
