import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Chip berwarna khusus untuk menampilkan nilai huruf (A, B+, B, C+, C, D, E).
class GradeChip extends StatelessWidget {
  final String grade;

  const GradeChip({super.key, required this.grade});

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.gradeChipColors(
      grade,
      Theme.of(context).brightness,
    );
    return Container(
      constraints: const BoxConstraints(minWidth: 42),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(AppTheme.chipRadius),
      ),
      alignment: Alignment.center,
      child: Text(
        grade,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: colors.foreground,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
