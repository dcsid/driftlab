import 'package:flutter/widgets.dart';

import '../driftlab.dart';

typedef DriftLabExperimentWidgetBuilder = Widget Function(
  BuildContext context,
  String? variant,
  Map<String, dynamic>? payload,
);

class DriftLabExperimentBuilder extends StatelessWidget {
  const DriftLabExperimentBuilder({
    super.key,
    required this.experimentKey,
    required this.builder,
    this.client,
  });

  final String experimentKey;
  final DriftLabExperimentWidgetBuilder builder;
  final DriftLab? client;

  @override
  Widget build(BuildContext context) {
    final driftLab = client ?? DriftLab.instance;

    return AnimatedBuilder(
      animation: driftLab,
      builder: (context, _) {
        final variant = driftLab.getVariant(experimentKey);
        final payload = driftLab.getVariantPayload(experimentKey);
        return builder(context, variant, payload);
      },
    );
  }
}
