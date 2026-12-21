class ExcelData {
  final String fileName;
  final String sheetName;
  final List<String> headers;
  final List<List<dynamic>> rows;

  const ExcelData({
    required this.fileName,
    required this.sheetName,
    required this.headers,
    required this.rows,
  });

  int get rowCount => rows.length;

  int get columnCount => headers.length;
}