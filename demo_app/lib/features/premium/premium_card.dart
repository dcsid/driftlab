import 'package:driftlab_sdk/driftlab_sdk.dart';
import 'package:flutter/material.dart';

import '../../widgets/section_card.dart';

class PremiumPromptCard extends StatelessWidget {
  const PremiumPromptCard({super.key});

  @override
  Widget build(BuildContext context) {
    return DriftLabExperimentBuilder(
      experimentKey: 'premium_prompt_visibility',
      builder: (context, variant, payload) {
        final showUpsell = payload?['show_upsell'] == true;
        if (!showUpsell) {
          return const SizedBox.shrink();
        }

        return SectionCard(
          eyebrow: 'Monetization Test',
          title: 'Unlock premium insight packs',
          subtitle:
              'This card exists only for the visible experiment variant and is still protected by a global feature flag.',
          accent: const Color(0xFFFF7A45),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Add cohort drill-downs, assignment overrides, and guardrail metrics for stakeholder demos.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              const SizedBox(width: 16),
              FilledButton(
                onPressed: () async {
                  await DriftLab.instance.trackEvent(
                    'premium_prompt_clicked',
                    properties: {'variant': variant ?? 'unknown'},
                  );
                },
                child: const Text('See premium'),
              ),
            ],
          ),
        );
      },
    );
  }
}
