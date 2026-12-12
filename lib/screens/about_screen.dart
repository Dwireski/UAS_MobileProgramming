import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Halaman informasi aplikasi bergaya "Warm Culinary Editorial":
/// versi, sumber data TheMealDB, teknologi, dan riwayat perubahan UTS ke UAS.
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
    'Navigasi bawah empat tab: Beranda, Jelajah, Favorit, Belanja.',
    'Halaman Jelajah untuk menelusuri resep berdasarkan negara dan bahan.',
    'Halaman Favorit dengan penyimpanan permanen di perangkat.',
    'Daftar Belanja: ceklis item, hitung kemajuan, dan geser untuk hapus.',
    'Timer Masak latar belakang lengkap dengan notifikasi selesai.',
    'Pengaturan tema terang/gelap dan pengingat masak harian.',
    'Kartu saran menu sesuai waktu makan dan halaman Tentang.',
  ];

  static const List<String> _techs = [
    'Flutter dan Dart (Material 3)',
    'http: permintaan ke API TheMealDB',
    'shared_preferences: penyimpanan lokal permanen',
    'flutter_local_notifications dan timezone: notifikasi terjadwal',
    'google_fonts: tipografi Newsreader dan Plus Jakarta Sans',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Aplikasi')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: c.surfaceLow,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: c.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: c.blushTint,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: c.border),
                  ),
                  child: Icon(
                    Icons.restaurant_menu_rounded,
                    size: 28,
                    color: c.terracotta,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Dapur Dunia', style: theme.textTheme.headlineMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Versi $appVersion (UAS)',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: c.terracotta,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text('Tentang', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Dapur Dunia adalah katalog resep makanan dari berbagai negara. '
            'Anda dapat mencari resep, menyimpan favorit, membuat daftar belanja, '
            'memakai timer masak, dan menerima pengingat memasak harian. '
            'Seluruh data resep berasal dari API publik TheMealDB (themealdb.com) '
            'untuk keperluan tugas kuliah Pemrograman Mobile.',
            style: TextStyle(color: c.textSecondary, height: 1.55),
          ),
          const SizedBox(height: 18),
          Divider(color: c.border, height: 1),
          const SizedBox(height: 18),
          Text('Pembaruan Versi 2.0.0 (UAS)', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 10),
          for (final item in _uasFeatures) _Bullet(item),
          const SizedBox(height: 12),
          Material(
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
                  'Riwayat Versi 1.0.0 (UTS)',
                  style: theme.textTheme.titleMedium,
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [for (final item in _utsFeatures) _Bullet(item)],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Divider(color: c.border, height: 1),
          const SizedBox(height: 18),
          Text('Teknologi yang Digunakan', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 10),
          for (final item in _techs) _Bullet(item),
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
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 7, right: 10),
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: c.terracotta,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: c.textSecondary,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
