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
  int _adjustValue = 10;

  Future<void> _start() async {
    HapticFeedback.mediumImpact();
    _adjustValue = _selectedMinutes;
    await NotificationService.instance.requestPermission();
    _timer.start(
      Duration(minutes: _selectedMinutes),
      label: widget.label ?? 'Timer masak',
    );
  }

  void _adjustRunningTime(int deltaMinutes) {
    HapticFeedback.selectionClick();
    setState(() => _adjustValue += deltaMinutes);
    _timer.addTime(Duration(minutes: deltaMinutes));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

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
          final statusText = running
              ? 'Sedang berjalan'
              : (finished ? 'Waktu habis' : 'Siap dimulai');

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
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
                        color: finished
                            ? theme.colorScheme.onErrorContainer
                            : c.onBlushTint,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            statusText,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: ringColor,
                            ),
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
              Center(
                child: SizedBox(
                  width: 244,
                  height: 244,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                          end: idle ? 1.0 : _timer.progress,
                        ),
                        duration: reduceMotion
                            ? Duration.zero
                            : Duration(milliseconds: idle ? 200 : 400),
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
                            EditorialSwitcher(
                              alignment: Alignment.center,
                              child: finished
                                  ? Text(
                                      'Selesai!',
                                      key: const ValueKey('done-text'),
                                      style: theme.textTheme.displayLarge
                                          ?.copyWith(
                                        fontSize: 44,
                                        fontWeight: FontWeight.w700,
                                        color: theme.colorScheme.error,
                                      ),
                                    )
                                  : RollingNumber(
                                      key: const ValueKey('clock-text'),
                                      value: idle
                                          ? _selectedMinutes
                                          : _adjustValue,
                                      text: formatDuration(shown),
                                      style: theme.textTheme.displayLarge
                                          ?.copyWith(
                                        fontSize: 44,
                                        fontWeight: FontWeight.w700,
                                        color: c.textPrimary,
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              finished ? 'Ketuk Selesai di bawah' : 'Menit : Detik',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: c.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              AnimatedSwitcher(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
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
                                    onPressed: () => _adjustRunningTime(-1),
                                    child: const Text('-1 menit'),
                                  ),
                                  OutlinedButton(
                                    onPressed: () => _adjustRunningTime(1),
                                    child: const Text('+1 menit'),
                                  ),
                                  OutlinedButton(
                                    onPressed: () => _adjustRunningTime(5),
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
                                      foregroundColor: c.onBlushTint,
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
              const SizedBox(height: 16),
              Text(
                'Timer tetap berjalan saat Anda berpindah halaman atau mengunci layar, dan notifikasi akan muncul saat waktu habis.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: c.textMuted,
                  height: 1.45,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
