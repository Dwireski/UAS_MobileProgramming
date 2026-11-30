import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';
import '../models/shopping_item.dart';

/// State global aplikasi: favorit, daftar belanja, tema, dan pengingat harian.
///
/// Seluruh data disimpan permanen di perangkat memakai SharedPreferences
/// sehingga tidak hilang ketika aplikasi ditutup. Widget cukup membungkus
/// tampilannya dengan `ListenableBuilder` agar ikut diperbarui otomatis.
class AppState extends ChangeNotifier {
  AppState();

  /// Instance tunggal yang dipakai seluruh aplikasi.
  static final AppState instance = AppState();

  static const String _kFavorites = 'favorites';
  static const String _kShopping = 'shopping_items';
  static const String _kTheme = 'theme_mode';
  static const String _kReminderOn = 'reminder_enabled';
  static const String _kReminderHour = 'reminder_hour';
  static const String _kReminderMinute = 'reminder_minute';
  static const String _kOnboardingSeen = 'onboarding_seen';

  SharedPreferences? _prefs;
  final List<Meal> _favorites = [];
  final List<ShoppingItem> _shopping = [];
  ThemeMode _themeMode = ThemeMode.system;
  bool _reminderEnabled = false;
  int _reminderHour = 17;
  int _reminderMinute = 0;
  bool _onboardingSeen = false;
  int _idCounter = 0;

  // ---------------------------------------------------------------- Getter

  List<Meal> get favorites => List.unmodifiable(_favorites);
  List<ShoppingItem> get shoppingItems => List.unmodifiable(_shopping);
  int get pendingCount => _shopping.where((item) => !item.bought).length;
  ThemeMode get themeMode => _themeMode;
  bool get reminderEnabled => _reminderEnabled;
  int get reminderHour => _reminderHour;
  int get reminderMinute => _reminderMinute;
  bool get onboardingSeen => _onboardingSeen;

  // ------------------------------------------------------------- Memuat data

  /// Membaca seluruh data tersimpan. Dipanggil sekali sebelum aplikasi tampil.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;

    _favorites
      ..clear()
      ..addAll(_decodeList(prefs.getStringList(_kFavorites)).map(Meal.fromJson));
    _shopping
      ..clear()
      ..addAll(
        _decodeList(prefs.getStringList(_kShopping))
            .map(ShoppingItem.fromJson),
      );
    _themeMode = _parseTheme(prefs.getString(_kTheme));
    _reminderEnabled = prefs.getBool(_kReminderOn) ?? false;
    _reminderHour = prefs.getInt(_kReminderHour) ?? 17;
    _reminderMinute = prefs.getInt(_kReminderMinute) ?? 0;
    _onboardingSeen = prefs.getBool(_kOnboardingSeen) ?? false;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _onboardingSeen = true;
    notifyListeners();
    await _prefs?.setBool(_kOnboardingSeen, true);
  }

  /// Menguraikan daftar string JSON. Data yang rusak dilewati agar aplikasi
  /// tidak gagal dibuka.
  static List<Map<String, dynamic>> _decodeList(List<String>? raw) {
    final result = <Map<String, dynamic>>[];
    for (final item in raw ?? const <String>[]) {
      try {
        final decoded = jsonDecode(item);
        if (decoded is Map<String, dynamic>) result.add(decoded);
      } on FormatException {
        // Data rusak diabaikan.
      }
    }
    return result;
  }

  static ThemeMode _parseTheme(String? name) {
    for (final mode in ThemeMode.values) {
      if (mode.name == name) return mode;
    }
    return ThemeMode.system;
  }

  // ----------------------------------------------------------------- Favorit

  bool isFavorite(String id) => _favorites.any((meal) => meal.id == id);

  /// Menambah atau menghapus favorit. Mengembalikan true bila resep
  /// sekarang menjadi favorit.
  Future<bool> toggleFavorite(Meal meal) async {
    final index = _favorites.indexWhere((item) => item.id == meal.id);
    final added = index < 0;
    if (added) {
      _favorites.insert(0, meal);
    } else {
      _favorites.removeAt(index);
    }
    notifyListeners();
    await _saveFavorites();
    return added;
  }

  Future<void> _saveFavorites() async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setStringList(
      _kFavorites,
      _favorites.map((meal) => jsonEncode(meal.toJson())).toList(),
    );
  }

  // ---------------------------------------------------------- Daftar belanja

  /// Menambahkan seluruh bahan sebuah resep ke daftar belanja. Bahan yang
  /// sudah ada untuk resep yang sama tidak ditambahkan lagi.
  /// Mengembalikan jumlah bahan yang benar-benar ditambahkan.
  Future<int> addIngredientsFromMeal(Meal meal) {
    return addSelectedIngredientsFromMeal(meal, meal.ingredients);
  }

  /// Menambahkan daftar bahan terpilih dari sebuah resep ke daftar belanja.
  Future<int> addSelectedIngredientsFromMeal(
    Meal meal,
    List<Ingredient> selected,
  ) async {
    var added = 0;
    for (final ingredient in selected) {
      final exists = _shopping.any(
        (item) =>
            item.mealId == meal.id &&
            item.name.toLowerCase() == ingredient.name.toLowerCase(),
      );
      if (exists) continue;
      _shopping.add(
        ShoppingItem(
          id: _newId(),
          name: ingredient.name,
          measure: ingredient.measure,
          mealId: meal.id,
          mealName: meal.name,
        ),
      );
      added++;
    }
    if (added > 0) {
      notifyListeners();
      await _saveShopping();
    }
    return added;
  }

  Future<void> addManualItem(String name) async {
    final text = name.trim();
    if (text.isEmpty) return;
    _shopping.add(ShoppingItem(id: _newId(), name: text));
    notifyListeners();
    await _saveShopping();
  }

  Future<void> toggleBought(String id) async {
    final index = _shopping.indexWhere((item) => item.id == id);
    if (index < 0) return;
    _shopping[index] = _shopping[index].copyWith(bought: !_shopping[index].bought);
    notifyListeners();
    await _saveShopping();
  }

  Future<void> removeItem(String id) async {
    _shopping.removeWhere((item) => item.id == id);
    notifyListeners();
    await _saveShopping();
  }

  Future<void> clearBought() async {
    _shopping.removeWhere((item) => item.bought);
    notifyListeners();
    await _saveShopping();
  }

  Future<void> clearShopping() async {
    _shopping.clear();
    notifyListeners();
    await _saveShopping();
  }

  Future<void> _saveShopping() async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setStringList(
      _kShopping,
      _shopping.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }

  String _newId() => '${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}';

  // ---------------------------------------------------------------- Pengaturan

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _prefs?.setString(_kTheme, mode.name);
  }

  Future<void> setReminder({bool? enabled, int? hour, int? minute}) async {
    if (enabled != null) _reminderEnabled = enabled;
    if (hour != null) _reminderHour = hour;
    if (minute != null) _reminderMinute = minute;
    notifyListeners();

    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setBool(_kReminderOn, _reminderEnabled);
    await prefs.setInt(_kReminderHour, _reminderHour);
    await prefs.setInt(_kReminderMinute, _reminderMinute);
  }
}
