import 'package:supabase/supabase.dart';

import 'env.dart';

class SupabaseAdmin {
  static SupabaseClient? _client;

  static SupabaseClient get client {
    _client ??= SupabaseClient(
      Env.supabaseUrl,
      Env.supabaseServiceKey,
    );
    return _client!;
  }
}
