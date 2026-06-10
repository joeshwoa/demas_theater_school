import 'dart:convert';

import 'package:flutter/foundation.dart';

class CsvExportHelper {
  CsvExportHelper._();

  static String buildCsv({
    required List<String> headers,
    required List<List<String>> rows,
  }) {
    final buffer = StringBuffer();
    buffer.writeln(headers.map(_escape).join(','));
    for (final row in rows) {
      buffer.writeln(row.map(_escape).join(','));
    }
    return buffer.toString();
  }

  static String _escape(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  static void downloadCsvWeb({
    required String filename,
    required String content,
  }) {
    if (!kIsWeb) return;
    // Web download is handled via dart:html in the app layer when wired.
    // This helper prepares CSV content for export.
    debugPrint('CSV export ready: $filename (${utf8.encode(content).length} bytes)');
  }
}
