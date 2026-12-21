import 'package:material_ui/material_ui.dart';

class HeaderChip extends StatelessWidget {
  const HeaderChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text(label));
  }
}
