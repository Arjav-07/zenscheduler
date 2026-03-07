import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

class DateFormatter {
  DateFormatter._();

  static String formatDate(DateTime date) =>
      DateFormat('MMM dd, yyyy').format(date);

  static String formatDateTime(DateTime date) =>
      DateFormat('MMM dd, yyyy • hh:mm a').format(date);

  static String formatRelative(DateTime date) => timeago.format(date);

  static String formatChatTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    if (difference.inDays == 0) return DateFormat('hh:mm a').format(date);
    if (difference.inDays == 1) return 'Yesterday';
    if (difference.inDays < 7) return DateFormat('EEEE').format(date);
    return DateFormat('MM/dd/yyyy').format(date);
  }

  static String formatDueDate(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now);
    if (difference.isNegative) {
      return 'Overdue by ${difference.inDays.abs()} days';
    }
    if (difference.inDays == 0) return 'Due today';
    if (difference.inDays == 1) return 'Due tomorrow';
    if (difference.inDays < 7) return 'Due in ${difference.inDays} days';
    return 'Due ${DateFormat('MMM dd').format(date)}';
  }
}