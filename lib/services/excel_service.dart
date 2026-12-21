import 'dart:io';

import 'package:excel/excel.dart';

import '../models/excel_data.dart';

class ExcelService {
  Future<List<ExcelData>> readExcelFile({
    required String filePath,
    required String fileName,
  }) async {
    final file = File(filePath);

    if (!await file.exists()) {
      throw Exception('Excel file not found.');
    }

    final bytes = await file.readAsBytes();

    final excel = Excel.decodeBytes(bytes);

    final List<ExcelData> sheets = [];

    for (final sheetName in excel.tables.keys) {
      final sheet = excel.tables[sheetName];

      if (sheet == null || sheet.rows.isEmpty) {
        continue;
      }

      final processed = _processSheet(
        sheetName: sheetName,
        rows: sheet.rows,
      );

      if (processed != null) {
        sheets.add(
          ExcelData(
            fileName: fileName,
            sheetName: sheetName,
            headers: processed.headers,
            rows: processed.rows,
          ),
        );
      }
    }

    if (sheets.isEmpty) {
      throw Exception(
        'No usable data was found in this Excel file.',
      );
    }

    return sheets;
  }

  // ============================================================
  // PROCESS SHEET
  // ============================================================

  _ProcessedSheet? _processSheet({
    required String sheetName,
    required List<List<Data?>> rows,
  }) {
    if (rows.isEmpty) {
      return null;
    }

    // ------------------------------------------------------------
    // Find the most likely header row.
    // ------------------------------------------------------------

    final int headerRowIndex = _findHeaderRow(rows);

    final headerSourceRow = rows[headerRowIndex];

    final headers = <String>[];

    for (int i = 0; i < headerSourceRow.length; i++) {
      final value = headerSourceRow[i]?.value;

      String header = value?.toString().trim() ?? '';

      if (header.isEmpty) {
        header = 'Column ${i + 1}';
      }

      headers.add(header);
    }

    // ------------------------------------------------------------
    // Extract rows after the header.
    // ------------------------------------------------------------

    final dataRows = <List<dynamic>>[];

    for (
    int rowIndex = headerRowIndex + 1;
    rowIndex < rows.length;
    rowIndex++
    ) {
      final sourceRow = rows[rowIndex];

      final row = <dynamic>[];

      bool hasData = false;

      for (
      int columnIndex = 0;
      columnIndex < headers.length;
      columnIndex++
      ) {
        dynamic value;

        if (columnIndex < sourceRow.length) {
          value = sourceRow[columnIndex]?.value;

          // ======================================================
          // IMPORTANT:
          // NORMALIZE EXCEL NUMERIC VALUES
          // ======================================================

          value = _normalizeExcelValue(value);
        }

        if (value != null &&
            value.toString().trim().isNotEmpty) {
          hasData = true;
        }

        row.add(value);
      }

      // Ignore completely empty rows.
      if (hasData) {
        dataRows.add(row);
      }
    }

    if (headers.isEmpty) {
      return null;
    }

    return _ProcessedSheet(
      headers: headers,
      rows: dataRows,
    );
  }

  // ============================================================
  // NORMALIZE EXCEL VALUE
  // ============================================================
  //
  // Excel sometimes gives whole numbers as:
  //
  //     9488344941.0
  //
  // We want:
  //
  //     9488344941
  //
  // But we DO NOT want to change:
  //
  //     85.5
  //     10.25
  //     3.14
  //
  // ============================================================

  dynamic _normalizeExcelValue(dynamic value) {
    if (value == null) {
      return null;
    }

    // ------------------------------------------------------------
    // Normal Dart numbers
    // ------------------------------------------------------------

    if (value is double) {
      if (value.isFinite &&
          value == value.truncateToDouble()) {
        return value.toInt();
      }

      return value;
    }

    if (value is int) {
      return value;
    }

    if (value is num) {
      if (value == value.toInt()) {
        return value.toInt();
      }

      return value;
    }

    // ------------------------------------------------------------
    // String representation
    //
    // This also handles cases where the Excel package has already
    // converted the value into something whose toString() gives:
    //
    //     9488344941.0
    //
    // ------------------------------------------------------------

    final text = value.toString().trim();

    if (text.isEmpty) {
      return text;
    }

    // Match ONLY whole-number decimals.
    //
    // Examples:
    //
    // 9488344941.0  -> 9488344941
    // 123.00        -> 123
    //
    // But:
    //
    // 85.5          -> unchanged
    // 10.25         -> unchanged
    //

    final wholeNumberDecimal =
    RegExp(r'^(-?\d+)\.0+$');

    final match =
    wholeNumberDecimal.firstMatch(text);

    if (match != null) {
      return match.group(1)!;
    }

    return text;
  }

  // ============================================================
  // FIND HEADER ROW
  // ============================================================

  int _findHeaderRow(List<List<Data?>> rows) {
    int bestRow = 0;
    int bestScore = -1;

    // We normally expect the header near the beginning.
    final limit =
    rows.length < 15 ? rows.length : 15;

    for (
    int rowIndex = 0;
    rowIndex < limit;
    rowIndex++
    ) {
      final row = rows[rowIndex];

      int nonEmpty = 0;
      int textLike = 0;

      for (final cell in row) {
        final value = cell?.value;

        if (value == null) {
          continue;
        }

        final text = value.toString().trim();

        if (text.isEmpty) {
          continue;
        }

        nonEmpty++;

        // Headers are usually text rather than numbers.
        if (value is String) {
          textLike++;
        }
      }

      if (nonEmpty == 0) {
        continue;
      }

      final score =
          (nonEmpty * 2) + textLike;

      if (score > bestScore) {
        bestScore = score;
        bestRow = rowIndex;
      }
    }

    return bestRow;
  }
}

// ================================================================
// PROCESSED SHEET
// ================================================================

class _ProcessedSheet {
  final List<String> headers;
  final List<List<dynamic>> rows;

  const _ProcessedSheet({
    required this.headers,
    required this.rows,
  });
}