import 'package:flutter/widgets.dart';

import '../driftlab.dart';

class DriftLabVariantBuilder extends StatelessWidget {
  const DriftLabVariantBuilder({
    super.key,
    required this.experimentKey,
    required this.variantWidgets,
    this.fallback = const SizedBox.shrink(),
    this.client,
  });

  final String experimentKey;
  final Map<String, Widget> variantWidgets;
  final Widget fallback;
  final DriftLab? client;

  @override
  Widget build(BuildContext context) {
    final driftLab = client ?? DriftLab.instance;

    return AnimatedBuilder(
      animation: driftLab,
      builder: (context, _) {
        final assigned = driftLab.getVariant(experimentKey);
        if (assigned == null) {
          return fallback;
        }

        return variantWidgets[assigned] ?? fallback;
      },
    );
  }
}
