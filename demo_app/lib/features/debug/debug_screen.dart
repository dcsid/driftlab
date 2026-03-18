import 'dart:convert';

import 'package:driftlab_sdk/driftlab_sdk.dart';
import 'package:flutter/material.dart';

import '../../widgets/aurora_scaffold.dart';
import '../../widgets/section_card.dart';

class DebugScreen extends StatefulWidget {
  const DebugScreen({super.key});

  @override
  State<DebugScreen> createState() => _DebugScreenState();
}

class _DebugScreenState extends State<DebugScreen> {
  final DriftLab _driftLab = DriftLab.instance;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _driftLab,
      builder: (context, _) {
        return AuroraScaffold(
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Debug Controls',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Use this screen to simulate variants, flip flags, refresh config, and inspect the event stream without touching the backend.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                SectionCard(
                  eyebrow: 'Actions',
                  title: 'Live controls',
                  subtitle: 'These controls are powered by the SDK override system.',
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton(
                        onPressed: () async {
                          await _driftLab.refreshConfig();
                        },
                        child: const Text('Refresh config'),
                      ),
                      OutlinedButton(
                        onPressed: () async {
                          await _driftLab.clearAllVariantOverrides();
                          await _driftLab.clearAllFlagOverrides();
                        },
                        child: const Text('Clear all overrides'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SectionCard(
                  eyebrow: 'Assignments',
                  title: 'Experiment overrides',
                  subtitle: 'Force the UI into any variant for recruiter demos.',
                  child: Column(
                    children: _driftLab.experimentKeys.map((experimentKey) {
                      final current = _driftLab.getVariant(experimentKey);
                      final variants = _driftLab.getVariantsForExperiment(experimentKey);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$experimentKey • assigned ${current ?? 'none'}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                ...variants.map((variantKey) {
                                  return ChoiceChip(
                                    label: Text(variantKey),
                                    selected: _driftLab.variantOverrides[experimentKey] == variantKey,
                                    onSelected: (_) async {
                                      await _driftLab.setVariantOverride(experimentKey, variantKey);
                                    },
                                  );
                                }),
                                ActionChip(
                                  label: const Text('Clear'),
                                  onPressed: () async {
                                    await _driftLab.clearVariantOverride(experimentKey);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 18),
                SectionCard(
                  eyebrow: 'Flags',
                  title: 'Feature flag overrides',
                  subtitle: 'This lets you demo kill switches and UI gates instantly.',
                  child: Column(
                    children: _driftLab.remoteFlags.entries.map((entry) {
                      final override = _driftLab.flagOverrides[entry.key];
                      final effective = override ?? entry.value;
                      return SwitchListTile(
                        value: effective,
                        contentPadding: EdgeInsets.zero,
                        title: Text(entry.key),
                        subtitle: Text(
                          override == null
                              ? 'Remote value ${entry.value}'
                              : 'Override active, remote value ${entry.value}',
                        ),
                        onChanged: (value) async {
                          await _driftLab.setFlagOverride(entry.key, value);
                        },
                        secondary: override == null
                            ? null
                            : IconButton(
                                onPressed: () async {
                                  await _driftLab.clearFlagOverride(entry.key);
                                },
                                icon: const Icon(Icons.restart_alt),
                              ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 18),
                SectionCard(
                  eyebrow: 'Recent events',
                  title: 'Event inspector',
                  subtitle: 'Every interaction below includes experiment context automatically.',
                  child: Column(
                    children: _driftLab.recentEvents.take(8).map((event) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.eventName,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              jsonEncode(event.experimentContext),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 18),
                SectionCard(
                  eyebrow: 'Config snapshot',
                  title: 'Current payload',
                  subtitle: 'This mirrors the last config fetched or restored from cache.',
                  child: SelectableText(
                    JsonEncoder.withIndent('  ').convert(
                      DriftLab.instance.getConfigSnapshot(),
                    ),
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
