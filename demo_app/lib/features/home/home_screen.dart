import 'package:driftlab_sdk/driftlab_sdk.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_state.dart';
import '../../widgets/aurora_scaffold.dart';
import '../../widgets/section_card.dart';
import '../premium/premium_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(demoAppStateProvider);
    final newTimerEnabled = DriftLab.instance.isFeatureEnabled('new_timer_enabled');

    return AuroraScaffold(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          children: [
            GestureDetector(
              onLongPress: () => context.push('/debug'),
              child: _Header(state: state),
            ),
            const SizedBox(height: 18),
            SectionCard(
              eyebrow: 'Today',
              title: state.focusGoal,
              subtitle:
                  'Your demo app is now reading assignments from the DriftLab SDK and reacting in real time.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _MetricChip(
                        label: 'Completed',
                        value: '${state.completedSessions}/${state.totalSessions}',
                      ),
                      _MetricChip(
                        label: 'Energy',
                        value: state.energyPreference,
                      ),
                      _MetricChip(
                        label: 'User',
                        value: DriftLab.instance.userId.substring(
                          0,
                          DriftLab.instance.userId.length < 8
                              ? DriftLab.instance.userId.length
                              : 8,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  DriftLabExperimentBuilder(
                    experimentKey: 'home_cta_copy',
                    builder: (context, variant, payload) {
                      final cta = payload?['cta'] as String? ?? 'Start Today';
                      return FilledButton.icon(
                        onPressed: () async {
                          final plan = ref.read(demoAppStateProvider).addPlan(
                                title: variant == 'B'
                                    ? 'Growth sprint for onboarding wins'
                                    : 'Focus sprint for product polish',
                                minutes: newTimerEnabled ? 40 : 25,
                              );
                          await DriftLab.instance.trackEvent(
                            'task_created',
                            properties: {
                              'plan_id': plan.id,
                              'minutes': plan.minutes,
                              'cta_copy': cta,
                            },
                          );
                        },
                        icon: const Icon(Icons.auto_graph_rounded),
                        label: Text(cta),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            DriftLabFeatureGate(
              flagKey: 'premium_paywall_enabled',
              child: const PremiumPromptCard(),
            ),
            const SizedBox(height: 18),
            SectionCard(
              eyebrow: 'Focus Queue',
              title: newTimerEnabled ? 'Adaptive timer mode' : 'Classic session plan',
              subtitle: newTimerEnabled
                  ? 'A feature flag is turning on the redesigned timer framing in this card.'
                  : 'Flip the timer flag in the debug screen to preview a different experience.',
              child: Column(
                children: state.plans.map((plan) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _PlanTile(plan: plan),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),
            TextButton(
              onPressed: () => context.push('/debug'),
              child: const Text('Open debug controls'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.state});

  final DemoAppState state;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FocusLab',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'A Flutter demo app proving remote config, flags, analytics, and deterministic assignment.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Hidden menu'),
              Text(
                'Long press',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _PlanTile extends ConsumerWidget {
  const _PlanTile({required this.plan});

  final FocusPlan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plan.title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  '${plan.minutes} min • ${plan.energy}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (plan.completed)
            const Chip(label: Text('Logged'))
          else
            FilledButton(
              onPressed: () async {
                ref.read(demoAppStateProvider).completePlan(plan.id);
                await DriftLab.instance.trackEvent(
                  'session_completed',
                  properties: {'plan_id': plan.id, 'minutes': plan.minutes},
                );
              },
              child: const Text('Complete'),
            ),
        ],
      ),
    );
  }
}
