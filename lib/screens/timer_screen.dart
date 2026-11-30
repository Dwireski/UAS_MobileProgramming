import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/notification_service.dart';
import '../state/cooking_timer_controller.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/motion_widgets.dart';

/// Halaman timer masak bergaya "Warm Culinary Editorial".
///
/// Timer dikelola oleh [CookingTimerController] sehingga tetap berjalan saat
/// pengguna meninggalkan halaman ini dan memberi notifikasi saat selesai.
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
    HapticFeedback.mediumImpact();
    await NotificationService.instance.requestPermission();
    _timer.start(
      Duration(minutes: _selectedMinutes),
      label: widget.label ?? 'Timer masak',
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Timer Masak')),
      body: ListenableBuilder(
        listenable: _timer,
        builder: (context, _) {
          final idle = _timer.isIdle;
          final finished = _timer.isFinished;
          final running = _timer.isRunning;
          final shown =
              idle ? Duration(minutes: _selectedMinutes) : _timer.remaining;
          final title =
              idle ? (widget.label ?? 'Pilih durasi memasak') : _timer.label;
          final ringColor =
              finished ? theme.colorScheme.error : c.terracotta;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              // Konteks Resep / Durasi
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: finished
                            ? theme.colorScheme.errorContainer
                            : c.blushTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        finished
                            ? Icons.alarm_on_rounded
                            : Icons.soup_kitchen_rounded,
                        color: ringColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              PulseGlow(
                                active: running || finished,
                                minScale: 0.78,
                                maxScale: 1.25,
                                duration: const Duration(milliseconds: 900),
                                child: Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: running
                                        ? c.terracotta
                                        : (finished
                                            ? theme.colorScheme.error
                                            : c.olive),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                running
                                    ? 'TIMER AKTIF'
                                    : (finished ? 'WAKTU HABIS' : 'SIAP MULAI'),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                  color: ringColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.headlineSmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              // Lingkaran Hitung Mundur
              Center(
                child: SizedBox(
                  width: 248,
                  height: 248,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      PulseGlow(
                        active: running || finished,
                        minScale: 0.94,
                        maxScale: 1.05,
                        child: Container(
                          margin: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                (finished ? theme.colorScheme.error : c.turmericTint)
                                    .withValues(alpha: finished ? 0.2 : 0.28),
                                c.blushTint.withValues(alpha: 0.14),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                          end: idle ? 1.0 : _timer.progress,
                        ),
                        duration: Duration(milliseconds: idle ? 220 : 450),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          return CircularProgressIndicator(
                            value: value,
                            strokeWidth: 12,
                            strokeCap: StrokeCap.round,
                            backgroundColor: c.surfaceHigh,
                            color: ringColor,
                          );
                        },
                      ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: c.oliveTint,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                finished
                                    ? 'Selesai'
                                    : (running
                                        ? 'Sedang Memasak'
                                        : 'Durasi'),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: c.olive,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              finished ? 'Selesai!' : formatDuration(shown),
                              style: theme.textTheme.displayLarge?.copyWith(
                                fontSize: 44,
                                fontWeight: FontWeight.w700,
                                color: finished
                                    ? theme.colorScheme.error
                                    : c.textPrimary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            if (!finished) ...[
                              const SizedBox(height: 4),
                              Text(
                                'MENIT : DETIK',
                                style: TextStyle(
                                  fontSize: 10,
                                  letterSpacing: 1.4,
                                  fontWeight: FontWeight.w700,
                                  color: c.textMuted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                switchInCurve: Curves.easeOutCubic,
                child: idle
                    ? Column(
                        key: const ValueKey('timer-idle'),
                        children: [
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
                                    HapticFeedback.selectionClick();
                                    setState(() => _selectedMinutes = minutes);
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: PressableScale(
                              child: FilledButton.icon(
                                onPressed: _start,
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: const Text('Mulai Memasak'),
                              ),
                            ),
                          ),
                        ],
                      )
                    : running
                        ? Column(
                            key: const ValueKey('timer-running'),
                            children: [
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  OutlinedButton(
                                    onPressed: () {
                                      HapticFeedback.selectionClick();
                                      _timer.addTime(
                                        const Duration(minutes: -1),
                                      );
                                    },
                                    child: const Text('-1 menit'),
                                  ),
                                  OutlinedButton(
                                    onPressed: () {
                                      HapticFeedback.selectionClick();
                                      _timer.addTime(
                                        const Duration(minutes: 1),
                                      );
                                    },
                                    child: const Text('+1 menit'),
                                  ),
                                  OutlinedButton(
                                    onPressed: () {
                                      HapticFeedback.selectionClick();
                                      _timer.addTime(
                                        const Duration(minutes: 5),
                                      );
                                    },
                                    child: const Text('+5 menit'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                child: PressableScale(
                                  child: FilledButton.tonalIcon(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: c.blushTint,
                                      foregroundColor: c.terracotta,
                                    ),
                                    onPressed: () {
                                      HapticFeedback.mediumImpact();
                                      _timer.stop();
                                    },
                                    icon: const Icon(Icons.stop_rounded),
                                    label: const Text('Batalkan Timer'),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : SizedBox(
                            key: const ValueKey('timer-finished'),
                            width: double.infinity,
                            child: PressableScale(
                              child: FilledButton.icon(
                                onPressed: () {
                                  HapticFeedback.mediumImpact();
                                  _timer.stop();
                                },
                                icon: const Icon(Icons.check_rounded),
                                label: const Text('Selesai'),
                              ),
                            ),
                          ),
              ),
              const SizedBox(height: 24),
              // Strip Info Fitur Timer & Tips Dapur
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.surfaceLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: c.turmericTint,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.tips_and_updates_outlined,
                            size: 18,
                            color: c.onTurmericTint,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Berjalan Akurat di Latar Belakang',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Anda dapat berpindah halaman atau menutup layar; banner status tetap tampil di Beranda dan notifikasi akan berbunyi saat waktu memasak usai.',
                      style: TextStyle(
                        fontSize: 12,
                        color: c.textSecondary,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Row(
                      children: [
                        _StatusBadge(
                          icon: Icons.notifications_active_outlined,
                          label: 'Notifikasi',
                        ),
                        SizedBox(width: 8),
                        _StatusBadge(
                          icon: Icons.vibration_rounded,
                          label: 'Getar',
                        ),
                        SizedBox(width: 8),
                        _StatusBadge(
                          icon: Icons.timelapse_rounded,
                          label: 'Latar Belakang',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: c.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: c.terracotta),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: c.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
