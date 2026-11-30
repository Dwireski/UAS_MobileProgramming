import 'package:flutter/material.dart';

/// Halaman informasi aplikasi: versi, sumber data, dan riwayat perubahan
/// dari versi UTS ke versi UAS.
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
    'http: permintaan ke API',
    'shared_preferences: penyimpanan lokal',
    'flutter_local_notifications dan timezone: notifikasi terjadwal',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Aplikasi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.restaurant_menu,
                  size: 64,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 8),
                Text('Dapur Dunia', style: theme.textTheme.headlineSmall),
                Text(
                  'Versi $appVersion (UAS)',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _InfoCard(
            title: 'Tentang',
            children: [
              Text(
                'Dapur Dunia adalah katalog resep makanan dari berbagai negara. '
                'Pengguna dapat mencari resep, menyimpan favorit, membuat daftar '
                'belanja, memakai timer masak, dan menerima pengingat memasak.',
              ),
            ],
          ),
          const _InfoCard(
            title: 'Sumber Data',
            children: [
              Text(
                'Data resep berasal dari TheMealDB (themealdb.com) melalui API '
                'publik. Aplikasi ini dibuat untuk keperluan tugas kuliah '
                'Pemrograman Mobile.',
              ),
            ],
          ),
          _InfoCard(
            title: 'Versi 1.0.0 (UTS)',
            children: [for (final item in _utsFeatures) _Bullet(item)],
          ),
          _InfoCard(
            title: 'Versi 2.0.0 (UAS): yang baru',
            children: [for (final item in _uasFeatures) _Bullet(item)],
          ),
          _InfoCard(
            title: 'Teknologi',
            children: [for (final item in _techs) _Bullet(item)],
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: Text('•'),
          ),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
