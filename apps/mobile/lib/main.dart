import 'package:flutter/material.dart';

import 'app/hilfe_app.dart';
import 'core/language/app_language.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLanguageController.instance.load();
  runApp(const HilfeApp(initialRoute: '/'));
}
