import 'package:flutter/material.dart';

/// Saran menu berdasarkan waktu makan.
///
/// Dipakai pada kartu saran di halaman utama dan pada isi notifikasi
/// pengingat harian. Kategori yang dipilih adalah kategori yang tersedia di
/// TheMealDB.
class MealTimeSuggestion {
  const MealTimeSuggestion({
    required this.greeting,
    required this.label,
    required this.category,
    required this.icon,
  });

  /// Sapaan, misalnya "Selamat pagi".
  final String greeting;

  /// Nama waktu makan, misalnya "sarapan".
  final String label;

  /// Kategori resep yang disarankan.
  final String category;

  final IconData icon;

  String get reminderTitle => 'Waktunya $label!';

  String get reminderBody =>
      'Buka Dapur Dunia dan coba resep kategori $category hari ini.';

  /// Pukul 04-10 sarapan, 10-15 makan siang, 15-18 camilan sore,
  /// selain itu makan malam.
  static MealTimeSuggestion forHour(int hour) {
    if (hour >= 4 && hour < 10) {
      return const MealTimeSuggestion(
        greeting: 'Selamat pagi',
        label: 'sarapan',
        category: 'Breakfast',
        icon: Icons.free_breakfast,
      );
    }
    if (hour >= 10 && hour < 15) {
      return const MealTimeSuggestion(
        greeting: 'Selamat siang',
        label: 'makan siang',
        category: 'Chicken',
        icon: Icons.lunch_dining,
      );
    }
    if (hour >= 15 && hour < 18) {
      return const MealTimeSuggestion(
        greeting: 'Selamat sore',
        label: 'camilan sore',
        category: 'Dessert',
        icon: Icons.icecream,
      );
    }
    return const MealTimeSuggestion(
      greeting: 'Selamat malam',
      label: 'makan malam',
      category: 'Seafood',
      icon: Icons.dinner_dining,
    );
  }

  static MealTimeSuggestion now() => forHour(DateTime.now().hour);
}
