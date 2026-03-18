import 'package:flutter/widgets.dart';

import '../driftlab.dart';

class DriftLabFeatureGate extends StatelessWidget {
  const DriftLabFeatureGate({
    super.key,
    required this.flagKey,
    required this.child,
    this.fallback = const SizedBox.shrink(),
    this.defaultValue = false,
    this.client,
  });

  final String flagKey;
  final Widget child;
  final Widget fallback;
  final bool defaultValue;
  final DriftLab? client;

  @override
  Widget build(BuildContext context) {
    final driftLab = client ?? DriftLab.instance;

    return AnimatedBuilder(
      animation: driftLab,
      builder: (context, _) {
        final enabled = driftLab.isFeatureEnabled(
          flagKey,
          defaultValue: defaultValue,
        );
        return enabled ? child : fallback;
      },
    );
  }
}
