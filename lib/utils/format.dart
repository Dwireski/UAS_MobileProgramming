/// Mengubah durasi menjadi teks hitung mundur, misalnya `05:07` atau `1:05:00`.
///
/// Detik dibulatkan ke atas agar tampilan hitung mundur terasa wajar:
/// sisa 0,5 detik tetap tampil sebagai `00:01`.
String formatDuration(Duration duration) {
  final totalSeconds =
      duration.isNegative ? 0 : (duration.inMilliseconds / 1000).ceil();
  final hours = totalSeconds ~/ 3600;
  final minutes = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
  final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
  return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
}

/// Mengubah jam dan menit menjadi teks `HH:MM`.
String formatTime(int hour, int minute) {
  final h = hour.toString().padLeft(2, '0');
  final m = minute.toString().padLeft(2, '0');
  return '$h:$m';
}
