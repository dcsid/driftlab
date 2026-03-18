import 'package:driftlab_sdk/driftlab_sdk.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_state.dart';
import '../../widgets/aurora_scaffold.dart';
import '../../widgets/section_card.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final TextEditingController _goalController = TextEditingController(
    text: 'Launch stronger experiments',
  );

  final List<String> _energyOptions = const [
    'Balanced',
    'Sprint mode',
    'Gentle momentum',
  ];

  int _stepIndex = 0;
  String _selectedEnergy = 'Balanced';
  String _selectedReflection = 'Fast shipping';
  String _selectedCadence = '25 minute blocks';
  String _selectedExperimentStyle = 'Safe rollouts';

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DriftLabExperimentBuilder(
      experimentKey: 'onboarding_flow',
      builder: (context, variant, payload) {
        final totalSteps = (payload?['steps'] as num?)?.toInt() ?? 2;
        final style = payload?['style'] as String? ?? 'minimal';
        final stepCount = totalSteps < 2 ? 2 : totalSteps;
        final progress = (_stepIndex + 1) / stepCount;

        return AuroraScaffold(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Drift your product decisions with live experiments.',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    variant == 'B'
                        ? 'This guided setup adapts the demo flow to your product rhythm.'
                        : 'A compact setup gets you into the control plane fast.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 20),
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(999),
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFFFF7A45)),
                  ),
                  const SizedBox(height: 24),
                  _buildStepCard(
                    context: context,
                    style: style,
                    totalSteps: stepCount,
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      if (_stepIndex > 0)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _stepIndex -= 1;
                              });
                            },
                            child: const Text('Back'),
                          ),
                        ),
                      if (_stepIndex > 0) const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _handleNext(stepCount),
                          child: Text(
                            _stepIndex == stepCount - 1
                                ? 'Finish setup'
                                : 'Continue',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStepCard({
    required BuildContext context,
    required String style,
    required int totalSteps,
  }) {
    final content = switch (_stepIndex) {
      0 => _buildGoalStep(context, style: style),
      1 => _buildEnergyStep(context),
      2 => _buildReflectionStep(context),
      3 => _buildCadenceStep(context),
      _ => _buildExperimentStyleStep(context, totalSteps: totalSteps),
    };

    return SectionCard(
      eyebrow: 'Step ${_stepIndex + 1}',
      title: _stepTitle(totalSteps),
      subtitle: _stepSubtitle(totalSteps),
      child: content,
    );
  }

  Widget _buildGoalStep(BuildContext context, {required String style}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _goalController,
          decoration: const InputDecoration(
            labelText: 'What are you trying to improve?',
          ),
        ),
        const SizedBox(height: 16),
        Text(
          style == 'guided'
              ? 'Guided onboarding personalizes the rest of the demo around this goal.'
              : 'This goal becomes the hero focus card on the home screen.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildEnergyStep(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _energyOptions.map((option) {
        return ChoiceChip(
          label: Text(option),
          selected: _selectedEnergy == option,
          onSelected: (_) {
            setState(() {
              _selectedEnergy = option;
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildReflectionStep(BuildContext context) {
    const options = [
      'Fast shipping',
      'Better onboarding',
      'More conversion signal',
    ];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: options.map((option) {
        return ChoiceChip(
          label: Text(option),
          selected: _selectedReflection == option,
          onSelected: (_) {
            setState(() {
              _selectedReflection = option;
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildCadenceStep(BuildContext context) {
    const options = [
      '25 minute blocks',
      '45 minute deep work',
      'Short check-ins',
    ];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: options.map((option) {
        return ChoiceChip(
          label: Text(option),
          selected: _selectedCadence == option,
          onSelected: (_) {
            setState(() {
              _selectedCadence = option;
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildExperimentStyleStep(BuildContext context, {required int totalSteps}) {
    const options = [
      'Safe rollouts',
      'Bold iterations',
      'High-signal analytics',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: options.map((option) {
            return ChoiceChip(
              label: Text(option),
              selected: _selectedExperimentStyle == option,
              onSelected: (_) {
                setState(() {
                  _selectedExperimentStyle = option;
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Text(
          totalSteps > 4
              ? 'This extra guided step exists only in the multi-step variant.'
              : 'Compact onboarding skips extra setup to optimize completion.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  String _stepTitle(int totalSteps) {
    switch (_stepIndex) {
      case 0:
        return 'Pick the product goal';
      case 1:
        return 'Choose the energy profile';
      case 2:
        return 'What should improve first?';
      case 3:
        return 'Set your focus cadence';
      default:
        return totalSteps > 4 ? 'Tune the experimentation style' : 'Ready to launch';
    }
  }

  String _stepSubtitle(int totalSteps) {
    if (_stepIndex == totalSteps - 1) {
      return 'We will use these inputs to shape the demo app state and analytics context.';
    }
    return 'Each answer changes the story your recruiter demo will tell.';
  }

  Future<void> _handleNext(int totalSteps) async {
    if (_stepIndex < totalSteps - 1) {
      setState(() {
        _stepIndex += 1;
      });
      return;
    }

    ref.read(demoAppStateProvider).completeOnboarding(
          focusGoal: _goalController.text.trim().isEmpty
              ? 'Launch stronger experiments'
              : _goalController.text.trim(),
          energyPreference: _selectedEnergy,
        );

    await DriftLab.instance.trackEvent(
      'onboarding_completed',
      properties: {
        'energy': _selectedEnergy,
        'reflection': _selectedReflection,
        'cadence': _selectedCadence,
        'style': _selectedExperimentStyle,
      },
    );

    if (mounted) {
      context.go('/home');
    }
  }
}
