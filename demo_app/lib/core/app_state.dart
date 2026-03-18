import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FocusPlan {
  const FocusPlan({
    required this.id,
    required this.title,
    required this.minutes,
    required this.energy,
    this.completed = false,
  });

  final String id;
  final String title;
  final int minutes;
  final String energy;
  final bool completed;

  FocusPlan copyWith({
    String? id,
    String? title,
    int? minutes,
    String? energy,
    bool? completed,
  }) {
    return FocusPlan(
      id: id ?? this.id,
      title: title ?? this.title,
      minutes: minutes ?? this.minutes,
      energy: energy ?? this.energy,
      completed: completed ?? this.completed,
    );
  }
}

class DemoAppState extends ChangeNotifier {
  bool _onboardingComplete = false;
  int _seed = 0;
  String _focusGoal = 'Ship with more confidence';
  String _energyPreference = 'Balanced';
  final List<FocusPlan> _plans = [
    const FocusPlan(
      id: 'starter-1',
      title: 'Morning focus block',
      minutes: 25,
      energy: 'Balanced',
    ),
  ];

  bool get onboardingComplete => _onboardingComplete;
  int get completedSessions => _plans.where((plan) => plan.completed).length;
  int get totalSessions => _plans.length;
  String get focusGoal => _focusGoal;
  String get energyPreference => _energyPreference;
  List<FocusPlan> get plans => List.unmodifiable(_plans);

  void completeOnboarding({
    required String focusGoal,
    required String energyPreference,
  }) {
    _onboardingComplete = true;
    _focusGoal = focusGoal;
    _energyPreference = energyPreference;
    notifyListeners();
  }

  FocusPlan addPlan({required String title, required int minutes}) {
    final plan = FocusPlan(
      id: 'plan-${_seed++}',
      title: title,
      minutes: minutes,
      energy: _energyPreference,
    );
    _plans.insert(0, plan);
    notifyListeners();
    return plan;
  }

  void completePlan(String id) {
    final index = _plans.indexWhere((plan) => plan.id == id);
    if (index == -1) {
      return;
    }
    _plans[index] = _plans[index].copyWith(completed: true);
    notifyListeners();
  }
}

final demoAppStateProvider = ChangeNotifierProvider<DemoAppState>((ref) {
  return DemoAppState();
});
