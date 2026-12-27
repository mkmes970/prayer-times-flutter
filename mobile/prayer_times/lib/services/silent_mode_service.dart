import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/app_data.dart';
import 'silent_mode_schedule.dart';

class SilentModeService {
  SilentModeService({MethodChannel? channel})
      : _channel =
            channel ?? const MethodChannel('com.example.prayertimes/device');

  final MethodChannel _channel;

  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<bool> requestPermission() async {
    if (!isSupported) return false;
    return await _channel.invokeMethod<bool>('requestSilentModePermission') ??
        false;
  }

  Future<bool> synchronize(
    AppData data, {
    DateTime? now,
  }) async {
    if (!isSupported) return false;
    final events = data.settings.silentModeEnabled
        ? SilentModeSchedule.build(data, now: now ?? DateTime.now())
        : const <Map<String, Object>>[];
    await _channel.invokeMethod<void>('syncSilentModeSchedule', {
      'enabled': data.settings.silentModeEnabled,
      'events': events,
    });
    return events.isNotEmpty;
  }
}
