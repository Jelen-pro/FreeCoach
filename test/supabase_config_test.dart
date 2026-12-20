import 'package:flutter_test/flutter_test.dart';
import 'package:freecoach/core/config/supabase_config.dart';

void main() {
  test('accepts a project URL with a publishable or legacy anon key', () {
    const url = 'https://abc.supabase.co';
    expect(supabaseConfigError(url, 'sb_publishable_x'), isNull);
    expect(supabaseConfigError(url, 'eyJ.eyJyb2xlIjoiYW5vbiJ9.x'), isNull);
  });

  test('rejects missing values and secret keys', () {
    const url = 'https://abc.supabase.co';
    // Payload is {"role":"service_role"}.
    const serviceRole = 'eyJ.eyJyb2xlIjoic2VydmljZV9yb2xlIn0.x';
    expect(supabaseConfigError('', 'sb_publishable_x'), isNotNull);
    expect(supabaseConfigError(url, ''), isNotNull);
    expect(supabaseConfigError(url, 'sb_secret_x'), isNotNull);
    expect(supabaseConfigError(url, serviceRole), isNotNull);
  });
}
