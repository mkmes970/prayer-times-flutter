import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times/models/app_data.dart';
import 'package:prayer_times/models/app_settings.dart';
import 'package:prayer_times/models/prayer_schedule.dart';
import 'package:prayer_times/services/adhan_alarm_service.dart';
import 'package:prayer_times/services/local_repository.dart';
import 'package:prayer_times/services/prayer_summary_notification_service.dart';
import 'package:prayer_times/services/silent_mode_service.dart';
import 'package:prayer_times/state/prayer_controller.dart';

class _MemoryRepository extends LocalRepository {
  _MemoryRepository(this.data);

  AppData data;

  @override
  Future<AppData> load() async => data;

  @override
  Future<void> save(AppData value) async => data = value;
}

class _RecordingAlarms extends AdhanAlarmService {
  @override
  Future<void> synchronize(
    AppData data, {
    required bool requestPermissions,
    DateTime? now,
  }) async {}
}

class _RecordingSilentMode extends SilentModeService {
  _RecordingSilentMode({this.permissionGranted = true});

  final bool permissionGranted;
  bool permissionRequested = false;
  AppData? latest;

  @override
  bool get isSupported => true;

  @override
  Future<bool> requestPermission() async {
    permissionRequested = true;
    return permissionGranted;
  }

  @override
  Future<bool> synchronize(
    AppData data, {
    DateTime? now,
  }) async {
    latest = data;
    return data.selectedRegion != null;
  }
}

class _UnsupportedSummary extends PrayerSummaryNotificationService {
  @override
  bool get isSupported => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 10, 30, 4);
  final region = PrayerRegion(
    id: 'test-region',
    name: 'منطقة الاختبار',
    days: {
      '2026-10-30': PrayerTimes({
        'fajrFirst': '04:10',
        'fajrSecond': '05:50',
        'sunrise': '06:30',
        'dhuhr': '12:10',
        'asr': '15:00',
        'maghrib': '18:00',
        'isha': '19:30',
      }),
    },
  );

  PrayerController makeController(
    _MemoryRepository repository,
    _RecordingSilentMode silentMode,
  ) =>
      PrayerController(
        repository: repository,
        adhanAlarmService: _RecordingAlarms(),
        silentModeService: silentMode,
        prayerSummaryNotificationService: _UnsupportedSummary(),
        deviceNow: () => now,
      );

  AppData initialData() => AppData(
        regions: {region.id: region},
        selectedRegionId: region.id,
        settings: const AppSettings(),
      );

  test('enabling requests permission, saves setting, and syncs schedule',
      () async {
    final repository = _MemoryRepository(initialData());
    final silentMode = _RecordingSilentMode();
    final controller = makeController(repository, silentMode);
    await controller.initialize();

    await controller.setSilentModeEnabled(true);

    expect(silentMode.permissionRequested, isTrue);
    expect(controller.settings.silentModeEnabled, isTrue);
    expect(repository.data.settings.silentModeEnabled, isTrue);
    expect(silentMode.latest!.settings.silentModeEnabled, isTrue);
    await controller.disposeController();
  });

  test('denied system access leaves the preference disabled', () async {
    final repository = _MemoryRepository(initialData());
    final silentMode = _RecordingSilentMode(permissionGranted: false);
    final controller = makeController(repository, silentMode);
    await controller.initialize();

    await expectLater(
      controller.setSilentModeEnabled(true),
      throwsA(isA<StateError>()),
    );

    expect(controller.settings.silentModeEnabled, isFalse);
    expect(repository.data.settings.silentModeEnabled, isFalse);
    await controller.disposeController();
  });
}
