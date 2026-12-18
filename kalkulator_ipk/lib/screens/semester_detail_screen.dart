import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../models/semester.dart';
import '../providers/study_provider.dart';
import '../services/grading_rules.dart';
import '../services/input_validator.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/grade_chip.dart';
import '../widgets/state_views.dart';

/// Layar Detail Semester yang menampilkan ringkasan IPS, daftar mata kuliah,
/// serta form tambah/edit mata kuliah dengan validasi lengkap.
class SemesterDetailScreen extends StatelessWidget {
  final int semesterId;

  const SemesterDetailScreen({
    super.key,
    required this.semesterId,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<StudyProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Semester')),
            body: const LoadingStateView(),
          );
        }
        if (provider.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Semester')),
            body: ErrorStateView(
              message: provider.errorMessage!,
              onRetry: provider.loadSemesters,
            ),
          );
        }

        final semester = _findSemester(provider.semesters, semesterId);
        if (semester == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Semester')),
            body: EmptyStateView(
              icon: Icons.search_off_rounded,
              title: 'Semester Tidak Ditemukan',
              description: 'Data semester ini mungkin sudah dihapus.',
              actionLabel: 'Kembali',
              onAction: () => Navigator.of(context).pop(),
            ),
          );
        }

        final ips = provider.getIpsForSemester(semester);
        final credits = provider.getCreditsForSemester(semester);

        return Scaffold(
          appBar: AppBar(
            title: Text(semester.name),
          ),
          floatingActionButton: semester.courses.isNotEmpty
              ? FloatingActionButton.extended(
                  onPressed: () =>
                      _showCourseFormSheet(context, semesterId: semester.id!),
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah Mata Kuliah'),
                )
              : null,
          body: semester.courses.isEmpty
              ? EmptyStateView(
                  icon: Icons.menu_book_outlined,
                  title: 'Belum Ada Mata Kuliah',
                  description:
                      'Tambahkan mata kuliah beserta SKS dan nilai huruf untuk menghitung IPS semester ini.',
                  actionLabel: 'Tambah Mata Kuliah',
                  onAction: () =>
                      _showCourseFormSheet(context, semesterId: semester.id!),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  children: [
                    _SemesterSummaryCard(
                      ips: ips,
                      credits: credits,
                      courseCount: semester.courses.length,
                    ),
                    const SizedBox(height: 16),
                    ...semester.courses.map((course) {
                      final colorScheme = Theme.of(context).colorScheme;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Dismissible(
                          key: ValueKey('course_${course.id ?? course.name}'),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: colorScheme.error,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.cardRadius),
                            ),
                            child: Semantics(
                              label: 'Geser untuk menghapus ${course.name}',
                              child: Icon(
                                Icons.delete_outline,
                                color: colorScheme.onError,
                              ),
                            ),
                          ),
                          confirmDismiss: (_) =>
                              _confirmDeleteCourse(context, course),
                          onDismissed: (_) =>
                              _deleteCourseWithUndo(context, provider, course),
                          child: _CourseCard(
                            course: course,
                            onEdit: () => _showCourseFormSheet(
                              context,
                              semesterId: semester.id!,
                              course: course,
                            ),
                            onDelete: () async {
                              final confirmed =
                                  await _confirmDeleteCourse(context, course);
                              if (confirmed && context.mounted) {
                                await _deleteCourseWithUndo(
                                  context,
                                  provider,
                                  course,
                                );
                              }
                            },
                          ),
                        ),
                      );
                    }),
                  ],
                ),
        );
      },
    );
  }

  Semester? _findSemester(List<Semester> semesters, int id) {
    for (final semester in semesters) {
      if (semester.id == id) return semester;
    }
    return null;
  }

  Future<void> _showCourseFormSheet(
    BuildContext context, {
    required int semesterId,
    Course? course,
  }) async {
    final provider = context.read<StudyProvider>();
    final nameController = TextEditingController(text: course?.name ?? '');
    final creditsController = TextEditingController(
      text: course != null ? '${course.credits}' : '',
    );
    String? selectedGrade = course?.grade;
    final formKey = GlobalKey<FormState>();
    String? submitError;
    bool isSaving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setState) {
            final bottomInset = MediaQuery.of(sheetContext).viewInsets.bottom;
            return Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        course == null
                            ? 'Tambah Mata Kuliah'
                            : 'Ubah Mata Kuliah',
                        style: Theme.of(sheetContext).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nama Mata Kuliah',
                          hintText: 'Contoh: Pemrograman Mobile',
                        ),
                        validator: InputValidator.validateCourseName,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: creditsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Jumlah SKS',
                          hintText: 'Bilangan bulat 1 - 6',
                        ),
                        validator: InputValidator.validateCreditsText,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedGrade,
                        decoration: const InputDecoration(
                          labelText: 'Nilai Huruf',
                        ),
                        hint: const Text('Pilih nilai huruf'),
                        items: GradingRules.validGrades.map((grade) {
                          final weight = GradingRules.getGradeWeight(grade);
                          return DropdownMenuItem(
                            value: grade,
                            child: Text(
                              '$grade (Bobot ${formatGpa(weight)})',
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedGrade = value;
                          });
                        },
                        validator: InputValidator.validateGrade,
                      ),
                      if (submitError != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          submitError!,
                          style: TextStyle(
                            color: Theme.of(sheetContext).colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: isSaving
                                  ? null
                                  : () => Navigator.of(sheetContext).pop(),
                              child: const Text('Batal'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: isSaving
                                  ? null
                                  : () async {
                                      if (!formKey.currentState!.validate()) {
                                        return;
                                      }
                                      setState(() {
                                        isSaving = true;
                                        submitError = null;
                                      });
                                      try {
                                        final credits = int.parse(
                                          creditsController.text.trim(),
                                        );
                                        if (course == null) {
                                          await provider.addCourse(
                                            semesterId: semesterId,
                                            name: nameController.text,
                                            credits: credits,
                                            grade: selectedGrade!,
                                          );
                                        } else {
                                          await provider.updateCourse(
                                            course.copyWith(
                                              name: nameController.text,
                                              credits: credits,
                                              grade: selectedGrade!,
                                            ),
                                          );
                                        }
                                        if (sheetContext.mounted) {
                                          Navigator.of(sheetContext).pop();
                                        }
                                      } catch (e) {
                                        setState(() {
                                          isSaving = false;
                                          submitError = e.toString();
                                        });
                                      }
                                    },
                              child: Text(isSaving ? 'Menyimpan...' : 'Simpan'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<bool> _confirmDeleteCourse(
    BuildContext context,
    Course course,
  ) {
    return showConfirmDeleteDialog(
      context: context,
      title: 'Hapus Mata Kuliah?',
      message:
          'Mata kuliah "${course.name}" (${course.credits} SKS, nilai ${course.grade}) akan dihapus.',
    );
  }

  Future<void> _deleteCourseWithUndo(
    BuildContext context,
    StudyProvider provider,
    Course course,
  ) async {
    await provider.deleteCourse(course.id!);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Mata kuliah "${course.name}" dihapus'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              provider.addCourse(
                semesterId: course.semesterId,
                name: course.name,
                credits: course.credits,
                grade: course.grade,
              );
            },
          ),
        ),
      );
  }
}

class _SemesterSummaryCard extends StatelessWidget {
  final double? ips;
  final int credits;
  final int courseCount;

  const _SemesterSummaryCard({
    required this.ips,
    required this.credits,
    required this.courseCount,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      color: colorScheme.primaryContainer.withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _MetricColumn(label: 'IPS Semester', value: formatGpa(ips)),
            _MetricColumn(label: 'Total SKS', value: '$credits'),
            _MetricColumn(label: 'Mata Kuliah', value: '$courseCount'),
          ],
        ),
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  final String label;
  final String value;

  const _MetricColumn({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ],
    );
  }
}

class _CourseCard extends StatelessWidget {
  final Course course;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CourseCard({
    required this.course,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final weight = GradingRules.getGradeWeight(course.grade);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            GradeChip(grade: course.grade),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${course.credits} SKS • Bobot ${formatGpa(weight)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            Semantics(
              button: true,
              label: 'Ubah mata kuliah ${course.name}',
              child: IconButton(
                tooltip: 'Ubah',
                icon: const Icon(Icons.edit_outlined),
                onPressed: onEdit,
              ),
            ),
            Semantics(
              button: true,
              label: 'Hapus mata kuliah ${course.name}',
              child: IconButton(
                tooltip: 'Hapus',
                icon: Icon(
                  Icons.delete_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                onPressed: onDelete,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
