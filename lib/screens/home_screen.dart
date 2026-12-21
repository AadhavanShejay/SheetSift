import 'dart:io';

import 'package:file_picker/file_picker.dart';

import 'package:material_ui/material_ui.dart';
import '../models/excel_data.dart';
import '../services/excel_service.dart';

import '../screens/header_selection_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? selectedFileName;
  String? selectedFilePath;
  bool isLoading = false;

  final ExcelService _excelService = ExcelService();

  List<ExcelData> loadedSheets = [];

  Future<void> pickExcelFile() async {
    setState(() {
      isLoading = true;
    });

    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls', 'csv'],
      );

      if (files.isEmpty) {
        setState(() {
          isLoading = false;
        });
        return;
      }

      final file = files.first;

      if (file.path == null) {
        throw Exception('Unable to access the selected file.');
      }

      final selectedFile = File(file.path!);

      if (!await selectedFile.exists()) {
        throw Exception('Selected file does not exist.');
      }

      setState(() {
        selectedFileName = file.name;
        selectedFilePath = file.path;
        isLoading = false;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${file.name} selected successfully'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void removeSelectedFile() {
    setState(() {
      selectedFileName = null;
      selectedFilePath = null;
    });
  }

  Future<void> continueToNextStep() async {
    if (selectedFilePath == null ||
        selectedFileName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select an Excel file first.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final sheets = await _excelService.readExcelFile(
        filePath: selectedFilePath!,
        fileName: selectedFileName!,
      );

      setState(() {
        loadedSheets = sheets;
        isLoading = false;
      });

      if (!mounted) return;

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => HeaderSelectionScreen(
            sheets: sheets,
          ),
        ),
      );

      // We'll navigate to the sheet/header selection screen here
      // in the next step.
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not read Excel file: $e',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text(
          'SheetSift',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;

            final isSmallScreen = height < 650;
            final horizontalPadding = width < 600 ? 20.0 : 40.0;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 750,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: isSmallScreen ? 10 : 24,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // -------------------------------------------------
                      // APP ICON
                      // -------------------------------------------------
                      Container(
                        width: isSmallScreen ? 70 : 90,
                        height: isSmallScreen ? 70 : 90,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.table_chart_rounded,
                          size: isSmallScreen ? 38 : 48,
                          color: theme.colorScheme.primary,
                        ),
                      ),

                      SizedBox(
                        height: isSmallScreen ? 12 : 20,
                      ),

                      // -------------------------------------------------
                      // TITLE
                      // -------------------------------------------------
                      Text(
                        'Excel Smart Selector',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isSmallScreen ? 24 : 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // -------------------------------------------------
                      // DESCRIPTION
                      // -------------------------------------------------
                      Text(
                        'Get exactly the data you need from large Excel sheets.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isSmallScreen ? 13 : 16,
                          color: Colors.grey.shade700,
                        ),
                      ),

                      SizedBox(
                        height: isSmallScreen ? 18 : 30,
                      ),

                      // -------------------------------------------------
                      // FILE CARD
                      // -------------------------------------------------
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(
                          isSmallScreen ? 18 : 28,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.grey.shade300,
                          ),
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 20,
                              spreadRadius: 0,
                              offset: const Offset(0, 8),
                              color: Colors.black.withValues(
                                alpha: 0.06,
                              ),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.upload_file_rounded,
                              size: isSmallScreen ? 36 : 48,
                              color: theme.colorScheme.primary,
                            ),

                            SizedBox(
                              height: isSmallScreen ? 8 : 14,
                            ),

                            Text(
                              'Select your Excel file',
                              style: TextStyle(
                                fontSize: isSmallScreen ? 17 : 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              'XLSX • XLS • CSV',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),

                            SizedBox(
                              height: isSmallScreen ? 14 : 20,
                            ),

                            // -------------------------------------------------
                            // CHOOSE FILE BUTTON
                            // -------------------------------------------------
                            SizedBox(
                              width: double.infinity,
                              height: isSmallScreen ? 46 : 52,
                              child: FilledButton.icon(
                                onPressed: isLoading
                                    ? null
                                    : pickExcelFile,
                                icon: isLoading
                                    ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child:
                                  CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                                    : const Icon(
                                  Icons.folder_open_rounded,
                                ),
                                label: Text(
                                  isLoading
                                      ? 'Selecting...'
                                      : 'Choose Excel File',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(
                        height: isSmallScreen ? 12 : 18,
                      ),

                      // -------------------------------------------------
                      // SELECTED FILE CARD
                      // -------------------------------------------------
                      if (selectedFileName != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(
                              alpha: 0.08,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.green.withValues(
                                alpha: 0.3,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                color: Colors.green,
                                size: 28,
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'File selected',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      selectedFileName!,
                                      maxLines: 1,
                                      overflow:
                                      TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color:
                                        Colors.grey.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              IconButton(
                                tooltip: 'Remove file',
                                onPressed: removeSelectedFile,
                                icon: const Icon(
                                  Icons.close_rounded,
                                ),
                              ),
                            ],
                          ),
                        ),

                      SizedBox(
                        height: isSmallScreen ? 12 : 18,
                      ),

                      // -------------------------------------------------
                      // CONTINUE BUTTON
                      // -------------------------------------------------
                      SizedBox(
                        width: double.infinity,
                        height: isSmallScreen ? 48 : 54,
                        child: FilledButton(
                          onPressed: selectedFilePath == null
                              ? null
                              : continueToNextStep,
                          child: const Row(
                            mainAxisAlignment:
                            MainAxisAlignment.center,
                            children: [
                              Text(
                                'Continue',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 10),
                              Icon(
                                Icons.arrow_forward_rounded,
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(
                        height: isSmallScreen ? 12 : 20,
                      ),

                      // -------------------------------------------------
                      // FEATURES
                      // -------------------------------------------------
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.center,
                        children: [
                          _FeatureItem(
                            icon: Icons.auto_awesome,
                            label: 'Smart Match',
                            compact: isSmallScreen,
                          ),
                          const SizedBox(width: 10),
                          _FeatureItem(
                            icon: Icons.chat_rounded,
                            label: 'Natural Language',
                            compact: isSmallScreen,
                          ),
                          const SizedBox(width: 10),
                          _FeatureItem(
                            icon: Icons.filter_alt_rounded,
                            label: 'Smart Filter',
                            compact: isSmallScreen,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// =============================================================
// FEATURE ITEM
// =============================================================

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool compact;

  const _FeatureItem({
    required this.icon,
    required this.label,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 10,
          vertical: compact ? 6 : 8,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: compact ? 15 : 18,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: compact ? 10 : 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}