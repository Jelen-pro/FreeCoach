import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/config/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final error = supabaseConfigError(supabaseUrl, supabaseKey);
  if (error != null) throw StateError(error);
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
  runApp(const FreeCoachApp());
}
