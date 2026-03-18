import 'dart:io';

import 'package:dio/dio.dart';

import '../models/driftlab_event_model.dart';

class EventTracker {
  EventTracker(this._dio, {String? appVersion}) : _appVersion = appVersion;

  final Dio _dio;
  final String? _appVersion;

  final List<DriftLabEventModel> _queue = [];
  final List<DriftLabEventModel> _recentEvents = [];
  bool _isFlushing = false;

  List<DriftLabEventModel> get recentEvents => List.unmodifiable(_recentEvents);

  Future<void> track({
    required String userId,
    required String eventName,
    required Map<String, dynamic> properties,
    required Map<String, dynamic> experimentContext,
  }) async {
    final event = DriftLabEventModel(
      userId: userId,
      eventName: eventName,
      timestamp: DateTime.now().toUtc(),
      properties: properties,
      experimentContext: experimentContext,
      platform: Platform.isIOS ? 'ios' : 'android',
      appVersion: _appVersion,
    );

    _queue.add(event);
    _recentEvents.insert(0, event);
    if (_recentEvents.length > 100) {
      _recentEvents.removeLast();
    }

    await flush();
  }

  Future<void> flush() async {
    if (_isFlushing || _queue.isEmpty) {
      return;
    }

    _isFlushing = true;
    final batch = List<DriftLabEventModel>.from(_queue);

    try {
      await _dio.post<void>(
        '/events',
        data: {
          'events': batch.map((event) => event.toJson()).toList(),
        },
      );
      _queue.removeRange(0, batch.length);
    } catch (_) {
      // Keep queue for best-effort retry on next track/flush.
    } finally {
      _isFlushing = false;
    }
  }
}
