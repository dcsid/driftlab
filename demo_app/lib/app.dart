import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router.dart';
import 'core/theme.dart';

class DriftLabDemoApp extends ConsumerWidget {
  const DriftLabDemoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'DriftLab Demo',
      debugShowCheckedModeBanner: false,
      theme: buildDriftLabTheme(),
      routerConfig: router,
    );
  }
}
