import 'package:dapur_dunia/models/meal.dart';
import 'package:dapur_dunia/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _meal = Meal(
  id: '1',
  name: 'Nasi Goreng',
  thumbnail: 'x.jpg',
  category: 'Chicken',
  area: 'Indonesian',
  ingredients: [
    Ingredient(name: 'Rice', measure: '2 cups'),
    Ingredient(name: 'Egg', measure: '1'),
  ],
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('toggleFavorite menambah lalu menghapus', () async {
    final s = AppState();
    await s.load();
    expect(await s.toggleFavorite(_meal), isTrue);
    expect(s.isFavorite('1'), isTrue);
    expect(await s.toggleFavorite(_meal), isFalse);
    expect(s.isFavorite('1'), isFalse);
  });

  test('favorit tersimpan dan terbaca ulang', () async {
    final a = AppState();
    await a.load();
    await a.toggleFavorite(_meal);
    final b = AppState();
    await b.load();
    expect(b.favorites.single.name, 'Nasi Goreng');
    expect(b.favorites.single.area, 'Indonesian');
  });

  test('bahan resep tidak ditambahkan dua kali', () async {
    final s = AppState();
    await s.load();
    expect(await s.addIngredientsFromMeal(_meal), 2);
    expect(await s.addIngredientsFromMeal(_meal), 0);
    expect(s.shoppingItems.length, 2);
  });

  test('ceklis, hitung pending, dan hapus yang dibeli', () async {
    final s = AppState();
    await s.load();
    await s.addIngredientsFromMeal(_meal);
    await s.addManualItem('Garam');
    expect(s.pendingCount, 3);
    await s.toggleBought(s.shoppingItems.first.id);
    expect(s.pendingCount, 2);
    await s.clearBought();
    expect(s.shoppingItems.length, 2);
    await s.clearShopping();
    expect(s.shoppingItems, isEmpty);
  });

  test('pengaturan tema dan pengingat tersimpan', () async {
    final a = AppState();
    await a.load();
    await a.setThemeMode(ThemeMode.dark);
    await a.setReminder(enabled: true, hour: 7, minute: 30);
    final b = AppState();
    await b.load();
    expect(b.themeMode, ThemeMode.dark);
    expect(b.reminderEnabled, isTrue);
    expect(b.reminderHour, 7);
    expect(b.reminderMinute, 30);
  });
}
