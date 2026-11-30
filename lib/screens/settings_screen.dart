import 'package:flutter/material.dart';

import '../services/notification_service.dart';
import '../state/app_state.dart';
import '../utils/format.dart';
import 'about_screen.dart';
import 'shopping_list_screen.dart';
import 'timer_screen.dart';

/// Halaman pengaturan: tema, pengingat harian, uji notifikasi, dan pintasan.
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

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListenableBuilder(
        listenable: _state,
        builder: (context, _) {
          return ListView(
            children: [
              const _SectionTitle('Tampilan'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(value: ThemeMode.light, label: Text('Terang')),
                    ButtonSegment(value: ThemeMode.dark, label: Text('Gelap')),
                    ButtonSegment(value: ThemeMode.system, label: Text('Sistem')),
                  ],
                  selected: {_state.themeMode},
                  onSelectionChanged: (selection) {
                    _state.setThemeMode(selection.first);
                  },
                ),
              ),
              const SizedBox(height: 8),
              const _SectionTitle('Notifikasi'),
              SwitchListTile(
                secondary: const Icon(Icons.notifications_active_outlined),
                title: const Text('Pengingat masak harian'),
                subtitle: Text(
                  supported
                      ? 'Pengingat dikirim setiap hari dan isinya mengikuti '
                          'waktu makan.'
                      : 'Notifikasi hanya didukung di Android dan iOS.',
                ),
                value: _state.reminderEnabled,
                onChanged: supported ? _toggleReminder : null,
              ),
              ListTile(
                leading: const Icon(Icons.schedule),
                title: const Text('Jam pengingat'),
                subtitle: Text(
                  formatTime(_state.reminderHour, _state.reminderMinute),
                ),
                enabled: supported && _state.reminderEnabled,
                onTap: _pickTime,
              ),
              ListTile(
                leading: const Icon(Icons.notification_add_outlined),
                title: const Text('Uji notifikasi'),
                subtitle: const Text('Kirim notifikasi sekarang juga.'),
                enabled: supported,
                onTap: _sendTest,
              ),
              ListTile(
                leading: const Icon(Icons.alarm),
                title: const Text('Alarm presisi'),
                subtitle: const Text(
                  'Agar timer masak berbunyi tepat waktu (Android 12+).',
                ),
                enabled: supported,
                onTap: _notifications.requestExactAlarmPermission,
              ),
              const SizedBox(height: 8),
              const _SectionTitle('Pintasan'),
              ListTile(
                leading: const Icon(Icons.timer_outlined),
                title: const Text('Timer Masak'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _open(const TimerScreen()),
              ),
              ListTile(
                leading: const Icon(Icons.shopping_cart_outlined),
                title: const Text('Daftar Belanja'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _open(const ShoppingListScreen()),
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Tentang dan Perubahan Versi'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _open(const AboutScreen()),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}
