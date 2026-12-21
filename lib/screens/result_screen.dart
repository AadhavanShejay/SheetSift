
import 'package:material_ui/material_ui.dart';

import '../../models/excel_data.dart';
import '../../services/export_service.dart';

class ResultScreen extends StatelessWidget {
  final ExcelData sheet;
  final List<String> selectedHeaders;
  final Map<String, Set<String>> selectedValues;

  const ResultScreen({
    super.key,
    required this.sheet,
    required this.selectedHeaders,
    required this.selectedValues,
  });

  // ============================================================
  // FIND ORIGINAL COLUMN INDEX
  // ============================================================

  int _columnIndex(
      String header,
      ) {
    return sheet.headers.indexOf(
      header,
    );
  }

  // ============================================================
  // GET CELL VALUE
  // ============================================================

  String _cellValue(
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
    // FIX WHOLE NUMBERS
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
    // FIX STRING NUMBERS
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
  // CHECK ROW MATCH
  // ============================================================

  bool _rowMatches(
      List<dynamic> row,
      ) {
    for (final entry
    in selectedValues.entries) {
      final header =
          entry.key;

      final allowedValues =
          entry.value;

      // Empty = no filter.
      if (allowedValues.isEmpty) {
        continue;
      }

      final index =
      _columnIndex(header);

      if (index == -1) {
        continue;
      }

      final value =
      _cellValue(
        row,
        index,
      );

      // --------------------------------------------------------
      // MULTIPLE VALUES IN SAME HEADER
      // = OR
      // --------------------------------------------------------

      final matches =
      allowedValues.any(
            (selectedValue) =>
        value.toLowerCase() ==
            selectedValue
                .toLowerCase(),
      );

      // --------------------------------------------------------
      // DIFFERENT HEADERS
      // = AND
      // --------------------------------------------------------

      if (!matches) {
        return false;
      }
    }

    return true;
  }

  // ============================================================
  // FILTERED ORIGINAL ROWS
  // ============================================================

  List<List<dynamic>>
  get filteredRows {
    return sheet.rows
        .where(
      _rowMatches,
    )
        .toList();
  }

  // ============================================================
  // THIS IS THE IMPORTANT FIX
  //
  // Convert the original full Excel rows into rows containing
  // ONLY the selected columns.
  //
  // Example:
  //
  // Original row:
  // [Name, Phone, Dept, Year, OnStage, OffStage, TeamMembers,...]
  //
  // Selected:
  // Name, Phone, Dept, Year, OnStage, TeamMembers
  //
  // Export row becomes:
  // [Name, Phone, Dept, Year, OnStage, TeamMembers]
  // ============================================================

  List<List<dynamic>>
  get _exportRows {
    final result =
    <List<dynamic>>[];

    // ----------------------------------------------------------
    // Find actual column positions once.
    // ----------------------------------------------------------

    final selectedIndexes =
    selectedHeaders.map(
          (header) {
        return _columnIndex(
          header,
        );
      },
    ).toList();

    // ----------------------------------------------------------
    // Create projected rows.
    // ----------------------------------------------------------

    for (final originalRow
    in filteredRows) {
      final newRow =
      <dynamic>[];

      for (final index
      in selectedIndexes) {
        if (index >= 0 &&
            index <
                originalRow.length) {
          newRow.add(
            originalRow[index],
          );
        } else {
          newRow.add(null);
        }
      }

      result.add(
        newRow,
      );
    }

    return result;
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(
      BuildContext context,
      ) {
    final rows =
        filteredRows;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Your Data',
          style: TextStyle(
            fontWeight:
            FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding:
            const EdgeInsets.only(
              right: 16,
            ),
            child: Center(
              child: Text(
                '${rows.length} results',
                style:
                const TextStyle(
                  fontWeight:
                  FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: Padding(
          padding:
          const EdgeInsets.all(16),
          child: Column(
            children: [
              // ==================================================
              // SUMMARY
              // ==================================================

              _buildSummary(
                context,
                rows.length,
              ),

              const SizedBox(
                height: 14,
              ),

              // ==================================================
              // TABLE
              // ==================================================

              Expanded(
                child: rows.isEmpty
                    ? _buildNoResults()
                    : _buildTable(
                  rows,
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              // ==================================================
              // BOTTOM BUTTONS
              // ==================================================

              Row(
                children: [
                  Expanded(
                    child:
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(
                          context,
                        );
                      },
                      icon: const Icon(
                        Icons
                            .edit_rounded,
                      ),
                      label: const Text(
                        'Modify Selection',
                      ),
                    ),
                  ),

                  const SizedBox(
                    width: 12,
                  ),

                  Expanded(
                    child:
                    FilledButton.icon(
                      onPressed:
                      rows.isEmpty
                          ? null
                          : () {
                        _showExportOptions(
                          context,
                        );
                      },
                      icon: const Icon(
                        Icons
                            .download_rounded,
                      ),
                      label: const Text(
                        'Export',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SUMMARY
  // ============================================================

  Widget _buildSummary(
      BuildContext context,
      int resultCount,
      ) {
    final activeFilters =
        selectedValues.entries
            .where(
              (entry) =>
          entry.value.isNotEmpty,
        )
            .length;

    return Container(
      width: double.infinity,
      padding:
      const EdgeInsets.all(16),
      decoration:
      BoxDecoration(
        borderRadius:
        BorderRadius.circular(16),
        border: Border.all(
          color:
          Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding:
            const EdgeInsets.all(12),
            decoration:
            BoxDecoration(
              borderRadius:
              BorderRadius.circular(
                12,
              ),
              color: Theme.of(
                context,
              )
                  .colorScheme
                  .primary
                  .withValues(
                alpha: 0.10,
              ),
            ),
            child: Icon(
              Icons
                  .table_view_rounded,
              color: Theme.of(
                context,
              )
                  .colorScheme
                  .primary,
            ),
          ),

          const SizedBox(
            width: 14,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  '$resultCount matching rows',
                  style:
                  const TextStyle(
                    fontSize: 18,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 3,
                ),

                Text(
                  '${selectedHeaders.length} columns selected'
                      '${activeFilters > 0 ? ' • $activeFilters filters' : ''}',
                  style: TextStyle(
                    color:
                    Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TABLE
  // ============================================================

  Widget _buildTable(
      List<List<dynamic>> rows,
      ) {
    return Container(
      decoration:
      BoxDecoration(
        borderRadius:
        BorderRadius.circular(16),
        border: Border.all(
          color:
          Colors.grey.shade300,
        ),
      ),
      clipBehavior:
      Clip.antiAlias,
      child: Scrollbar(
        thumbVisibility: true,
        child:
        SingleChildScrollView(
          scrollDirection:
          Axis.horizontal,
          child:
          SingleChildScrollView(
            scrollDirection:
            Axis.vertical,
            child: DataTable(
              columnSpacing: 28,
              headingRowHeight: 54,
              dataRowMinHeight: 48,
              dataRowMaxHeight: 70,

              // ------------------------------------------------
              // SELECTED HEADERS ONLY
              // ------------------------------------------------

              columns:
              selectedHeaders
                  .map(
                    (
                    header,
                    ) =>
                    DataColumn(
                      label: Text(
                        header,
                        style:
                        const TextStyle(
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ),
              )
                  .toList(),

              // ------------------------------------------------
              // FILTERED ROWS
              // ------------------------------------------------

              rows:
              rows.map(
                    (row) {
                  return DataRow(
                    cells:
                    selectedHeaders
                        .map(
                          (header) {
                        final index =
                        _columnIndex(
                          header,
                        );

                        return DataCell(
                          ConstrainedBox(
                            constraints:
                            const BoxConstraints(
                              maxWidth:
                              250,
                            ),
                            child:
                            Text(
                              _cellValue(
                                row,
                                index,
                              ),
                              maxLines:
                              3,
                              overflow:
                              TextOverflow
                                  .ellipsis,
                            ),
                          ),
                        );
                      },
                    ).toList(),
                  );
                },
              ).toList(),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // NO RESULTS
  // ============================================================

  Widget _buildNoResults() {
    return Container(
      width: double.infinity,
      decoration:
      BoxDecoration(
        borderRadius:
        BorderRadius.circular(16),
        border: Border.all(
          color:
          Colors.grey.shade300,
        ),
      ),
      child: const Center(
        child: Column(
          mainAxisSize:
          MainAxisSize.min,
          children: [
            Icon(
              Icons
                  .search_off_rounded,
              size: 56,
            ),

            SizedBox(
              height: 12,
            ),

            Text(
              'No matching data found',
              style:
              TextStyle(
                fontSize: 20,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            SizedBox(
              height: 6,
            ),

            Text(
              'Try changing your selected values.',
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // EXPORT OPTIONS
  // ============================================================

  void _showExportOptions(
      BuildContext context,
      ) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor:
      Theme.of(context)
          .scaffoldBackgroundColor,
      builder: (
          sheetContext,
          ) {
        return SafeArea(
          child: ConstrainedBox(
            constraints:
            BoxConstraints(
              maxHeight:
              MediaQuery.of(
                sheetContext,
              ).size.height *
                  0.82,
            ),
            child:
            SingleChildScrollView(
              padding:
              const EdgeInsets.fromLTRB(
                20,
                4,
                20,
                20,
              ),
              child: Column(
                mainAxisSize:
                MainAxisSize.min,
                children: [
                  const Text(
                    'Export Your Data',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 6,
                  ),

                  Text(
                    '${filteredRows.length} rows • '
                        '${selectedHeaders.length} columns',
                    style: TextStyle(
                      color:
                      Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(
                    height: 18,
                  ),

                  // ------------------------------------------------
                  // EXCEL
                  // ------------------------------------------------

                  _exportOption(
                    context: sheetContext,
                    pageContext: context,
                    icon: Icons.table_chart_rounded,
                    title: 'Excel',
                    subtitle: 'New Excel spreadsheet (.xlsx)',
                    format: ExportFormat.xlsx,
                  ),

                  // ------------------------------------------------
                  // PDF
                  // ------------------------------------------------

                  _exportOption(
                    context:
                    sheetContext,
                    pageContext: context,
                    icon: Icons
                        .picture_as_pdf_rounded,
                    title: 'PDF',
                    subtitle:
                    'Printable document (.pdf)',
                    format:
                    ExportFormat.pdf,
                  ),

                  // ------------------------------------------------
                  // WORD
                  // ------------------------------------------------

                  _exportOption(
                    context:
                    sheetContext, pageContext: context,
                    icon: Icons
                        .description_rounded,
                    title:
                    'Word Document',
                    subtitle:
                    'Editable Word file (.docx)',
                    format:
                    ExportFormat.docx,
                  ),

                  // ------------------------------------------------
                  // CSV
                  // ------------------------------------------------

                  _exportOption(
                    context:
                    sheetContext, pageContext: context,
                    icon: Icons
                        .grid_on_rounded,
                    title: 'CSV',
                    subtitle:
                    'Comma-separated data (.csv)',
                    format:
                    ExportFormat.csv,
                  ),

                  // ------------------------------------------------
                  // TEXT
                  // ------------------------------------------------

                  _exportOption(
                    context:
                    sheetContext, pageContext: context,
                    icon: Icons
                        .text_snippet_rounded,
                    title: 'Text',
                    subtitle:
                    'Plain text file (.txt)',
                    format:
                    ExportFormat.txt,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // EXPORT OPTION
  // ============================================================


  Widget _exportOption({
    required BuildContext context,
    required BuildContext pageContext,
    required IconData icon,
    required String title,
    required String subtitle,
    required ExportFormat format,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () async {
        Navigator.pop(context);

        await _askFileNameAndExport(
          pageContext,
          format,
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: Theme.of(pageContext)
                    .colorScheme.primary
                    .withValues(alpha: 0.08),
              ),
              child: Icon(
                icon,
                size: 34,
                color: Theme.of(pageContext).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Colors.grey.shade700,
              size: 30,
            ),
          ],
        ),
      ),
    );
  }


  // ============================================================
  // FILE NAME DIALOG
  // ============================================================


  Future<void> _askFileNameAndExport(
      BuildContext context,
      ExportFormat format,
      ) async {
    if (!context.mounted) return;

    final fileName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return _FileNameDialog(
          initialName: _defaultFileName(),
        );
      },
    );

    if (!context.mounted) return;

    if (fileName == null || fileName.trim().isEmpty) {
      return;
    }

    await _performExport(
      context,
      fileName.trim(),
      format,
    );
  }


  // ============================================================
  // DEFAULT FILE NAME
  // ============================================================

  String _defaultFileName() {
    return 'Selected_Data';
  }

  // ============================================================
  // PERFORM EXPORT
  // ============================================================

  Future<void> _performExport(
      BuildContext context,
      String fileName,
      ExportFormat format,
      ) async {
    try {
      // --------------------------------------------------------
      // IMPORTANT:
      //
      // _exportRows is NOT the original Excel rows.
      //
      // It contains ONLY:
      //
      // 1. Rows that passed the filters.
      // 2. Columns selected by the user.
      // --------------------------------------------------------

      final rows =
          _exportRows;

      if (rows.isEmpty) {
        throw Exception(
          'There is no data to export.',
        );
      }

      await ExportService()
          .export(
        fileName:
        fileName,

        // This is displayed INSIDE the document.
        documentTitle:
        fileName,

        // ONLY selected headers.
        headers:
        selectedHeaders,

        // ONLY selected rows + selected columns.
        rows:
        rows,

        format:
        format,
      );

      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          content: Text(
            '$fileName exported successfully.',
          ),
          behavior:
          SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          content: Text(
            'Export failed: $e',
          ),
          behavior:
          SnackBarBehavior.floating,
        ),
      );
    }
  }

}




class _FileNameDialog extends StatefulWidget {
  final String initialName;

  const _FileNameDialog({
    required this.initialName,
  });

  @override
  State<_FileNameDialog> createState() =>
      _FileNameDialogState();
}

class _FileNameDialogState extends State<_FileNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(
      text: widget.initialName,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();

    if (name.isEmpty) return;

    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Name Your File',
        style: TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        decoration: const InputDecoration(
          labelText: 'File name',
          hintText: 'Enter file name',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Export'),
        ),
      ],
    );
  }
}
