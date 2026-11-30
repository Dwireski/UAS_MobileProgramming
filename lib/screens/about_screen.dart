import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Halaman informasi aplikasi bergaya "Warm Culinary Editorial":
/// versi, sumber data TheMealDB, keunggulan utama, teknologi, dan riwayat
/// perubahan dari versi UTS ke versi UAS.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const String appVersion = '2.0.0';

  static const List<String> _utsFeatures = [
    'Dua halaman: Beranda dan Detail Resep.',
    'Data dinamis dari TheMealDB API melalui permintaan HTTP.',
    'Filter kategori, pencarian resep, dan resep acak.',
    'Kondisi loading, success, dan error dengan FutureBuilder.',
  ];

  static const List<String> _uasFeatures = [
    'Navigasi bawah dengan empat tab: Beranda, Jelajah, Favorit, Belanja.',
    'Halaman Jelajah: telusuri resep berdasarkan negara dan bahan.',
    'Halaman Favorit dengan penyimpanan permanen di perangkat.',
    'Halaman Daftar Belanja: ceklis, kemajuan, geser untuk menghapus.',
    'Halaman Timer Masak yang tetap berjalan di latar belakang.',
    'Notifikasi pengingat masak harian dan notifikasi timer selesai.',
    'Halaman Pengaturan: tema terang/gelap dan jam pengingat.',
    'Kartu saran menu sesuai waktu makan di Beranda.',
    'Tombol favorit pada kartu resep, tombol belanja dan timer pada detail.',
    'Halaman Tentang ini.',
  ];

  static const List<String> _techs = [
    'Flutter dan Dart (Material 3)',
    'http: permintaan ke API TheMealDB',
    'shared_preferences: penyimpanan lokal permanen',
    'flutter_local_notifications dan timezone: notifikasi terjadwal',
    'google_fonts: tipografi Newsreader & Plus Jakarta Sans',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Aplikasi')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        children: [
          // Header Identitas Aplikasi
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [c.blushTint, c.surfaceLow],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: c.border),
            ),
            child: Column(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: c.card,
                    shape: BoxShape.circle,
                    border: Border.all(color: c.border),
                    boxShadow: [
                      BoxShadow(
                        color: c.shadowColor,
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.restaurant_menu_rounded,
                    size: 34,
                    color: c.terracotta,
                  ),
                ),
                const SizedBox(height: 12),
                Text('Dapur Dunia', style: theme.textTheme.headlineLarge),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: c.oliveTint,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Versi $appVersion (UAS)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c.olive,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _InfoCard(
            eyebrow: 'CERITA & TUJUAN',
            title: 'Tentang',
            children: [
              Text(
                'Dapur Dunia adalah katalog resep makanan dari berbagai negara. '
                'Pengguna dapat mencari resep, menyimpan favorit, membuat daftar '
                'belanja, memakai timer masak, dan menerima pengingat memasak.',
                style: TextStyle(height: 1.5),
              ),
            ],
          ),
          const _InfoCard(
            eyebrow: 'API PUBLIK',
            title: 'Sumber Data',
            children: [
              Text(
                'Data resep berasal dari TheMealDB (themealdb.com) melalui API '
                'publik. Aplikasi ini dibuat untuk keperluan tugas kuliah '
                'Pemrograman Mobile.',
                style: TextStyle(height: 1.5),
              ),
            ],
          ),
          _InfoCard(
            eyebrow: 'RILIS TERBARU',
            title: 'Versi 2.0.0 (UAS): yang baru',
            children: [for (final item in _uasFeatures) _Bullet(item)],
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: c.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: c.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Theme(
                data: theme.copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  leading: Icon(Icons.history_rounded, color: c.terracotta),
                  title: Text(
                    'Versi 1.0.0 (UTS)',
                    style: theme.textTheme.headlineSmall?.copyWith(fontSize: 18),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [for (final item in _utsFeatures) _Bullet(item)],
                ),
              ),
            ),
          ),
          _InfoCard(
            eyebrow: 'ARSITEKTUR',
            title: 'Teknologi',
            children: [for (final item in _techs) _Bullet(item)],
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.eyebrow,
    required this.title,
    required this.children,
  });

  final String eyebrow;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
              color: c.terracotta,
            ),
          ),
          const SizedBox(height: 2),
          Text(title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2, right: 8),
            child: Icon(Icons.circle, size: 6, color: c.terracotta),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: c.textSecondary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
