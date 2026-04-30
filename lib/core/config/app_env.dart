class AppEnv {
  const AppEnv._();

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://rppydzqbirdmssokbcwy.supabase.co',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJwcHlkenFiaXJkbXNzb2tiY3d5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzcwNTExOTcsImV4cCI6MjA5MjYyNzE5N30.Tg9Y0s1l5INqBiqUMuCbp5IpVY5O9diWK0wp0PlfC1c',
  );
  static const String authRedirectScheme = String.fromEnvironment(
    'AUTH_REDIRECT_SCHEME',
    defaultValue: 'tarifavcisi',
  );
  static const String authRedirectHost = String.fromEnvironment(
    'AUTH_REDIRECT_HOST',
    defaultValue: 'auth-callback',
  );

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static String get authRedirectUrl =>
      '$authRedirectScheme://$authRedirectHost/';

  static void validateOrThrow() {
    final List<String> missingKeys = <String>[
      if (supabaseUrl.isEmpty) 'SUPABASE_URL',
      if (supabaseAnonKey.isEmpty) 'SUPABASE_ANON_KEY',
    ];

    if (missingKeys.isEmpty) {
      return;
    }

    throw StateError(
      'Missing required dart defines: ${missingKeys.join(', ')}.\n'
      'Create config/supabase.local.json and run:\n'
      'flutter run --dart-define-from-file=config/supabase.local.json',
    );
  }
}
