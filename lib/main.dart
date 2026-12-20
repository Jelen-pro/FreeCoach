import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/config/supabase_config.dart';
import 'features/auth/data/supabase_auth_repository.dart';
import 'features/nutrition/data/supabase_food_log_repository.dart';
import 'features/nutrition/domain/food_catalog.dart';
import 'features/onboarding/data/supabase_profile_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final error = supabaseConfigError(supabaseUrl, supabaseKey);
  if (error != null) throw StateError(error);
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
  runApp(
    FreeCoachApp(
      auth: SupabaseAuthRepository(),
      profiles: SupabaseProfileRepository(),
      foodLog: SupabaseFoodLogRepository(),
      catalog: await FoodCatalog.load(rootBundle),
    ),
  );
}
