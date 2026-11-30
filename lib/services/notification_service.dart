import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../utils/meal_time.dart';

/// Pembungkus `flutter_local_notifications` untuk pengingat harian, notifikasi
/// timer selesai, dan notifikasi uji.
///
/// Notifikasi hanya didukung di Android dan iOS. Pada platform lain, seluruh
/// method aman dipanggil dan tidak melakukan apa pun.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const int _dailyId = 100;
  static const int _timerId = 200;
  static const int _testId = 300;

  static const NotificationDetails _reminderDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'dapur_dunia_reminder',
      'Pengingat memasak',
      channelDescription: 'Pengingat harian untuk mencari ide masakan.',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  static const NotificationDetails _timerDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'dapur_dunia_timer',
      'Timer masak',
      channelDescription: 'Pemberitahuan saat timer masak selesai.',
      importance: Importance.max,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> init() async {
    if (!isSupported || _ready) return;
    try {
      tzdata.initializeTimeZones();
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      );
      await _plugin.initialize(settings);
      _ready = true;
    } on Exception catch (e) {
      debugPrint('Gagal menginisialisasi notifikasi: $e');
    }
  }

  /// Meminta izin menampilkan notifikasi. Mengembalikan true bila diizinkan.
  Future<bool> requestPermission() async {
    if (!_ready) return false;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        final granted = await android.requestNotificationsPermission();
        return granted ?? false;
      }
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) {
        final granted = await ios.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
      return true;
    } on Exception catch (e) {
      debugPrint('Gagal meminta izin notifikasi: $e');
      return false;
    }
  }

  /// Membuka layar izin "alarm presisi" Android 12+ agar timer berbunyi
  /// tepat waktu.
  Future<void> requestExactAlarmPermission() async {
    if (!_ready) return;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestExactAlarmsPermission();
    } on Exception catch (e) {
      debugPrint('Gagal meminta izin alarm presisi: $e');
    }
  }

  /// Menampilkan notifikasi seketika untuk menguji izin dan channel.
  Future<void> showTest() async {
    if (!_ready) return;
    try {
      await _plugin.show(
        _testId,
        'Dapur Dunia',
        'Notifikasi berfungsi dengan baik.',
        _reminderDetails,
      );
    } on Exception catch (e) {
      debugPrint('Gagal menampilkan notifikasi uji: $e');
    }
  }

  /// Menjadwalkan pengingat yang berulang setiap hari pada jam yang dipilih.
  /// Isi notifikasi menyesuaikan waktu makan pada jam tersebut.
  Future<void> scheduleDaily({required int hour, required int minute}) async {
    if (!_ready) return;
    try {
      await _plugin.cancel(_dailyId);
      final suggestion = MealTimeSuggestion.forHour(hour);
      await _plugin.zonedSchedule(
        _dailyId,
        suggestion.reminderTitle,
        suggestion.reminderBody,
        _nextInstance(hour, minute),
        _reminderDetails,
        androidScheduleMode: await _scheduleMode(),
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } on Exception catch (e) {
      debugPrint('Gagal menjadwalkan pengingat harian: $e');
    }
  }

  Future<void> cancelDaily() async {
    if (!_ready) return;
    try {
      await _plugin.cancel(_dailyId);
    } on Exception catch (e) {
      debugPrint('Gagal membatalkan pengingat harian: $e');
    }
  }

  /// Menjadwalkan notifikasi pada saat timer masak selesai.
  Future<void> scheduleTimerDone({
    required DateTime endAt,
    required String label,
  }) async {
    if (!_ready) return;
    try {
      await _plugin.cancel(_timerId);
      if (!endAt.isAfter(DateTime.now())) return;
      await _plugin.zonedSchedule(
        _timerId,
        'Timer selesai!',
        '$label sudah selesai. Waktunya mengangkat masakan Anda.',
        tz.TZDateTime.from(endAt, tz.UTC),
        _timerDetails,
        androidScheduleMode: await _scheduleMode(),
      );
    } on Exception catch (e) {
      debugPrint('Gagal menjadwalkan notifikasi timer: $e');
    }
  }

  Future<void> cancelTimerDone() async {
    if (!_ready) return;
    try {
      await _plugin.cancel(_timerId);
    } on Exception catch (e) {
      debugPrint('Gagal membatalkan notifikasi timer: $e');
    }
  }

  /// Instan berikutnya untuk pukul [hour]:[minute] (hari ini bila belum lewat,
  /// selain itu besok).
  ///
  /// Waktu diwakili dalam UTC karena yang dijadwalkan adalah saat yang sama
  /// persis. Wilayah Indonesia tidak memakai waktu musim panas, sehingga
  /// pengulangan harian tetap jatuh pada jam lokal yang sama.
  tz.TZDateTime _nextInstance(int hour, int minute) {
    final now = DateTime.now();
    var next = DateTime(now.year, now.month, now.day, hour, minute);
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
    return tz.TZDateTime.from(next, tz.UTC);
  }

  /// Memakai alarm presisi bila diizinkan, selain itu alarm biasa.
  Future<AndroidScheduleMode> _scheduleMode() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return AndroidScheduleMode.inexactAllowWhileIdle;
    final canExact = await android.canScheduleExactNotifications() ?? false;
    return canExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }
}
