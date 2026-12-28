import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0C1229),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Initialize local notifications gracefully (won't block app launch on errors).
  try {
    await NotificationService.instance.initialize();
  } catch (e) {
    debugPrint('Notification initialization skipped: $e');
  }

  runApp(const SleepSanctuaryApp());
}
