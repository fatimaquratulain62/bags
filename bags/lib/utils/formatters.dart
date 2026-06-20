import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Formatters {
  static final _currencyFormat = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
  );

  static String currency(double amount) {
    return _currencyFormat.format(amount);
  }

  static String date(Timestamp? timestamp) {
    if (timestamp == null) return '';
    return DateFormat('MMM d, yyyy').format(timestamp.toDate());
  }

  static String dateTime(Timestamp? timestamp) {
    if (timestamp == null) return '';
    return DateFormat('MMM d, yyyy • h:mm a').format(timestamp.toDate());
  }

  static String orderStatus(String status) {
    return status[0].toUpperCase() + status.substring(1);
  }

  /// Format a DateTime object to a readable string
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('MMM d, yyyy • h:mm a').format(dateTime);
  }

  /// Format a DateTime object to date only
  static String formatDate(DateTime dateTime) {
    return DateFormat('MMM d, yyyy').format(dateTime);
  }
}
