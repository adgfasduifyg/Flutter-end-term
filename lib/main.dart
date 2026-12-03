import 'dart:async';

import 'package:flutter/material.dart';

import 'app/app_scope.dart';
import 'app/bootstrap.dart';
import 'app/haha_app.dart';
import 'l10n/l10n.dart';

/// Entry point. On Android it also runs without any screen (the engine is
/// started by the Application class and kept alive by the foreground
/// service), so nothing here may depend on a visible activity.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final AppServices services;
  final String initialRoute;
  try {
    services = await bootstrap();
    // Can fail too (database write): without runApp the screen stays blank.
    initialRoute = await HahaApp.resolveInitialRoute(services);
  } catch (error) {
    runApp(StartupErrorApp(error: error));
    return;
  }
  unawaited(HahaApp.startMessaging(services));
  runApp(HahaApp(services: services, initialRoute: initialRoute));
}

/// Shown only if the database or the secure storage cannot be opened.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  l10n.hahaCouldNotStart,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Text('$error', textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
