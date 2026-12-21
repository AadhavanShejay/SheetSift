import 'dart:io';
import 'dart:typed_data';

import 'package:docx_dart/docx_dart.dart' as docx;
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

enum ExportFormat {
  pdf,
  docx,
  xlsx,
  csv,
  txt,
}

class ExportService {
  // ============================================================
  // MAIN EXPORT
  // ============================================================

  Future<void> export({
    required String fileName,
    required String documentTitle,
    required List<String> headers,
    required List<List<dynamic>> rows,
    required ExportFormat format,
  }) async {
    if (headers.isEmpty) {
      throw Exception(
        'No columns were selected.',
      );
    }

    if (rows.isEmpty) {
      throw Exception(
        'There is no data to export.',
      );
    }

    final safeName =
    _safeFileName(fileName);

    final safeTitle =
    documentTitle.trim().isEmpty
        ? safeName
        : documentTitle.trim();

    switch (format) {
      case ExportFormat.pdf:
        await _exportPdf(
          fileName: safeName,
          documentTitle: safeTitle,
          headers: headers,
          rows: rows,
        );
        break;

      case ExportFormat.docx:
        await _exportDocx(
          fileName: safeName,
          documentTitle: safeTitle,
          headers: headers,
          rows: rows,
        );
        break;

      case ExportFormat.xlsx:
        await _exportXlsx(
          fileName: safeName,
          documentTitle: safeTitle,
          headers: headers,
          rows: rows,
        );
        break;

      case ExportFormat.csv:
        await _exportCsv(
          fileName: safeName,
          documentTitle: safeTitle,
          headers: headers,
          rows: rows,
        );
        break;

      case ExportFormat.txt:
        await _exportTxt(
          fileName: safeName,
          documentTitle: safeTitle,
          headers: headers,
          rows: rows,
        );
        break;
    }
  }

  // ============================================================
  // PDF
  // ============================================================

  Future<void> _exportPdf({
    required String fileName,
    required String documentTitle,
    required List<String> headers,
    required List<List<dynamic>> rows,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat:
        PdfPageFormat.a4.landscape,
        margin:
        const pw.EdgeInsets.all(24),
        build: (context) {
          return [
            // ----------------------------------------------------
            // CUSTOM TITLE
            // ----------------------------------------------------

            pw.Text(
              documentTitle,
              style: pw.TextStyle(
                fontSize: 20,
                fontWeight:
                pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(
              height: 18,
            ),

            // ----------------------------------------------------
            // ONLY SELECTED DATA
            // ----------------------------------------------------

            pw.TableHelper.fromTextArray(
              headers: headers,

              data: rows
                  .map(
                    (row) => List.generate(
                  headers.length,
                      (index) =>
                      _valueAt(
                        row,
                        index,
                      ),
                ),
              )
                  .toList(),

              border:
              pw.TableBorder.all(
                color:
                PdfColors.grey400,
              ),

              headerStyle:
              pw.TextStyle(
                fontWeight:
                pw.FontWeight.bold,
                fontSize: 9,
              ),

              cellStyle:
              const pw.TextStyle(
                fontSize: 8,
              ),

              cellPadding:
              const pw.EdgeInsets.all(
                5,
              ),

              headerDecoration:
              const pw.BoxDecoration(
                color:
                PdfColors.grey300,
              ),
            ),
          ];
        },
      ),
    );

    final bytes =
    await pdf.save();

    await _shareBytes(
      bytes: bytes,
      fileName:
      '$fileName.pdf',
      mimeType:
      'application/pdf',
    );
  }

  // ============================================================
  // DOCX
  // ============================================================

  Future<void> _exportDocx({
    required String fileName,
    required String documentTitle,
    required List<String> headers,
    required List<List<dynamic>> rows,
  }) async {
    final document =
    docx.loadDocxDocument();

    // ----------------------------------------------------------
    // CUSTOM TITLE
    // ----------------------------------------------------------

    document.addHeading(
      text: documentTitle,
      level: 1,
    );

    // ----------------------------------------------------------
    // TABLE
    // ----------------------------------------------------------

    final table =
    document.addTable(
      rows.length + 1,
      headers.length,
      style: 'Table Grid',
    );

    // ----------------------------------------------------------
    // HEADER
    // ----------------------------------------------------------

    for (
    int column = 0;
    column < headers.length;
    column++
    ) {
      table
          .cell(
        0,
        column,
      )
          .text = headers[column];
    }

    // ----------------------------------------------------------
    // DATA
    // ----------------------------------------------------------

    for (
    int rowIndex = 0;
    rowIndex < rows.length;
    rowIndex++
    ) {
      for (
      int column = 0;
      column < headers.length;
      column++
      ) {
        table
            .cell(
          rowIndex + 1,
          column,
        )
            .text = _valueAt(
          rows[rowIndex],
          column,
        );
      }
    }

    final directory =
    await getTemporaryDirectory();

    final path =
        '${directory.path}/$fileName.docx';

    document.save(path);

    final file =
    File(path);

    if (!await file.exists()) {
      throw Exception(
        'DOCX file could not be created.',
      );
    }

    await _shareFile(
      file,
      mimeType:
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    );
  }

  // ============================================================
  // EXCEL
  // ============================================================

  Future<void> _exportXlsx({
    required String fileName,
    required String documentTitle,
    required List<String> headers,
    required List<List<dynamic>> rows,
  }) async {
    final workbook =
    Excel.createExcel();

    final sheet =
    workbook['Sheet1'];

    // ----------------------------------------------------------
    // CUSTOM TITLE
    // ----------------------------------------------------------

    sheet.appendRow([
      TextCellValue(
        documentTitle,
      ),
    ]);

    sheet.appendRow([]);

    // ----------------------------------------------------------
    // SELECTED HEADERS ONLY
    // ----------------------------------------------------------

    sheet.appendRow(
      headers
          .map(
            (header) =>
            TextCellValue(
              header,
            ),
      )
          .toList(),
    );

    // ----------------------------------------------------------
    // SELECTED DATA ONLY
    // ----------------------------------------------------------

    for (final row in rows) {
      sheet.appendRow(
        List.generate(
          headers.length,
              (index) =>
              TextCellValue(
                _valueAt(
                  row,
                  index,
                ),
              ),
        ),
      );
    }

    final bytes =
    workbook.encode();

    if (bytes == null) {
      throw Exception(
        'Could not create Excel file.',
      );
    }

    await _shareBytes(
      bytes:
      Uint8List.fromList(
        bytes,
      ),
      fileName:
      '$fileName.xlsx',
      mimeType:
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    );
  }

  // ============================================================
  // CSV
  // ============================================================

  Future<void> _exportCsv({
    required String fileName,
    required String documentTitle,
    required List<String> headers,
    required List<List<dynamic>> rows,
  }) async {
    final buffer =
    StringBuffer();

    // ----------------------------------------------------------
    // CUSTOM TITLE
    // ----------------------------------------------------------

    buffer.writeln(
      _csvEscape(
        documentTitle,
      ),
    );

    buffer.writeln();

    // ----------------------------------------------------------
    // HEADERS
    // ----------------------------------------------------------

    buffer.writeln(
      headers
          .map(_csvEscape)
          .join(','),
    );

    // ----------------------------------------------------------
    // DATA
    // ----------------------------------------------------------

    for (final row in rows) {
      buffer.writeln(
        List.generate(
          headers.length,
              (index) =>
              _csvEscape(
                _valueAt(
                  row,
                  index,
                ),
              ),
        ).join(','),
      );
    }

    final bytes =
    Uint8List.fromList(
      buffer
          .toString()
          .codeUnits,
    );

    await _shareBytes(
      bytes: bytes,
      fileName:
      '$fileName.csv',
      mimeType:
      'text/csv',
    );
  }

  // ============================================================
  // TXT
  // ============================================================

  Future<void> _exportTxt({
    required String fileName,
    required String documentTitle,
    required List<String> headers,
    required List<List<dynamic>> rows,
  }) async {
    final buffer =
    StringBuffer();

    // ----------------------------------------------------------
    // CUSTOM TITLE
    // ----------------------------------------------------------

    buffer.writeln(
      documentTitle,
    );

    buffer.writeln();

    // ----------------------------------------------------------
    // HEADERS
    // ----------------------------------------------------------

    buffer.writeln(
      headers.join(' | '),
    );

    buffer.writeln(
      '-' * 100,
    );

    // ----------------------------------------------------------
    // DATA
    // ----------------------------------------------------------

    for (final row in rows) {
      buffer.writeln(
        List.generate(
          headers.length,
              (index) =>
              _valueAt(
                row,
                index,
              ),
        ).join(' | '),
      );
    }

    final bytes =
    Uint8List.fromList(
      buffer
          .toString()
          .codeUnits,
    );

    await _shareBytes(
      bytes: bytes,
      fileName:
      '$fileName.txt',
      mimeType:
      'text/plain',
    );
  }

  // ============================================================
  // SHARE BYTES
  // ============================================================

  Future<void> _shareBytes({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    final directory =
    await getTemporaryDirectory();

    final file = File(
      '${directory.path}/$fileName',
    );

    await file.writeAsBytes(
      bytes,
      flush: true,
    );

    await _shareFile(
      file,
      mimeType: mimeType,
    );
  }

  // ============================================================
  // SHARE FILE
  // ============================================================

  Future<void> _shareFile(
      File file, {
        required String mimeType,
      }) async {
    await SharePlus.instance.share(
      ShareParams(
        title:
        file.path.split(
          Platform.pathSeparator,
        ).last,
        files: [
          XFile(
            file.path,
            mimeType: mimeType,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CELL VALUE
  // ============================================================

  String _valueAt(
      List<dynamic> row,
      int index,
      ) {
    if (index < 0 ||
        index >= row.length) {
      return '';
    }

    final value =
    row[index];

    if (value == null) {
      return '';
    }

    // ----------------------------------------------------------
    // DOUBLE
    // 9488344941.0 → 9488344941
    // ----------------------------------------------------------

    if (value is double) {
      if (value.isFinite &&
          value ==
              value.truncateToDouble()) {
        return value
            .toInt()
            .toString();
      }
    }

    // ----------------------------------------------------------
    // NUMBER
    // ----------------------------------------------------------

    if (value is num) {
      if (value ==
          value.toInt()) {
        return value
            .toInt()
            .toString();
      }
    }

    final text =
    value.toString().trim();

    // ----------------------------------------------------------
    // STRING NUMBER
    // 9488344941.0 → 9488344941
    // ----------------------------------------------------------

    final wholeNumber =
    RegExp(
      r'^(-?\d+)\.0+$',
    );

    final match =
    wholeNumber.firstMatch(
      text,
    );

    if (match != null) {
      return match.group(1)!;
    }

    return text;
  }

  // ============================================================
  // CSV ESCAPE
  // ============================================================

  String _csvEscape(
      String value,
      ) {
    if (value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r')) {
      return '"${value.replaceAll('"', '""')}"';
    }

    return value;
  }

  // ============================================================
  // SAFE FILE NAME
  // ============================================================

  String _safeFileName(
      String value,
      ) {
    final cleaned =
    value
        .replaceAll(
      RegExp(
        r'[<>:"/\\|?*]',
      ),
      '_',
    )
        .trim();

    if (cleaned.isEmpty) {
      return 'Smart_Excel_Export';
    }

    return cleaned;
  }
}