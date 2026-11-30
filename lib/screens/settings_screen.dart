import 'package:flutter/material.dart';

import '../services/notification_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'about_screen.dart';
import 'shopping_list_screen.dart';
import 'timer_screen.dart';
import 'welcome_screen.dart';

/// Halaman pengaturan bergaya "Warm Culinary Editorial":
/// tema, pengingat harian, uji notifikasi, alarm presisi, dan pintasan fitur.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AppState _state = AppState.instance;
  final NotificationService _notifications = NotificationService.instance;

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> _toggleReminder(bool enabled) async {
    if (!enabled) {
      await _state.setReminder(enabled: false);
      await _notifications.cancelDaily();
      return;
    }

    final granted = await _notifications.requestPermission();
    if (!mounted) return;
    if (!granted) {
      _showMessage(
        'Izin notifikasi ditolak. Aktifkan lewat pengaturan perangkat.',
      );
      return;
    }

    await _state.setReminder(enabled: true);
    await _notifications.scheduleDaily(
      hour: _state.reminderHour,
      minute: _state.reminderMinute,
    );
    if (!mounted) return;
    _showMessage(
      'Pengingat aktif setiap hari pukul '
      '${formatTime(_state.reminderHour, _state.reminderMinute)}.',
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _state.reminderHour,
        minute: _state.reminderMinute,
      ),
    );
    if (picked == null) return;
    await _state.setReminder(hour: picked.hour, minute: picked.minute);
    if (_state.reminderEnabled) {
      await _notifications.scheduleDaily(
        hour: picked.hour,
        minute: picked.minute,
      );
    }
  }

  Future<void> _sendTest() async {
    final granted = await _notifications.requestPermission();
    if (!mounted) return;
    if (!granted) {
      _showMessage('Izin notifikasi belum diberikan.');
      return;
    }
    await _notifications.showTest();
    if (!mounted) return;
    _showMessage('Notifikasi uji dikirim.');
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final supported = _notifications.isSupported;
    final c = context.culinary;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListenableBuilder(
        listenable: _state,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                'APLIKASI',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: c.terracotta,
                  letterSpacing: 0.9,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text('Tampilan', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.border),
                ),
                child: SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(value: ThemeMode.light, label: Text('Terang')),
                    ButtonSegment(value: ThemeMode.dark, label: Text('Gelap')),
                    ButtonSegment(
                        value: ThemeMode.system, label: Text('Sistem')),
                  ],
                  selected: {_state.themeMode},
                  onSelectionChanged: (selection) {
                    _state.setThemeMode(selection.first);
                  },
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'KEBIASAAN MEMASAK',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: c.olive,
                  letterSpacing: 0.9,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text('Notifikasi', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 10),
              Material(
                color: c.card,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: c.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: Icon(
                        Icons.notifications_active_outlined,
                        color: c.terracotta,
                      ),
                      title: const Text(
                        'Pengingat masak harian',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        supported
                            ? 'Pengingat dikirim setiap hari dan isinya mengikuti '
                                'waktu makan.'
                            : 'Notifikasi hanya didukung di Android dan iOS.',
                        style: const TextStyle(fontSize: 12),
                      ),
                      value: _state.reminderEnabled,
                      onChanged: supported ? _toggleReminder : null,
                    ),
                    Divider(height: 1, color: c.border),
                    ListTile(
                      leading: Icon(Icons.schedule_rounded, color: c.olive),
                      title: const Text(
                        'Jam pengingat',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        formatTime(_state.reminderHour, _state.reminderMinute),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: c.terracotta,
                        ),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: c.blushTint,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          formatTime(
                              _state.reminderHour, _state.reminderMinute),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: c.terracotta,
                          ),
                        ),
                      ),
                      enabled: supported && _state.reminderEnabled,
                      onTap: _pickTime,
                    ),
                    Divider(height: 1, color: c.border),
                    ListTile(
                      leading: Icon(
                        Icons.notification_add_outlined,
                        color: c.terracotta,
                      ),
                      title: const Text(
                        'Uji notifikasi',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Kirim notifikasi sekarang juga.',
                        style: TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      enabled: supported,
                      onTap: _sendTest,
                    ),
                    Divider(height: 1, color: c.border),
                    ListTile(
                      leading: Icon(Icons.alarm_rounded, color: c.turmeric),
                      title: const Text(
                        'Alarm presisi',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Agar timer masak berbunyi tepat waktu (Android 12+).',
                        style: TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      enabled: supported,
                      onTap: _notifications.requestExactAlarmPermission,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text('Pintasan', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 10),
              Material(
                color: c.card,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: c.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.timer_outlined, color: c.terracotta),
                      title: const Text(
                        'Timer Masak',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _open(const TimerScreen()),
                    ),
                    Divider(height: 1, color: c.border),
                    ListTile(
                      leading: Icon(
                        Icons.shopping_cart_outlined,
                        color: c.olive,
                      ),
                      title: const Text(
                        'Daftar Belanja',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _open(const ShoppingListScreen()),
                    ),
                    Divider(height: 1, color: c.border),
                    ListTile(
                      leading: Icon(
                        Icons.waving_hand_outlined,
                        color: c.turmeric,
                      ),
                      title: const Text(
                        'Layar Selamat Datang',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _open(const WelcomeScreen(isPreview: true)),
                    ),
                    Divider(height: 1, color: c.border),
                    ListTile(
                      leading: Icon(Icons.info_outline_rounded, color: c.olive),
                      title: const Text(
                        'Tentang dan Perubahan Versi',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _open(const AboutScreen()),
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
