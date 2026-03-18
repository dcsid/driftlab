import 'package:flutter/material.dart';

import '../widgets/aurora_scaffold.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuroraScaffold(
      child: Center(
        child: Text(
          'Route not found',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}
