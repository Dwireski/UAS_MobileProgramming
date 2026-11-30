import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/motion_widgets.dart';
import 'main_shell.dart';

/// Halaman Selamat Datang bertema "Warm Culinary Editorial".
///
/// Ditampilkan saat aplikasi pertama kali dibuka, atau dapat dibuka ulang dari
/// Pengaturan untuk melihat ringkasan fitur aplikasi.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.isPreview = false});

  final bool isPreview;

  static const String _heroImageUrl =
      'https://www.themealdb.com/images/media/meals/wvpsxx1468256321.jpg';

  Future<void> _enterApp(BuildContext context) async {
    await AppState.instance.completeOnboarding();
    if (!context.mounted) return;
    if (isPreview) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        EditorialPageRoute<void>(builder: (_) => const MainShell()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _HeroBanner(
                    imageUrl: _heroImageUrl,
                    onSkip: () => _enterApp(context),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StaggeredEntrance(
                          delay: const Duration(milliseconds: 80),
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: c.oliveTint,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.eco_rounded,
                                  size: 16,
                                  color: c.olive,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Dapur Dunia',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: c.textPrimary,
                                ),
                              ),
                              Text(
                                '  •  Katalog Resep TheMealDB',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: c.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        StaggeredEntrance(
                          delay: const Duration(milliseconds: 140),
                          child: Text(
                            'Jelajahi Rasa Dunia,\nHadirkan di Meja Makan Anda',
                            style: theme.textTheme.headlineLarge?.copyWith(
                              height: 1.15,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        StaggeredEntrance(
                          delay: const Duration(milliseconds: 200),
                          child: Text(
                            'Telusuri ratusan resep autentik dari berbagai negara lewat TheMealDB API, simpan favorit Anda, susun daftar belanja otomatis, dan masak tepat waktu dengan timer latar belakang.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: c.textSecondary,
                              height: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        StaggeredEntrance(
                          delay: const Duration(milliseconds: 260),
                          child: _FeatureRow(
                            icon: Icons.public_rounded,
                            iconBg: c.turmericTint,
                            iconColor: c.onTurmericTint,
                            title: 'Jelajah Negara & Bahan',
                            subtitle:
                                'Filter resep berdasarkan negara asal maupun bahan dapur yang Anda miliki.',
                          ),
                        ),
                        const SizedBox(height: 10),
                        StaggeredEntrance(
                          delay: const Duration(milliseconds: 320),
                          child: _FeatureRow(
                            icon: Icons.shopping_bag_outlined,
                            iconBg: c.oliveTint,
                            iconColor: c.olive,
                            title: 'Daftar Belanja 1-Klik',
                            subtitle:
                                'Pilih dan masukkan bahan resep langsung ke daftar belanja tanpa duplikasi.',
                          ),
                        ),
                        const SizedBox(height: 10),
                        StaggeredEntrance(
                          delay: const Duration(milliseconds: 380),
                          child: _FeatureRow(
                            icon: Icons.timer_outlined,
                            iconBg: c.blushTint,
                            iconColor: c.terracotta,
                            title: 'Timer Masak & Pengingat Harian',
                            subtitle:
                                'Timer akurat di latar belakang lengkap dengan notifikasi selesai & pengingat jadwal.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
              decoration: BoxDecoration(
                color: c.canvas,
                border: Border(top: BorderSide(color: c.border)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: PressableScale(
                      child: FilledButton(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          _enterApp(context);
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              isPreview
                                  ? 'Kembali ke Aplikasi'
                                  : 'Mulai Eksplorasi Resep',
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Sumber data resmi TheMealDB API • Versi 2.0.0 (UAS)',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: c.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.imageUrl, required this.onSkip});

  final String imageUrl;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final topPad = MediaQuery.of(context).padding.top;

    return SizedBox(
      height: 280 + topPad,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(28)),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [c.terracotta, c.olive],
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.restaurant_menu_rounded,
                        size: 72,
                        color: Colors.white54,
                      ),
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.35),
                        Colors.black.withValues(alpha: 0.1),
                        Colors.black.withValues(alpha: 0.55),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: topPad + 12,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: c.card.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome, size: 14, color: c.turmeric),
                      const SizedBox(width: 6),
                      Text(
                        'Resep Autentik Dunia',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: c.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                PressableScale(
                  pressedScale: 0.94,
                  child: Material(
                    color: c.card.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      onTap: onSkip,
                      borderRadius: BorderRadius.circular(999),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Lewati',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: c.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: c.textPrimary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: StaggeredEntrance(
              delay: const Duration(milliseconds: 120),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: c.card.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: c.shadowColor,
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: c.blushTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.soup_kitchen_rounded,
                        color: c.terracotta,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'INSPIRASI DAPUR DUNIA',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: c.terracotta,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Data Resep Langsung dari TheMealDB',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: c.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surfaceLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: c.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
