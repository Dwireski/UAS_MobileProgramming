import 'package:dapur_dunia/utils/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatDuration', () {
    test('menit dan detik', () {
      expect(formatDuration(const Duration(minutes: 5, seconds: 7)), '05:07');
    });
    test('lebih dari satu jam', () {
      expect(formatDuration(const Duration(hours: 1, minutes: 5)), '1:05:00');
    });
    test('detik dibulatkan ke atas', () {
      expect(formatDuration(const Duration(milliseconds: 500)), '00:01');
    });
    test('nol dan negatif menjadi 00:00', () {
      expect(formatDuration(Duration.zero), '00:00');
      expect(formatDuration(const Duration(seconds: -5)), '00:00');
    });
  });

  test('formatTime memberi nol di depan', () {
    expect(formatTime(7, 5), '07:05');
    expect(formatTime(18, 30), '18:30');
  });
}
