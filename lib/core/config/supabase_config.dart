import 'dart:convert';

// Filled in by --dart-define-from-file=env.json.
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

/// Why this configuration can't be used, or null if it can.
String? supabaseConfigError(String url, String key) {
  if (url.isEmpty || key.isEmpty) {
    return 'Supabase is not configured. Copy env.example.json to env.json, '
        'fill it in, and run with --dart-define-from-file=env.json';
  }
  // A secret key bypasses Row Level Security and must never ship in the app.
  if (key.startsWith('sb_secret_') || _isServiceRoleJwt(key)) {
    return 'SUPABASE_PUBLISHABLE_KEY holds a secret key. '
        'Use the publishable key, and rotate the secret one.';
  }
  return null;
}

bool _isServiceRoleJwt(String key) {
  final parts = key.split('.');
  if (parts.length != 3) return false;
  try {
    final payload = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
    return payload.contains('"service_role"');
  } on FormatException {
    return false;
  }
}
