/// Small text helpers (no extra packages needed).
class Fmt {
  Fmt._();

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  /// 1200 -> "1,200"
  static String number(num value) {
    final digits = value.round().abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return value < 0 ? '-$buffer' : buffer.toString();
  }

  /// 1200 -> "PKR 1,200"
  static String pkr(num value) => 'PKR ${number(value)}';

  /// 18200 -> "18.2k"
  static String compact(num value) {
    if (value >= 1000) {
      final k = value / 1000;
      return '${k.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}k';
    }
    return number(value);
  }

  static String month(int month) => _months[month - 1];
  static String weekday(DateTime d) => _days[d.weekday - 1];

  /// "Dec 8, 2025"
  static String date(DateTime d) => '${month(d.month)} ${d.day}, ${d.year}';

  /// "Dec 8"
  static String dayMonth(DateTime d) => '${month(d.month)} ${d.day}';

  /// "9:05 AM"
  static String time(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m ${d.hour < 12 ? 'AM' : 'PM'}';
  }

  /// "Dec 6, 08:20 AM"
  static String dateTime(DateTime d) => '${dayMonth(d)}, ${time(d)}';

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// "Today", "Yesterday" or "Dec 8, 2025".
  static String relativeDay(DateTime d) {
    final now = DateTime.now();
    if (isSameDay(d, now)) return 'Today';
    if (isSameDay(d, now.subtract(const Duration(days: 1)))) {
      return 'Yesterday';
    }
    return date(d);
  }

  /// "2m ago", "3h ago", "1d ago".
  static String timeAgo(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${diff.inDays ~/ 7}w ago';
    return date(d);
  }

  /// "Sara Khan" -> "SK"
  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  /// "09:00 AM" + 1 hour -> "10:00 AM"
  static String addHour(String slot) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)$').firstMatch(slot);
    if (match == null) return slot;
    var h = int.parse(match.group(1)!) % 12;
    if (match.group(3) == 'PM') h += 12;
    h = (h + 1) % 24;
    final display = h % 12 == 0 ? 12 : h % 12;
    return '${display.toString().padLeft(2, '0')}:${match.group(2)} '
        '${h < 12 ? 'AM' : 'PM'}';
  }
}
