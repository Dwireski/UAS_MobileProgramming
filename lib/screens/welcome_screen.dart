import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';
import '../widgets/motion_widgets.dart';
import 'main_shell.dart';

/// Halaman Selamat Datang ringkas bertema "Warm Culinary Editorial".
///
/// Menampilkan foto hidangan penuh di bagian atas dengan emblem Dapur Dunia,
/// lengkungan halus menuju panel bawah berisi sambutan singkat dan aksi langsung
/// menuju Beranda atau Jelajah.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.isPreview = false});

  final bool isPreview;

  static const String _heroImageUrl =
      'https://www.themealdb.com/images/media/meals/wvpsxx1468256321.jpg';

  void _enterApp(BuildContext context, {int initialTab = 0}) {
    if (isPreview) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        EditorialPageRoute<void>(
          builder: (_) => MainShell(initialIndex: initialTab),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: c.canvas,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final heroHeight = (constraints.maxHeight * 0.56).clamp(240.0, 480.0);
          const archHeight = 36.0;

          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      _HeroHeader(
                        height: heroHeight,
                        imageUrl: _heroImageUrl,
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: -1,
                        child: ClipPath(
                          clipper: const _TopArchClipper(archHeight: archHeight),
                          child: Container(
                            height: archHeight + 2,
                            color: c.canvas,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(28, 8, 28, 32),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Selamat Datang',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineLarge?.copyWith(
                                fontSize: 30,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Temukan resep dari berbagai negara, simpan favorit, dan siapkan bahan belanja Anda.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: c.textSecondary,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 28),
                            SizedBox(
                              width: double.infinity,
                              child: PressableScale(
                                child: FilledButton(
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size(0, 50),
                                  ),
                                  onPressed: () {
                                    HapticFeedback.lightImpact();
                                    _enterApp(context, initialTab: 0);
                                  },
                                  child: Text(
                                    isPreview
                                        ? 'Kembali ke Aplikasi'
                                        : 'Buka Katalog Resep',
                                  ),
                                ),
                              ),
                            ),
                            if (!isPreview) ...[
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: PressableScale(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(0, 50),
                                      backgroundColor: c.card,
                                    ),
                                    onPressed: () {
                                      HapticFeedback.selectionClick();
                                      _enterApp(context, initialTab: 1);
                                    },
                                    child: const Text('Jelajahi Negara & Bahan'),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.height, required this.imageUrl});

  final double height;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final topPad = MediaQuery.of(context).padding.top;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              color: c.terracottaDeep,
            ),
          ),
          // Scrim gelap merata agar logo dan teks putih memenuhi kontras AA.
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.38),
                  Colors.black.withValues(alpha: 0.56),
                  Colors.black.withValues(alpha: 0.48),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24, topPad + 12, 24, 38),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: c.card,
                        shape: BoxShape.circle,
                        border: Border.all(color: c.border),
                      ),
                      child: Icon(
                        Icons.restaurant_menu_rounded,
                        size: 32,
                        color: c.terracotta,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Dapur Dunia',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.newsreader(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Katalog Resep Masakan',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.92),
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

class _TopArchClipper extends CustomClipper<Path> {
  const _TopArchClipper({required this.archHeight});

  final double archHeight;

  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, archHeight)
      ..quadraticBezierTo(
        size.width / 2,
        -archHeight * 0.6,
        size.width,
        archHeight,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant _TopArchClipper oldClipper) {
    return oldClipper.archHeight != archHeight;
  }
}
