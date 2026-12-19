import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/semester.dart';
import '../providers/study_provider.dart';
import '../services/input_validator.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/state_views.dart';
import 'semester_detail_screen.dart';

/// Layar Daftar Semester dengan fitur tambah, ubah nama, hapus (beserta Undo),
/// serta navigasi ke detail mata kuliah per semester.
class SemesterListScreen extends StatelessWidget {
  const SemesterListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<StudyProvider>(
      builder: (context, provider, _) {
        final showFab =
            !provider.isLoading && !provider.hasError && !provider.isEmpty;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Daftar Semester'),
            actions: [
              Semantics(
                button: true,
                label: 'Buat banyak semester sekaligus',
                child: IconButton(
                  tooltip: 'Buat Banyak Semester',
                  icon: const Icon(Icons.library_add_outlined),
                  onPressed: () => _showBulkSemesterDialog(context),
                ),
              ),
            ],
          ),
          floatingActionButton: showFab
              ? FloatingActionButton.extended(
                  onPressed: () => _showSemesterDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah Semester'),
                )
              : null,
          body: _buildBody(context, provider),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, StudyProvider provider) {
    if (provider.isLoading) {
      return const LoadingStateView();
    }
    if (provider.hasError) {
      return ErrorStateView(
        message: provider.errorMessage!,
        onRetry: provider.retryLoad,
      );
    }
    if (provider.isEmpty) {
      return EmptyStateView(
        icon: Icons.folder_open_outlined,
        title: 'Belum Ada Semester',
        description: 'Buat semester terlebih dahulu, misalnya "Semester 1" atau "Ganjil 2025/2026".',
        actionLabel: 'Tambah Semester',
        onAction: () => _showSemesterDialog(context),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadSemesters,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        itemCount: provider.semesters.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final semester = provider.semesters[index];
          final ips = provider.getIpsForSemester(semester);
          final credits = provider.getCreditsForSemester(semester);
          final colorScheme = Theme.of(context).colorScheme;

          return Dismissible(
            key: ValueKey('semester_${semester.id ?? semester.name}'),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: colorScheme.error,
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              ),
              child: Semantics(
                label: 'Geser untuk menghapus ${semester.name}',
                child: Icon(Icons.delete_outline, color: colorScheme.onError),
              ),
            ),
            confirmDismiss: (_) => _confirmDeleteSemester(context, semester),
            onDismissed: (_) =>
                _deleteSemesterWithUndo(context, provider, semester),
            child: Card(
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          SemesterDetailScreen(semesterId: semester.id!),
                    ),
                  );
                },
                title: Text(
                  semester.name,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: colorScheme.onSurface),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '${semester.courses.length} mata kuliah • $credits SKS',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'IPS ${formatGpa(ips)}',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(color: colorScheme.onPrimaryContainer),
                        ),
                      ),
                    ],
                  ),
                ),
                trailing: PopupMenuButton<String>(
                  tooltip: 'Menu semester',
                  onSelected: (action) async {
                    if (action == 'edit') {
                      _showSemesterDialog(context, semester: semester);
                    } else if (action == 'delete') {
                      final confirmed = await _confirmDeleteSemester(
                        context,
                        semester,
                      );
                      if (confirmed && context.mounted) {
                        await _deleteSemesterWithUndo(
                          context,
                          provider,
                          semester,
                        );
                      }
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 20),
                          SizedBox(width: 8),
                          Text('Ubah Nama'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, size: 20),
                          SizedBox(width: 8),
                          Text('Hapus'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showSemesterDialog(
    BuildContext context, {
    Semester? semester,
  }) async {
    final provider = context.read<StudyProvider>();
    final controller = TextEditingController(text: semester?.name ?? '');
    final formKey = GlobalKey<FormState>();
    String? submitError;
    bool isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setState) {
            return AlertDialog(
              title: Text(
                semester == null ? 'Tambah Semester' : 'Ubah Nama Semester',
              ),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: controller,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nama Semester',
                        hintText: 'Contoh: Semester 1',
                      ),
                      validator: (value) => InputValidator.validateSemesterName(
                        value,
                        existingNames: provider.semesters.map((s) => s.name),
                        currentName: semester?.name,
                      ),
                    ),
                    if (submitError != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        submitError!,
                        style: TextStyle(
                          color: Theme.of(dialogContext).colorScheme.error,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setState(() {
                            isSaving = true;
                            submitError = null;
                          });
                          try {
                            if (semester == null) {
                              await provider.addSemester(controller.text);
                            } else {
                              await provider.updateSemester(
                                semester,
                                controller.text,
                              );
                            }
                            if (dialogContext.mounted) {
                              Navigator.of(dialogContext).pop();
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
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showBulkSemesterDialog(BuildContext context) async {
    final provider = context.read<StudyProvider>();
    int startSemester = 1;
    int endSemester = 4;
    bool isSaving = false;
    String? submitError;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setState) {
            return AlertDialog(
              title: const Text('Buat Banyak Semester'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Buat semester otomatis secara berurutan. Nama yang sudah ada akan dilewati.',
                    style: Theme.of(dialogContext).textTheme.bodyMedium
                        ?.copyWith(
                          color: Theme.of(dialogContext)
                              .colorScheme
                              .onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          isExpanded: true,
                          initialValue: startSemester,
                          decoration: const InputDecoration(
                            labelText: 'Dari',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 12,
                            ),
                          ),
                          items: List.generate(
                            14,
                            (i) => DropdownMenuItem(
                              value: i + 1,
                              child: Text(
                                'Sem ${i + 1}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          onChanged: (val) {
                            if (val == null) return;
                            setState(() {
                              startSemester = val;
                              if (endSemester < startSemester) {
                                endSemester = startSemester;
                              }
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          isExpanded: true,
                          initialValue: endSemester,
                          decoration: const InputDecoration(
                            labelText: 'Sampai',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 12,
                            ),
                          ),
                          items: List.generate(
                            14,
                            (i) => DropdownMenuItem(
                              value: i + 1,
                              child: Text(
                                'Sem ${i + 1}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          onChanged: (val) {
                            if (val == null) return;
                            setState(() {
                              endSemester = val;
                              if (startSemester > endSemester) {
                                startSemester = endSemester;
                              }
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Akan membuat: Semester $startSemester – Semester $endSemester (${endSemester - startSemester + 1} semester)',
                    style: Theme.of(dialogContext).textTheme.labelMedium,
                  ),
                  if (submitError != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      submitError!,
                      style: TextStyle(
                        color: Theme.of(dialogContext).colorScheme.error,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          setState(() {
                            isSaving = true;
                            submitError = null;
                          });
                          final names = [
                            for (var i = startSemester; i <= endSemester; i++)
                              'Semester $i',
                          ];
                          try {
                            final created = await provider.addMultipleSemesters(
                              names,
                            );
                            if (dialogContext.mounted) {
                              Navigator.of(dialogContext).pop();
                            }
                            if (context.mounted) {
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      created == 0
                                          ? 'Semua semester tersebut sudah ada.'
                                          : '$created semester baru berhasil dibuat.',
                                    ),
                                  ),
                                );
                            }
                          } catch (e) {
                            if (!dialogContext.mounted) return;
                            setState(() {
                              isSaving = false;
                              submitError = e.toString();
                            });
                          }
                        },
                  child: Text(isSaving ? 'Membuat...' : 'Buat'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<bool> _confirmDeleteSemester(BuildContext context, Semester semester) {
    return showConfirmDeleteDialog(
      context: context,
      title: 'Hapus Semester?',
      message:
          'Semester "${semester.name}" beserta ${semester.courses.length} mata kuliah di dalamnya akan dihapus.',
    );
  }

  Future<void> _deleteSemesterWithUndo(
    BuildContext context,
    StudyProvider provider,
    Semester semester,
  ) async {
    try {
      await provider.deleteSemester(semester.id!);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Gagal menghapus semester: $e')));
      return;
    }
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Semester "${semester.name}" dihapus'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              try {
                await provider.restoreSemester(semester);
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(content: Text('Gagal memulihkan semester: $e')),
                  );
              }
            },
          ),
        ),
      );
  }
}
