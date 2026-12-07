class TimeFormatter {
  static String formatMMSS(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    final minutes = (safe ~/ 60).toString().padLeft(2, '0');
    final seconds = (safe % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  static String formatTotalDuration(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    final hours = safe ~/ 3600;
    final minutes = (safe % 3600) ~/ 60;
    final seconds = safe % 60;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  static String formatMinutesShort(int totalSeconds) {
    final mins = (totalSeconds / 60).round();
    if (mins == 1) return '1 دقيقة';
    if (mins == 2) return 'دقيقتان';
    if (mins >= 3 && mins <= 10) return '$mins دقائق';
    return '$mins دقيقة';
  }
}
