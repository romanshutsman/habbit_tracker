class TimeFormatter {
  static String formatTime(DateTime time) {
    final now = DateTime.parse(time.toIso8601String());
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
