import 'package:dapur_dunia/state/cooking_timer_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DateTime now;
  late CookingTimerController timer;
  late List<String> events;

  setUp(() {
    now = DateTime(2026, 1, 1, 12);
    events = [];
    timer = CookingTimerController(clock: () => now);
    timer.onScheduled = (_, label) => events.add('scheduled:$label');
    timer.onCancelled = () => events.add('cancelled');
    timer.onFinished = () => events.add('finished');
  });

  tearDown(() => timer.dispose());

  test('awalnya idle', () {
    expect(timer.isIdle, isTrue);
    expect(timer.isRunning, isFalse);
  });

  test('start menjadwalkan dan berjalan', () {
    timer.start(const Duration(minutes: 10), label: 'Nasi');
    expect(timer.isRunning, isTrue);
    expect(timer.remaining, const Duration(minutes: 10));
    expect(events, ['scheduled:Nasi']);
  });

  test('tick menghitung sisa dari jam, bukan dari jumlah tick', () {
    timer.start(const Duration(minutes: 10));
    now = now.add(const Duration(minutes: 4));
    timer.tick();
    expect(timer.remaining, const Duration(minutes: 6));
    expect(timer.progress, closeTo(0.6, 0.001));
  });

  test('selesai saat waktu habis', () {
    timer.start(const Duration(minutes: 1));
    now = now.add(const Duration(minutes: 2));
    timer.tick();
    expect(timer.isFinished, isTrue);
    expect(timer.isRunning, isFalse);
    expect(events.last, 'finished');
  });

  test('addTime menambah waktu dan menjadwalkan ulang', () {
    timer.start(const Duration(minutes: 5));
    timer.addTime(const Duration(minutes: 5));
    expect(timer.remaining, const Duration(minutes: 10));
    expect(events.where((e) => e.startsWith('scheduled')).length, 2);
  });

  test('stop mengembalikan ke idle dan membatalkan', () {
    timer.start(const Duration(minutes: 5));
    timer.stop();
    expect(timer.isIdle, isTrue);
    expect(events.last, 'cancelled');
  });

  test('durasi nol diabaikan', () {
    timer.start(Duration.zero);
    expect(timer.isIdle, isTrue);
  });
}
