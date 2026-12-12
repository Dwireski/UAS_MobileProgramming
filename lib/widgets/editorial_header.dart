import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../screens/settings_screen.dart';
import '../screens/timer_screen.dart';
import '../theme/app_theme.dart';
import 'motion_widgets.dart';

/// Header editorial seragam untuk halaman utama (Beranda, Jelajah, Favorit, Belanja).
class EditorialHeader extends StatelessWidget implements PreferredSizeWidget {
  const EditorialHeader({
    super.key,
    required this.subtitle,
    this.onRandomTap,
    this.extraActions = const [],
  });

  final String subtitle;
  final VoidCallback? onRandomTap;
  final List<Widget> extraActions;

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final canPop = Navigator.of(context).canPop();
    return AppBar(
      toolbarHeight: 68,
      titleSpacing: canPop ? 0 : 20,
      backgroundColor: c.canvas,
      surfaceTintColor: Colors.transparent,
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: c.blushTint,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.border),
            ),
            child: Icon(
              Icons.restaurant_menu_rounded,
              size: 19,
              color: c.terracotta,
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Dapur Dunia',
                style: GoogleFonts.newsreader(
                  fontSize: 20,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  color: c.terracotta,
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: c.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Timer masak',
          icon: Icon(Icons.timer_outlined, color: c.textSecondary),
          onPressed: () => Navigator.of(context).push(
            EditorialPageRoute<void>(builder: (_) => const TimerScreen()),
          ),
        ),
        IconButton(
          tooltip: 'Pengaturan',
          icon: Icon(Icons.settings_outlined, color: c.textSecondary),
          onPressed: () => Navigator.of(context).push(
            EditorialPageRoute<void>(builder: (_) => const SettingsScreen()),
          ),
        ),
        if (onRandomTap != null)
          IconButton(
            tooltip: 'Resep acak',
            icon: Icon(Icons.casino_outlined, color: c.terracotta),
            onPressed: onRandomTap,
          ),
        ...extraActions,
        const SizedBox(width: 6),
      ],
    );
  }
}
