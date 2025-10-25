import 'package:intl/intl.dart';

String formatDate(String? dateStr) {
  if (dateStr == null || dateStr.isEmpty) {
    return DateFormat("dd MMM, yyyy").format(DateTime.now());
  }

  try {
    // Try parsing standard ISO formats
    final date = DateTime.parse(dateStr);
    return DateFormat("dd MMM, yyyy").format(date);
  } catch (_) {
    // Try other common formats
    try {
      final date = DateFormat("dd-MM-yyyy").parse(dateStr);
      return DateFormat("dd MMM, yyyy").format(date);
    } catch (_) {
      // Fallback: return today's date
      return DateFormat("dd MMM, yyyy").format(DateTime.now());
    }
  }
}
