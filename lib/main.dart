import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'database/database_service.dart';
import 'firebase_options.dart';
import 'services/notification/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await DatabaseService.initialize();

  await NotificationService.instance.initialize();

  runApp(const FinanceOSApp());
}