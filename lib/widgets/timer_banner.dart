import 'package:flutter/material.dart';

import '../screens/timer_screen.dart';
import '../state/cooking_timer_controller.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'motion_widgets.dart';

/// Banner status timer masak bergaya Blush Clay editorial.
///
/// Muncul halus di Beranda selama timer berjalan atau sudah selesai, dan
/// menutup mulus saat timer kembali idle.
class TimerBanner extends StatelessWidget {
  const TimerBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final timer = CookingTimerController.instance;
    final c = context.culinary;
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: timer,
      builder: (context, _) {
        final idle = timer.isIdle;
        final finished = timer.isFinished;

        return AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            child: idle
                ? const SizedBox.shrink(key: ValueKey('idle'))
                : Padding(
                    key: const ValueKey('active'),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: PressableScale(
                      child: Material(
                        color: finished
                            ? theme.colorScheme.errorContainer
                            : c.blushTint,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.of(context).push(
                              EditorialPageRoute<void>(
                                builder: (_) => const TimerScreen(),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: finished
                                    ? theme.colorScheme.error
                                        .withValues(alpha: 0.35)
                                    : c.terracotta.withValues(alpha: 0.22),
                              ),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 44,
                                  height: 44,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      TweenAnimationBuilder<double>(
                                        tween: Tween<double>(
                                          end: finished ? 1.0 : timer.progress,
                                        ),
                                        duration:
                                            const Duration(milliseconds: 400),
                                        builder: (context, value, _) {
                                          return CircularProgressIndicator(
                                            value: value,
                                            strokeWidth: 3.5,
                                            backgroundColor:
                                                c.card.withValues(alpha: 0.7),
                                            color: finished
                                                ? theme.colorScheme.error
                                                : c.terracotta,
                                          );
                                        },
                                      ),
                                      Icon(
                                        finished
                                            ? Icons.alarm_on_rounded
                                            : Icons.timer_rounded,
                                        size: 20,
                                        color: finished
                                            ? theme.colorScheme.error
                                            : c.terracotta,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              timer.label,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: finished
                                                    ? theme.colorScheme
                                                        .onErrorContainer
                                                    : c.textPrimary,
                                              ),
                                            ),
                                          ),
                                          if (!finished) ...[
                                            const SizedBox(width: 6),
                                            PulseGlow(
                                              active: true,
                                              minScale: 0.75,
                                              maxScale: 1.25,
                                              duration: const Duration(
                                                milliseconds: 900,
                                              ),
                                              child: Container(
                                                width: 7,
                                                height: 7,
                                                decoration: BoxDecoration(
                                                  color: c.terracotta,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        finished
                                            ? 'Selesai! Ketuk untuk menutup.'
                                            : 'Sisa ${formatDuration(timer.remaining)}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                          color: finished
                                              ? theme
                                                  .colorScheme.onErrorContainer
                                              : c.terracotta,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: c.card.withValues(alpha: 0.9),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 20,
                                    color: finished
                                        ? theme.colorScheme.error
                                        : c.terracotta,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }
}
