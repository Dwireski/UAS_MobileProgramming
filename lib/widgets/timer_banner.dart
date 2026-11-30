import 'package:flutter/material.dart';

import '../screens/timer_screen.dart';
import '../state/cooking_timer_controller.dart';
import '../utils/format.dart';

/// Banner status timer masak. Muncul di halaman utama selama timer berjalan
/// atau sudah selesai, dan hilang saat tidak ada timer aktif.
class TimerBanner extends StatelessWidget {
  const TimerBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final timer = CookingTimerController.instance;
    return ListenableBuilder(
      listenable: timer,
      builder: (context, _) {
        if (timer.isIdle) return const SizedBox.shrink();
        final finished = timer.isFinished;
        final scheme = Theme.of(context).colorScheme;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          child: Card(
            margin: EdgeInsets.zero,
            color: finished ? scheme.errorContainer : scheme.primaryContainer,
            child: ListTile(
              dense: true,
              leading: Icon(finished ? Icons.alarm_on : Icons.timer_outlined),
              title: Text(timer.label),
              subtitle: Text(
                finished
                    ? 'Selesai! Ketuk untuk menutup.'
                    : 'Sisa ${formatDuration(timer.remaining)}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const TimerScreen(),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
