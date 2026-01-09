/// Static class for formatting dates with Indonesian locale
class DateFormatter {
  // Private constructor to prevent instantiation
  DateFormatter._();

  // Indonesian month names (short)
  static const List<String> _monthNamesShort = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'
  ];

  // Indonesian month names (full)
  static const List<String> _monthNamesFull = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  // Indonesian day names
  static const List<String> _dayNames = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
  ];

  // English month names (short)
  static const List<String> _monthNamesShortEn = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  // English month names (full)
  static const List<String> _monthNamesFullEn = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  // English day names
  static const List<String> _dayNamesEn = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];

  /// Format date as "20 Des 2025"
  /// 
  /// Parameters:
  /// - [date]: DateTime object to format
  /// - [localeCode]: Optional locale code ('id' or 'en')
  /// 
  /// Returns: Formatted date string
  static String formatDate(DateTime date, {String? localeCode}) {
    final useEnglish = localeCode == 'en';
    final day = date.day;
    final month = useEnglish
        ? _monthNamesShortEn[date.month - 1]
        : _monthNamesShort[date.month - 1];
    final year = date.year;
    return '$day $month $year';
  }

  /// Format date as "Sabtu, 20 Desember 2025"
  /// 
  /// Parameters:
  /// - [date]: DateTime object to format
  /// - [localeCode]: Optional locale code ('id' or 'en')
  /// 
  /// Returns: Formatted date string with day name
  static String formatDateFull(DateTime date, {String? localeCode}) {
    final useEnglish = localeCode == 'en';
    // Get day name (DateTime.weekday: Monday = 1, Sunday = 7)
    final dayName = date.weekday == 7
        ? (useEnglish ? _dayNamesEn[6] : _dayNames[6])
        : (useEnglish ? _dayNamesEn[date.weekday - 1] : _dayNames[date.weekday - 1]);
    final day = date.day;
    final month = useEnglish
        ? _monthNamesFullEn[date.month - 1]
        : _monthNamesFull[date.month - 1];
    final year = date.year;
    return '$dayName, $day $month $year';
  }

  /// Format time as "14:30"
  /// 
  /// Parameters:
  /// - [date]: DateTime object to format
  /// 
  /// Returns: Formatted time string in 24-hour format
  static String formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Format date relative to now
  /// Returns "Hari ini", "Kemarin", or "X hari lalu"
  /// 
  /// Parameters:
  /// - [date]: DateTime object to format
  /// - [localeCode]: Optional locale code ('id' or 'en')
  /// 
  /// Returns: Relative date string in Indonesian
  static String formatRelative(DateTime date, {String? localeCode}) {
    final useEnglish = localeCode == 'en';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);
    
    // Check if it's today
    if (dateOnly.isAtSameMomentAs(today)) {
      return useEnglish ? 'Today' : 'Hari ini';
    }
    
    // Check if it's yesterday
    if (dateOnly.isAtSameMomentAs(yesterday)) {
      return useEnglish ? 'Yesterday' : 'Kemarin';
    }
    
    // Calculate days difference
    final difference = today.difference(dateOnly).inDays;
    
    // If it's in the future
    if (difference < 0) {
      final absDiff = difference.abs();
      if (useEnglish) {
        return absDiff == 1 ? 'Tomorrow' : 'In $absDiff days';
      }
      return absDiff == 1 ? 'Besok' : '$absDiff hari lagi';
    }
    
    // If it's in the past (more than 1 day ago)
    if (difference < 7) {
      return useEnglish ? '$difference days ago' : '$difference hari lalu';
    }
    
    // If more than a week, show the actual date
    return formatDate(date, localeCode: localeCode);
  }

  /// Get greeting based on current time
  /// Returns "Selamat Pagi", "Selamat Siang", "Selamat Sore", or "Selamat Malam"
  /// 
  /// Parameters:
  /// - [localeCode]: Optional locale code ('id' or 'en')
  /// 
  /// Returns: Greeting string in Indonesian
  static String getGreeting({String? localeCode}) {
    final useEnglish = localeCode == 'en';
    final hour = DateTime.now().hour;
    
    if (hour >= 0 && hour < 11) {
      return useEnglish ? 'Good Morning' : 'Selamat Pagi';
    } else if (hour >= 11 && hour < 15) {
      return useEnglish ? 'Good Afternoon' : 'Selamat Siang';
    } else if (hour >= 15 && hour < 19) {
      return useEnglish ? 'Good Evening' : 'Selamat Sore';
    } else {
      return useEnglish ? 'Good Night' : 'Selamat Malam';
    }
  }
}
