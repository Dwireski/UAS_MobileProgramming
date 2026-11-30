import 'package:flutter/material.dart';

import '../services/notification_service.dart';
import '../state/cooking_timer_controller.dart';
import '../utils/format.dart';

/// Halaman timer masak dengan indikator lingkaran dan pilihan durasi.
///
/// Timer dikelola oleh [CookingTimerController] sehingga tetap berjalan saat
/// pengguna meninggalkan halaman ini, dan memberi notifikasi saat selesai.
class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key, this.label});

  /// Nama resep yang sedang dimasak (opsional).
  final String? label;

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  static const List<int> _presets = [5, 10, 15, 30, 45, 60];

  final CookingTimerController _timer = CookingTimerController.instance;
  int _selectedMinutes = 10;

  Future<void> _start() async {
    // Izin notifikasi diminta saat pertama kali timer dimulai.
    await NotificationService.instance.requestPermission();
    _timer.start(
      Duration(minutes: _selectedMinutes),
      label: widget.label ?? 'Timer masak',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Timer Masak')),
      body: ListenableBuilder(
        listenable: _timer,
        builder: (context, _) {
          final theme = Theme.of(context);
          final idle = _timer.isIdle;
          final finished = _timer.isFinished;
          final shown =
              idle ? Duration(minutes: _selectedMinutes) : _timer.remaining;
          final title =
              idle ? (widget.label ?? 'Pilih durasi memasak') : _timer.label;

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 24),
              Center(
                child: SizedBox(
                  width: 240,
                  height: 240,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: idle ? 1.0 : _timer.progress,
                        strokeWidth: 12,
                        backgroundColor: theme.colorScheme.secondaryContainer,
                        color: finished ? theme.colorScheme.error : null,
                      ),
                      Center(
                        child: Text(
                          finished ? 'Selesai!' : formatDuration(shown),
                          style: theme.textTheme.displayMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              if (idle) ...[
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final minutes in _presets)
                      ChoiceChip(
                        label: Text('$minutes menit'),
                        selected: _selectedMinutes == minutes,
                        onSelected: (_) {
                          setState(() => _selectedMinutes = minutes);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _start,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Mulai Memasak'),
                ),
              ],
              if (_timer.isRunning) ...[
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () =>
                          _timer.addTime(const Duration(minutes: -1)),
                      child: const Text('-1 menit'),
                    ),
                    OutlinedButton(
                      onPressed: () =>
                          _timer.addTime(const Duration(minutes: 1)),
                      child: const Text('+1 menit'),
                    ),
                    OutlinedButton(
                      onPressed: () =>
                          _timer.addTime(const Duration(minutes: 5)),
                      child: const Text('+5 menit'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                FilledButton.tonalIcon(
                  onPressed: _timer.stop,
                  icon: const Icon(Icons.stop),
                  label: const Text('Batalkan Timer'),
                ),
              ],
              if (finished)
                FilledButton.icon(
                  onPressed: _timer.stop,
                  icon: const Icon(Icons.check),
                  label: const Text('Selesai'),
                ),
            ],
          );
        },
      ),
    );
  }
}
