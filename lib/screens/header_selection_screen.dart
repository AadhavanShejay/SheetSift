
import 'package:material_ui/material_ui.dart';

import '../../models/excel_data.dart';
import '../../models/header_match.dart';
import '../../services/header_match_service.dart';
import '../screens/result_screen.dart';

class HeaderSelectionScreen extends StatefulWidget {
  final List<ExcelData> sheets;

  const HeaderSelectionScreen({
    super.key,
    required this.sheets,
  });

  @override
  State<HeaderSelectionScreen> createState() =>
      _HeaderSelectionScreenState();
}

class _HeaderSelectionScreenState
    extends State<HeaderSelectionScreen> {
  late ExcelData selectedSheet;

  final TextEditingController requestController =
  TextEditingController();

  final HeaderMatchService matchService =
  HeaderMatchService();

  List<HeaderMatch> matches = [];

  // ============================================================
  // SELECTED VALUES FOR EACH HEADER
  //
  // Example:
  //
  // {
  //   "On Stage Events": {"Dance", "Singing"},
  //   "Department": {"ECE", "CSE"}
  // }
  // ============================================================

  final Map<String, Set<String>> selectedValues = {};

  @override
  void initState() {
    super.initState();

    selectedSheet = widget.sheets.first;
  }

  @override
  void dispose() {
    requestController.dispose();
    super.dispose();
  }

  // ============================================================
  // PROCESS USER REQUEST
  // ============================================================

  void findRequestedHeaders() {
    final text = requestController.text.trim();

    if (text.isEmpty) {
      _showMessage(
        'Tell me which headers you need.',
      );
      return;
    }

    final requestedHeaders = _splitRequest(text);

    final result = matchService.matchHeaders(
      requestedHeaders: requestedHeaders,
      excelHeaders: selectedSheet.headers,
    );

    setState(() {
      matches = result;

      // Remove filters that no longer belong to
      // the currently requested headers.
      final validHeaders = result
          .where((match) => match.matchedHeader != null)
          .map((match) => match.matchedHeader!)
          .toSet();

      selectedValues.removeWhere(
            (header, values) => !validHeaders.contains(header),
      );
    });
  }

  // ============================================================
  // SPLIT REQUEST
  // ============================================================

  List<String> _splitRequest(String text) {
    return text
        .split(RegExp(r',|\n|;'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  // ============================================================
  // GET UNIQUE VALUES FOR A HEADER
  // ============================================================

  List<String> getUniqueValues(String header) {
    final headerIndex =
    selectedSheet.headers.indexOf(header);

    if (headerIndex == -1) {
      return [];
    }

    final values = <String>{};

    for (final row in selectedSheet.rows) {
      if (headerIndex >= row.length) {
        continue;
      }

      final value = row[headerIndex];

      if (value == null) {
        continue;
      }

      final text = value.toString().trim();

      if (text.isEmpty) {
        continue;
      }

      values.add(text);
    }

    final result = values.toList();

    result.sort(
          (a, b) => a.toLowerCase().compareTo(
        b.toLowerCase(),
      ),
    );

    return result;
  }

  // ============================================================
  // OPEN VALUE SELECTOR
  // ============================================================

  Future<void> showValueSelector(
      String header,
      ) async {
    final values = getUniqueValues(header);

    if (values.isEmpty) {
      _showMessage(
        'No values found for "$header".',
      );
      return;
    }

    final existingSelection =
        selectedValues[header] ?? <String>{};

    final result = await showDialog<Set<String>>(
      context: context,
      builder: (context) {
        return _ValueSelectionDialog(
          header: header,
          values: values,
          initiallySelected:
          Set<String>.from(existingSelection),
        );
      },
    );

    if (result == null) {
      return;
    }

    setState(() {
      if (result.isEmpty) {
        selectedValues.remove(header);
      } else {
        selectedValues[header] =
        Set<String>.from(result);
      }
    });
  }

  // ============================================================
  // CLEAR ALL VALUE FILTERS
  // ============================================================

  void clearAllValueFilters() {
    setState(() {
      selectedValues.clear();
    });
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Select Your Data',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${selectedSheet.rowCount} rows • '
                    '${selectedSheet.columnCount} columns',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ),
        ],
      ),

      // ==========================================================
      // NO WHOLE PAGE SCROLL
      // ==========================================================

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // ====================================================
              // SHEET SELECTOR
              // ====================================================

              Row(
                children: [
                  const Icon(
                    Icons.table_chart_rounded,
                  ),

                  const SizedBox(width: 10),

                  const Text(
                    'Sheet:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child:
                    DropdownButtonFormField<String>(
                      initialValue:
                      selectedSheet.sheetName,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                        contentPadding:
                        const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                      items: widget.sheets
                          .map(
                            (sheet) =>
                            DropdownMenuItem<String>(
                              value: sheet.sheetName,
                              child: Text(
                                sheet.sheetName,
                                overflow:
                                TextOverflow.ellipsis,
                              ),
                            ),
                      )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }

                        final sheet =
                        widget.sheets.firstWhere(
                              (item) =>
                          item.sheetName == value,
                        );

                        setState(() {
                          selectedSheet = sheet;
                          matches = [];
                          selectedValues.clear();
                        });
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // ====================================================
              // REQUEST
              // ====================================================

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'What data do you need?',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              TextField(
                controller: requestController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText:
                  'Example: student name, event, participants, college',
                  prefixIcon: const Icon(
                    Icons.auto_awesome,
                  ),
                  suffixIcon: IconButton(
                    tooltip: 'Find data',
                    onPressed:
                    findRequestedHeaders,
                    icon: const Icon(
                      Icons.search_rounded,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius:
                    BorderRadius.circular(16),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                onSubmitted: (_) {
                  findRequestedHeaders();
                },
              ),

              const SizedBox(height: 14),

              // ====================================================
              // FIND BUTTON
              // ====================================================

              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed:
                  findRequestedHeaders,
                  icon: const Icon(
                    Icons.auto_awesome,
                  ),
                  label: const Text(
                    'Find My Data',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // ====================================================
              // CONTENT
              // ====================================================

              Expanded(
                child: matches.isEmpty
                    ? _buildAvailableHeaders()
                    : _buildMatches(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // AVAILABLE HEADERS
  // ============================================================

  Widget _buildAvailableHeaders() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Text(
            'Available Headers',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Your Excel file contains '
                '${selectedSheet.headers.length} headers.',
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),

          const SizedBox(height: 14),

          Expanded(
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: selectedSheet.headers
                    .map(
                      (header) => ActionChip(
                    avatar: const Icon(
                      Icons.view_column_rounded,
                      size: 16,
                    ),
                    label: Text(header),
                    onPressed: () {
                      requestController.text =
                          header;

                      findRequestedHeaders();
                    },
                  ),
                )
                    .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MATCH RESULTS
  // ============================================================

  Widget _buildMatches() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: Column(
        children: [
          // ------------------------------------------------------
          // HEADER
          // ------------------------------------------------------

          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                const Icon(
                  Icons.auto_awesome,
                ),

                const SizedBox(width: 10),

                const Expanded(
                  child: Text(
                    'Smart Matches',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                if (selectedValues.isNotEmpty)
                  TextButton.icon(
                    onPressed:
                    clearAllValueFilters,
                    icon: const Icon(
                      Icons.clear_all,
                      size: 18,
                    ),
                    label: const Text(
                      'Clear Filters',
                    ),
                  ),

                Text(
                  '${matches.length} requested',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // ------------------------------------------------------
          // MATCH LIST
          // ------------------------------------------------------

          Expanded(
            child: ListView.builder(
              itemCount: matches.length,
              itemBuilder: (context, index) {
                final match = matches[index];

                return _MatchTile(
                  match: match,
                  selectedValueCount:
                  match.matchedHeader == null
                      ? 0
                      : selectedValues[
                  match.matchedHeader!]
                      ?.length ??
                      0,
                  onSelectAlternative:
                      (alternative) {
                    setState(() {
                      matches[index] =
                          HeaderMatch(
                            requestedHeader:
                            match.requestedHeader,
                            matchedHeader:
                            alternative,
                            matchType:
                            MatchType.partial,
                            confidence: 1.0,
                          );
                    });
                  },
                  onChooseValues:
                  match.matchedHeader == null
                      ? null
                      : () {
                    showValueSelector(
                      match.matchedHeader!,
                    );
                  },
                );
              },
            ),
          ),

          const Divider(height: 1),

          // ------------------------------------------------------
          // GENERATE BUTTON
          // ------------------------------------------------------

          Padding(
            padding: const EdgeInsets.all(14),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: _canContinue()
                    ? _continueWithMatches
                    : null,
                icon: const Icon(
                  Icons.table_view_rounded,
                ),
                label: const Text(
                  'Generate Data Table',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CAN CONTINUE
  // ============================================================

  bool _canContinue() {
    return matches.isNotEmpty &&
        matches.every(
              (match) => match.matchedHeader != null,
        );
  }

  // ============================================================
  // CONTINUE
  // ============================================================

  void _continueWithMatches() {
    final selectedHeaders = matches
        .where(
          (match) => match.matchedHeader != null,
    )
        .map(
          (match) => match.matchedHeader!,
    )
        .toList();

    if (selectedHeaders.isEmpty) {
      _showMessage(
        'Please select at least one header.',
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ResultScreen(
          sheet: selectedSheet,
          selectedHeaders: selectedHeaders,
          selectedValues: Map<String, Set<String>>.from(
            selectedValues.map(
                  (key, value) => MapEntry(
                key,
                Set<String>.from(value),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================
// MATCH TILE
// =============================================================

class _MatchTile extends StatelessWidget {
  final HeaderMatch match;
  final Function(String) onSelectAlternative;
  final VoidCallback? onChooseValues;
  final int selectedValueCount;

  const _MatchTile({
    required this.match,
    required this.onSelectAlternative,
    required this.onChooseValues,
    required this.selectedValueCount,
  });

  @override
  Widget build(BuildContext context) {
    final Color iconColor;
    final IconData icon;

    switch (match.matchType) {
      case MatchType.exact:
        iconColor = Colors.green;
        icon = Icons.check_circle_rounded;
        break;

      case MatchType.synonym:
        iconColor = Colors.blue;
        icon = Icons.auto_awesome;
        break;

      case MatchType.fuzzy:
        iconColor = Colors.orange;
        icon = Icons.compare_arrows_rounded;
        break;

      case MatchType.partial:
        iconColor = Colors.orange;
        icon = Icons.link_rounded;
        break;

      case MatchType.ambiguous:
        iconColor = Colors.deepOrange;
        icon = Icons.help_rounded;
        break;

      case MatchType.notFound:
        iconColor = Colors.red;
        icon = Icons.error_rounded;
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: iconColor.withValues(alpha: 0.06),
          border: Border.all(
            color: iconColor.withValues(alpha: 0.18),
          ),
        ),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            // ----------------------------------------------------
            // MATCH HEADER
            // ----------------------------------------------------

            Row(
              children: [
                Icon(
                  icon,
                  color: iconColor,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        match.requestedHeader,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (match.matchedHeader != null)
                        Text(
                          match.matchedHeader!,
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 13,
                          ),
                        ),
                    ],
                  ),
                ),

                if (match.matchedHeader != null)
                  Text(
                    '${(match.confidence * 100).round()}%',
                    style: TextStyle(
                      color: iconColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 10),

            // ----------------------------------------------------
            // AMBIGUOUS
            // ----------------------------------------------------

            if (match.matchedHeader == null &&
                match.alternatives.isNotEmpty)
              Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Which one did you mean?',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: match.alternatives
                        .map(
                          (alternative) =>
                          OutlinedButton(
                            onPressed: () =>
                                onSelectAlternative(
                                  alternative,
                                ),
                            child: Text(
                              alternative,
                            ),
                          ),
                    )
                        .toList(),
                  ),
                ],
              )

            // ----------------------------------------------------
            // NOT FOUND
            // ----------------------------------------------------

            else if (match.matchedHeader == null)
              const Text(
                'No suitable header found.',
                style: TextStyle(
                  color: Colors.red,
                ),
              )

            // ----------------------------------------------------
            // MATCHED HEADER
            // ----------------------------------------------------

            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onChooseValues,
                      icon: Icon(
                        selectedValueCount > 0
                            ? Icons.filter_alt_rounded
                            : Icons.list_rounded,
                        size: 18,
                      ),
                      label: Text(
                        selectedValueCount > 0
                            ? '$selectedValueCount values selected'
                            : 'Choose values',
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// =============================================================
// VALUE SELECTION DIALOG
// =============================================================

class _ValueSelectionDialog
    extends StatefulWidget {
  final String header;
  final List<String> values;
  final Set<String> initiallySelected;

  const _ValueSelectionDialog({
    required this.header,
    required this.values,
    required this.initiallySelected,
  });

  @override
  State<_ValueSelectionDialog> createState() =>
      _ValueSelectionDialogState();
}

class _ValueSelectionDialogState
    extends State<_ValueSelectionDialog> {
  late Set<String> selected;

  final TextEditingController searchController =
  TextEditingController();

  String searchText = '';

  @override
  void initState() {
    super.initState();

    selected =
    Set<String>.from(widget.initiallySelected);

    searchController.addListener(() {
      setState(() {
        searchText =
            searchController.text.toLowerCase().trim();
      });
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<String> get filteredValues {
    if (searchText.isEmpty) {
      return widget.values;
    }

    return widget.values.where((value) {
      return value
          .toLowerCase()
          .contains(searchText);
    }).toList();
  }

  void selectAll() {
    setState(() {
      selected.addAll(filteredValues);
    });
  }

  void clearAll() {
    setState(() {
      selected.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = filteredValues;

    return AlertDialog(
      title: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Text(
            'Choose Values',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            widget.header,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),

      content: SizedBox(
        width: 500,
        height: 450,
        child: Column(
          children: [
            // ----------------------------------------------------
            // SEARCH
            // ----------------------------------------------------

            TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search values...',
                prefixIcon:
                const Icon(Icons.search),
                suffixIcon: searchText.isNotEmpty
                    ? IconButton(
                  onPressed: () {
                    searchController.clear();
                  },
                  icon: const Icon(
                    Icons.clear,
                  ),
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // ----------------------------------------------------
            // ACTIONS
            // ----------------------------------------------------

            Row(
              children: [
                Text(
                  '${selected.length} selected',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const Spacer(),

                TextButton(
                  onPressed: selectAll,
                  child: const Text(
                    'Select All',
                  ),
                ),

                TextButton(
                  onPressed: clearAll,
                  child: const Text(
                    'Clear',
                  ),
                ),
              ],
            ),

            const Divider(),

            // ----------------------------------------------------
            // VALUES
            // ----------------------------------------------------

            Expanded(
              child: filtered.isEmpty
                  ? const Center(
                child: Text(
                  'No values found.',
                ),
              )
                  : ListView.builder(
                itemCount: filtered.length,
                itemBuilder:
                    (context, index) {
                  final value =
                  filtered[index];

                  final isSelected =
                  selected.contains(
                    value,
                  );

                  return CheckboxListTile(
                    value: isSelected,
                    dense: true,
                    controlAffinity:
                    ListTileControlAffinity
                        .leading,
                    title: Text(
                      value,
                      maxLines: 2,
                      overflow:
                      TextOverflow.ellipsis,
                    ),
                    onChanged: (checked) {
                      setState(() {
                        if (checked == true) {
                          selected.add(value);
                        } else {
                          selected.remove(value);
                        }
                      });
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),

      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text(
            'Cancel',
          ),
        ),

        FilledButton(
          onPressed: () {
            Navigator.pop(
              context,
              selected,
            );
          },
          child: const Text(
            'Apply',
          ),
        ),
      ],
    );
  }
}