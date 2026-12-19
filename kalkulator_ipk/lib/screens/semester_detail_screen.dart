import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../models/semester.dart';
import '../providers/study_provider.dart';
import '../services/bulk_import_service.dart';
import '../services/grading_rules.dart';
import '../services/input_validator.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/grade_chip.dart';
import '../widgets/state_views.dart';

/// Layar Detail Semester yang menampilkan ringkasan IPS, daftar mata kuliah,
/// serta form tambah/edit mata kuliah dengan validasi lengkap.
class SemesterDetailScreen extends StatefulWidget {
  final int semesterId;

  const SemesterDetailScreen({super.key, required this.semesterId});

  @override
  State<SemesterDetailScreen> createState() => _SemesterDetailScreenState();
}

class _SemesterDetailScreenState extends State<SemesterDetailScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String? _gradeFilter; // null = semua, 'RETAKE' = C/D/E, atau huruf nilai

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Course> _filterCourses(List<Course> courses) {
    final query = _searchQuery.trim().toLowerCase();
    return courses.where((course) {
      final matchesSearch =
          query.isEmpty || course.name.toLowerCase().contains(query);
      if (!matchesSearch) return false;
      if (_gradeFilter == null) return true;
      if (_gradeFilter == 'RETAKE') {
        return course.grade == 'C' ||
            course.grade == 'D' ||
            course.grade == 'E';
      }
      return course.grade == _gradeFilter;
    }).toList();
  }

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
              onRetry: provider.retryLoad,
            ),
          );
        }

        final semester = _findSemester(provider.semesters, widget.semesterId);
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
        final filteredCourses = _filterCourses(semester.courses);

        return Scaffold(
          appBar: AppBar(
            title: Text(semester.name),
            actions: [
              Semantics(
                button: true,
                label: 'Input cepat banyak mata kuliah sekaligus',
                child: IconButton(
                  tooltip: 'Input Cepat Multi-Baris',
                  icon: const Icon(Icons.playlist_add_rounded),
                  onPressed: () =>
                      _showBulkCourseSheet(context, semesterId: semester.id!),
                ),
              ),
            ],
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
                  description: 'Tambahkan mata kuliah beserta SKS dan nilai huruf untuk menghitung IPS semester ini.',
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
                    TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() => _searchQuery = value);
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari nama mata kuliah...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                tooltip: 'Hapus pencarian',
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          FilterChip(
                            label: const Text('Semua'),
                            selected: _gradeFilter == null,
                            onSelected: (_) =>
                                setState(() => _gradeFilter = null),
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            label: const Text('Perlu Diulang (C/D/E)'),
                            selected: _gradeFilter == 'RETAKE',
                            onSelected: (_) => setState(
                              () => _gradeFilter = _gradeFilter == 'RETAKE'
                                  ? null
                                  : 'RETAKE',
                            ),
                          ),
                          for (final grade in GradingRules.validGrades) ...[
                            const SizedBox(width: 8),
                            FilterChip(
                              label: Text(grade),
                              selected: _gradeFilter == grade,
                              onSelected: (_) => setState(
                                () => _gradeFilter = _gradeFilter == grade
                                    ? null
                                    : grade,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (filteredCourses.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        child: Text(
                          'Tidak ada mata kuliah yang sesuai dengan pencarian atau filter.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      ),
                    ...filteredCourses.map((course) {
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
                              borderRadius: BorderRadius.circular(
                                AppTheme.cardRadius,
                              ),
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
                              final confirmed = await _confirmDeleteCourse(
                                context,
                                course,
                              );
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
    int savedInSession = 0;

    Future<void> saveCourse(
      BuildContext sheetContext,
      StateSetter setState, {
      required bool keepOpen,
    }) async {
      if (!formKey.currentState!.validate()) return;
      setState(() {
        isSaving = true;
        submitError = null;
      });
      try {
        final credits = int.parse(creditsController.text.trim());
        if (course == null) {
          await provider.addCourse(
            semesterId: semesterId,
            name: nameController.text,
            credits: credits,
            grade: selectedGrade!,
          );
          if (keepOpen) {
            if (!sheetContext.mounted) return;
            setState(() {
              savedInSession++;
              isSaving = false;
              nameController.clear();
              creditsController.clear();
              selectedGrade = null;
            });
            return;
          }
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
        if (!sheetContext.mounted) return;
        setState(() {
          isSaving = false;
          submitError = e.toString();
        });
      }
    }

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
                            child: Text('$grade (Bobot ${formatGpa(weight)})'),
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
                      if (savedInSession > 0) ...[
                        const SizedBox(height: 12),
                        Text(
                          '$savedInSession mata kuliah tersimpan. Silakan tambah berikutnya.',
                          style: TextStyle(
                            color: Theme.of(sheetContext).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      if (course == null) ...[
                        FilledButton(
                          onPressed: isSaving
                              ? null
                              : () => saveCourse(
                                  sheetContext,
                                  setState,
                                  keepOpen: true,
                                ),
                          child: Text(
                            isSaving ? 'Menyimpan...' : 'Simpan & Tambah Lagi',
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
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
                            child: FilledButton.tonal(
                              onPressed: isSaving
                                  ? null
                                  : () => saveCourse(
                                      sheetContext,
                                      setState,
                                      keepOpen: false,
                                    ),
                              child: Text(
                                isSaving
                                    ? 'Menyimpan...'
                                    : (course == null
                                          ? 'Simpan & Tutup'
                                          : 'Simpan'),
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
          },
        );
      },
    );
  }

  Future<void> _showBulkCourseSheet(
    BuildContext context, {
    required int semesterId,
  }) async {
    final provider = context.read<StudyProvider>();
    final controller = TextEditingController();
    List<String> errors = const [];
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
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Input Cepat Multi-Baris',
                      style: Theme.of(sheetContext).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tempel satu mata kuliah per baris dengan format:\nNama, SKS, Nilai (mendukung koma, titik koma, atau tab Excel).',
                      style: Theme.of(sheetContext).textTheme.bodyMedium
                          ?.copyWith(
                            color: Theme.of(sheetContext)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: controller,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        hintText: 'Algoritma, 3, A\nBasis Data, 3, B+\nKalkulus, 4, B',
                        alignLabelWithHint: true,
                      ),
                    ),
                    if (errors.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Theme.of(sheetContext).colorScheme.error
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: errors
                              .take(5)
                              .map(
                                (err) => Text(
                                  '• $err',
                                  style: TextStyle(
                                    color: Theme.of(sheetContext)
                                        .colorScheme
                                        .error,
                                    fontSize: 12,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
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
                                    final result =
                                        BulkImportService.parseCourseLines(
                                          controller.text,
                                        );
                                    if (result.items.isEmpty &&
                                        result.errors.isEmpty) {
                                      setState(() {
                                        errors = const [
                                          'Masukkan minimal satu baris mata kuliah.',
                                        ];
                                      });
                                      return;
                                    }
                                    if (result.hasErrors) {
                                      setState(() {
                                        errors = result.errors;
                                      });
                                      return;
                                    }
                                    setState(() {
                                      isSaving = true;
                                      errors = const [];
                                    });
                                    try {
                                      final added = await provider
                                          .addMultipleCourses(
                                            semesterId: semesterId,
                                            courses: result.items,
                                          );
                                      if (sheetContext.mounted) {
                                        Navigator.of(sheetContext).pop();
                                      }
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                          ..hideCurrentSnackBar()
                                          ..showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                '$added mata kuliah berhasil ditambahkan.',
                                              ),
                                            ),
                                          );
                                      }
                                    } catch (e) {
                                      if (!sheetContext.mounted) return;
                                      setState(() {
                                        isSaving = false;
                                        errors = [e.toString()];
                                      });
                                    }
                                  },
                            child: Text(
                              isSaving ? 'Menyimpan...' : 'Tambahkan',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<bool> _confirmDeleteCourse(BuildContext context, Course course) {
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
    try {
      await provider.deleteCourse(course.id!);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Gagal menghapus mata kuliah: $e')),
        );
      return;
    }
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Mata kuliah "${course.name}" dihapus'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              try {
                await provider.addCourse(
                  semesterId: course.semesterId,
                  name: course.name,
                  credits: course.credits,
                  grade: course.grade,
                );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(content: Text('Gagal memulihkan mata kuliah: $e')),
                  );
              }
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
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.headlineSmall),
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
