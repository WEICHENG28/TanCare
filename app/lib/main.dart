import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/app.dart';
import 'package:tancare/core/app_info.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/open_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerBundledLicenses();
  try {
    final db = await openAppDatabase();
    runApp(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const TanCareApp(),
      ),
    );
  } on Object {
    runApp(const DatabaseErrorApp());
  }
}
