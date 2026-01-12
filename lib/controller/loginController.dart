import 'package:supabase_flutter/supabase_flutter.dart';

class LoginController {
  final SupabaseClient supabase = Supabase.instance.client;

  Future<String> login({
    required String username,
    required String password,
  }) async {
    final data = await supabase
        .from('account')
        .select('role')
        .eq('name', username)
        .eq('password', password);

    if (data.isEmpty) {
      throw Exception('Username atau password salah');
    }

    return data[0]['role'];
  }
}
