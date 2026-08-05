import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'database/database_service.dart';
import 'firebase_options.dart';
import 'services/home_widget_service.dart';
import 'services/notification/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Keep image memory bounded on low-RAM devices.
  final imageCache = PaintingBinding.instance.imageCache;
  imageCache.maximumSize = 50;
  imageCache.maximumSizeBytes = 30 << 20; // 30 MB

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await DatabaseService.initialize();

  await NotificationService.instance.initialize();

  // Fire-and-forget home widget sync (Android).
  // ignore: unawaited_futures
  HomeWidgetService.instance.update();

  runApp(const FinanceOSApp());
}
