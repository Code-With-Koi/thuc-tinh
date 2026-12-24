import 'dart:io';

import 'package:flutter/services.dart';
import 'package:health/health.dart';

class HealthService {
  HealthService({Health? health}) : _health = health ?? Health();

  static const MethodChannel _activityRecognitionChannel =
      MethodChannel('com.cwk.thuc_tinh/activity_recognition');

  final Health _health;
  Future<void>? _configuration;

  Future<void> _ensureConfigured() => _configuration ??= _health.configure();

  Future<bool> requestPermission() async {
    final types = [HealthDataType.STEPS];
    try {
      await _ensureConfigured();
      if (!await _requestActivityRecognitionPermission()) return false;
      final requested = await _health.requestAuthorization(types);
      return requested;
    } catch (_) {
      return false;
    }
  }

  Future<int?> getTodaySteps() async {
    final types = [HealthDataType.STEPS];
    try {
      await _ensureConfigured();
      if (!await _hasActivityRecognitionPermission()) return null;

      final hasPermission = await _health.hasPermissions(types);
      if (hasPermission != true && !(Platform.isIOS && hasPermission == null)) {
        return null;
      }

      final now = DateTime.now();
      // AC2: Only count steps from 00:00:00 today
      final midnight = DateTime(now.year, now.month, now.day);

      final steps = await _health.getTotalStepsInInterval(midnight, now);
      return steps;
    } catch (_) {
      return null;
    }
  }

  Future<bool> _requestActivityRecognitionPermission() async {
    if (!Platform.isAndroid) return true;
    return await _activityRecognitionChannel.invokeMethod<bool>(
          'requestPermission',
        ) ??
        false;
  }

  Future<bool> _hasActivityRecognitionPermission() async {
    if (!Platform.isAndroid) return true;
    return await _activityRecognitionChannel.invokeMethod<bool>(
          'hasPermission',
        ) ??
        false;
  }
}
