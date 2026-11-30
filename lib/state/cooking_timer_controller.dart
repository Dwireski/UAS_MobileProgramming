import 'dart:async';

import 'package:flutter/foundation.dart';

/// Pengendali timer masak yang tetap berjalan meskipun pengguna berpindah
/// halaman.
///
/// Sisa waktu dihitung dari waktu target (`_endAt`) dibandingkan jam saat ini,
/// bukan dari pengurangan detik per tick. Dengan cara ini hitungan tetap akurat
/// walaupun aplikasi sempat berada di latar belakang.
class CookingTimerController extends ChangeNotifier {
  CookingTimerController({DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  /// Instance tunggal yang dipakai seluruh aplikasi.
  static final CookingTimerController instance = CookingTimerController();

  final DateTime Function() _clock;

  /// Dipanggil saat timer dimulai atau waktunya diubah, untuk menjadwalkan
  /// notifikasi saat timer selesai.
  void Function(DateTime endAt, String label)? onScheduled;

  /// Dipanggil saat timer dibatalkan atau ditutup, untuk membatalkan notifikasi.
  void Function()? onCancelled;

  /// Dipanggil sekali saat hitungan mundur mencapai nol (getar dan bunyi).
  void Function()? onFinished;

  Timer? _ticker;
  DateTime? _endAt;
  Duration _total = Duration.zero;
  Duration _remaining = Duration.zero;
  String _label = '';
  bool _finished = false;

  bool get isRunning => _endAt != null && !_finished;
  bool get isFinished => _finished;
  bool get isIdle => _endAt == null;
  Duration get total => _total;
  Duration get remaining => _remaining;
  String get label => _label;

  /// Sisa waktu dibanding durasi total, antara 0.0 dan 1.0.
  double get progress {
    if (_total.inMilliseconds == 0) return 0;
    return (_remaining.inMilliseconds / _total.inMilliseconds).clamp(0.0, 1.0);
  }

  void start(Duration duration, {String label = 'Timer masak'}) {
    if (duration <= Duration.zero) return;
    _ticker?.cancel();
    _total = duration;
    _remaining = duration;
    _label = label;
    _finished = false;
    _endAt = _clock().add(duration);
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => tick());
    onScheduled?.call(_endAt!, _label);
    notifyListeners();
  }

  /// Menambah atau mengurangi waktu saat timer sedang berjalan.
  void addTime(Duration delta) {
    final end = _endAt;
    if (end == null || _finished) return;
    _endAt = end.add(delta);
    _total += delta;
    if (_total < _remaining) _total = _remaining;
    tick();
    if (isRunning) onScheduled?.call(_endAt!, _label);
  }

  /// Memperbarui sisa waktu. Dipanggil otomatis oleh timer internal.
  @visibleForTesting
  void tick() {
    final end = _endAt;
    if (end == null || _finished) return;
    final left = end.difference(_clock());
    if (left <= Duration.zero) {
      _finish();
    } else {
      _remaining = left;
      notifyListeners();
    }
  }

  void _finish() {
    _ticker?.cancel();
    _ticker = null;
    _remaining = Duration.zero;
    _finished = true;
    onFinished?.call();
    notifyListeners();
  }

  /// Membatalkan timer yang berjalan atau menutup timer yang sudah selesai.
  void stop() {
    _ticker?.cancel();
    _ticker = null;
    _endAt = null;
    _finished = false;
    _total = Duration.zero;
    _remaining = Duration.zero;
    onCancelled?.call();
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
