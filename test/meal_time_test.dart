import 'package:dapur_dunia/utils/meal_time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String label(int h) => MealTimeSuggestion.forHour(h).label;

  test('batas jam setiap waktu makan', () {
    expect(label(3), 'makan malam');
    expect(label(4), 'sarapan');
    expect(label(9), 'sarapan');
    expect(label(10), 'makan siang');
    expect(label(14), 'makan siang');
    expect(label(15), 'camilan sore');
    expect(label(17), 'camilan sore');
    expect(label(18), 'makan malam');
    expect(label(23), 'makan malam');
  });

  test('kategori sesuai waktu makan', () {
    expect(MealTimeSuggestion.forHour(8).category, 'Breakfast');
    expect(MealTimeSuggestion.forHour(12).category, 'Chicken');
    expect(MealTimeSuggestion.forHour(16).category, 'Dessert');
    expect(MealTimeSuggestion.forHour(20).category, 'Seafood');
  });

  test('teks pengingat memuat label dan kategori', () {
    final s = MealTimeSuggestion.forHour(8);
    expect(s.reminderTitle, 'Waktunya sarapan!');
    expect(s.reminderBody, contains('Breakfast'));
  });
}
