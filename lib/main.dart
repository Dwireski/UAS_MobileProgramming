import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/main_shell.dart';
import 'screens/welcome_screen.dart';
import 'services/notification_service.dart';
import 'state/app_state.dart';
import 'state/cooking_timer_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final state = AppState.instance;
  await state.load();

  final notifications = NotificationService.instance;
  await notifications.init();

  // Timer masak: jadwalkan notifikasi saat dimulai, batalkan saat dihentikan,
  // dan beri getar serta bunyi bila selesai saat aplikasi sedang terbuka.
  final timer = CookingTimerController.instance;
  timer.onScheduled = (endAt, label) {
    notifications.scheduleTimerDone(endAt: endAt, label: label);
  };
  timer.onCancelled = notifications.cancelTimerDone;
  timer.onFinished = () {
    HapticFeedback.vibrate();
    SystemSound.play(SystemSoundType.alert);
  };

  if (state.reminderEnabled) {
    await notifications.scheduleDaily(
      hour: state.reminderHour,
      minute: state.reminderMinute,
    );
  }

  runApp(const DapurDuniaApp());
}

class DapurDuniaApp extends StatelessWidget {
  const DapurDuniaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        return MaterialApp(
          title: 'Dapur Dunia',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: state.themeMode,
          home: state.onboardingSeen
              ? const MainShell()
              : const WelcomeScreen(),
        );
      },
    );
  }
}
