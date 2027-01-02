import 'dart:io';

import 'package:flutter/services.dart';
import 'package:health/health.dart';

enum HealthPermissionStatus {
  granted,
  denied,
  providerInstallRequired,
  providerUnavailable,
  unavailable,
}

class HealthService {
  HealthService({Health? health}) : _health = health ?? Health();

  static const MethodChannel _activityRecognitionChannel = MethodChannel(
    'com.cwk.thuc_tinh/activity_recognition',
  );

  final Health _health;
  Future<void>? _configuration;

  Future<void> _ensureConfigured() => _configuration ??= _health.configure();

  Future<HealthConnectSdkStatus?> getHealthConnectSdkStatus() async {
    if (!Platform.isAndroid) return null;
    await _ensureConfigured();
    return _health.getHealthConnectSdkStatus();
  }

  Future<bool> requestPermission() async {
    final types = [HealthDataType.STEPS];
    try {
      await _ensureConfigured();
      final healthConnectStatus = await getHealthConnectSdkStatus();
      if (healthConnectStatus != null &&
          healthConnectStatus != HealthConnectSdkStatus.sdkAvailable) {
        return false;
      }
      if (!await _requestActivityRecognitionPermission()) return false;
      final requested = await _health.requestAuthorization(types);
      return requested;
    } catch (_) {
      return false;
    }
  }

  Future<HealthPermissionStatus> getPermissionStatus() async {
    final types = [HealthDataType.STEPS];
    try {
      await _ensureConfigured();
      if (Platform.isAndroid) {
        final healthConnectStatus = await getHealthConnectSdkStatus();
        if (healthConnectStatus ==
            HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired) {
          return HealthPermissionStatus.providerInstallRequired;
        }
        if (healthConnectStatus != HealthConnectSdkStatus.sdkAvailable) {
          return HealthPermissionStatus.providerUnavailable;
        }
      }
      if (!await _hasActivityRecognitionPermission()) {
        return HealthPermissionStatus.denied;
      }

      final hasPermission = await _health.hasPermissions(types);
      if (hasPermission == true || (Platform.isIOS && hasPermission == null)) {
        return HealthPermissionStatus.granted;
      }
      return HealthPermissionStatus.denied;
    } catch (_) {
      return HealthPermissionStatus.unavailable;
    }
  }

  Future<void> installHealthConnect() async {
    if (Platform.isAndroid) await _health.installHealthConnect();
  }

  Future<int?> getTodaySteps() async {
    if (await getPermissionStatus() != HealthPermissionStatus.granted) {
      return null;
    }

    final now = DateTime.now();
    // AC2: Only count steps from 00:00:00 today
    final midnight = DateTime(now.year, now.month, now.day);
    return _health.getTotalStepsInInterval(midnight, now);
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
