import 'package:supabase_flutter/supabase_flutter.dart';

/// Public client configuration only. Never place a Supabase service-role key here.
const lightSupabaseUrl = 'https://xxmujuzfdmdmprdnhrvf.supabase.co';
const lightSupabasePublishableKey = 'sb_publishable_6M8RRB1J0ojyJLl1dcU8SA_Mbnd0fLx';

Future<void> initializeLightCloud() async {
  await Supabase.initialize(
    url: lightSupabaseUrl,
    publishableKey: lightSupabasePublishableKey,
  );
}

SupabaseClient get lightSupabase => Supabase.instance.client;
