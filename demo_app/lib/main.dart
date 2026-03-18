import 'package:driftlab_sdk/driftlab_sdk.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await DriftLab.instance.initialize(
    baseUrl: const String.fromEnvironment(
      'DRIFTLAB_API',
      defaultValue: 'http://localhost:8000',
    ),
    appVersion: '0.1.0',
  );

  await DriftLab.instance.trackEvent('app_opened');

  runApp(const ProviderScope(child: DriftLabDemoApp()));
}
