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
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return ListenableBuilder(
      listenable: timer,
      builder: (context, _) {
        final idle = timer.isIdle;
        final finished = timer.isFinished;

        return AnimatedSize(
          duration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          child: AnimatedSwitcher(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 220),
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
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: finished
                                ? theme.colorScheme.error
                                    .withValues(alpha: 0.35)
                                : c.terracotta.withValues(alpha: 0.25),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              EditorialPageRoute<void>(
                                builder: (_) => const TimerScreen(),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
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
                                        duration: reduceMotion
                                            ? Duration.zero
                                            : const Duration(milliseconds: 360),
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
                                      Text(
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
                                      const SizedBox(height: 2),
                                      Text(
                                        finished
                                            ? 'Waktu habis. Ketuk untuk menutup.'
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
                                              : c.onBlushTint,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 36,
                                  height: 36,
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
