import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/study_provider.dart';
import '../providers/theme_provider.dart';
import '../services/bulk_import_service.dart';
import '../services/grading_rules.dart';
import '../utils/formatters.dart';
import '../widgets/grade_chip.dart';

/// Layar Pengaturan untuk memilih tema (Terang, Gelap, atau Sistem)
/// serta menampilkan ringkasan aturan bobot nilai dan batas SKS yang aktif.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    AuthProvider? authProvider;
    try {
      authProvider = context.watch<AuthProvider>();
    } catch (_) {
      authProvider = null;
    }
    StudyProvider? studyProvider;
    try {
      studyProvider = context.watch<StudyProvider>();
    } catch (_) {
      studyProvider = null;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (authProvider != null) ...[
            Text('Akun', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _AccountCard(authProvider: authProvider),
            const SizedBox(height: 24),
          ],
          Text('Tampilan Tema', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: RadioGroup<ThemeMode>(
              groupValue: themeProvider.themeMode,
              onChanged: (mode) {
                if (mode != null) {
                  themeProvider.setThemeMode(mode).catchError((Object error) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(content: Text(error.toString())));
                  });
                }
              },
              child: Column(
                children: [
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.system,
                    secondary: const Icon(Icons.brightness_auto_outlined),
                    title: const Text('Ikuti Sistem'),
                    subtitle: const Text('Otomatis mengikuti tema perangkat'),
                  ),
                  const Divider(height: 1),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.light,
                    secondary: const Icon(Icons.light_mode_outlined),
                    title: const Text('Mode Terang'),
                  ),
                  const Divider(height: 1),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.dark,
                    secondary: const Icon(Icons.dark_mode_outlined),
                    title: const Text('Mode Gelap'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Aturan Bobot Nilai',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 12,
                runSpacing: 10,
                children: GradingRules.validGrades.map((grade) {
                  final weight = GradingRules.getGradeWeight(grade);
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GradeChip(grade: grade),
                      const SizedBox(width: 6),
                      Text('= ${formatGpa(weight)}'),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Aturan Batas SKS',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ...GradingRules.creditLimitRules.map((rule) {
                  final minIps =
                      rule.minIpsInHundredths / GradingRules.scaleFactor;
                  return ListTile(
                    title: Text('IPS >= ${formatGpa(minIps)}'),
                    trailing: Text(
                      '${rule.maxCredits} SKS',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  );
                }),
                ListTile(
                  title: const Text('IPS di bawah batas minimum'),
                  trailing: Text(
                    '${GradingRules.defaultMinCredits} SKS',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
          if (studyProvider != null) ...[
            const SizedBox(height: 24),
            Text(
              'Impor / Ekspor Data (CSV)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _CsvBackupCard(studyProvider: studyProvider),
          ],
        ],
      ),
    );
  }
}

class _CsvBackupCard extends StatelessWidget {
  final StudyProvider studyProvider;

  const _CsvBackupCard({required this.studyProvider});

  Future<void> _exportCsv(BuildContext context) async {
    final csv = BulkImportService.exportToCsv(studyProvider.semesters);
    await Clipboard.setData(ClipboardData(text: csv));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Data CSV disalin ke clipboard. Siap ditempel ke Excel/Catatan.',
          ),
        ),
      );
  }

  Future<void> _showImportDialog(BuildContext context) async {
    final controller = TextEditingController();
    List<String> errors = const [];
    bool isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setState) {
            return AlertDialog(
              title: const Text('Impor Banyak Data dengan Tempel'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Cara mudah:',
                      style: Theme.of(dialogContext).textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '1. Buka Excel atau Spreadsheet.\n'
                      '2. Siapkan 4 kolom: Semester, Mata Kuliah, SKS, Nilai.\n'
                      '3. Salin seluruh barisnya, lalu tempel di kotak bawah.',
                      style: Theme.of(dialogContext).textTheme.bodyMedium
                          ?.copyWith(
                            color: Theme.of(dialogContext)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(dialogContext)
                            .colorScheme
                            .primaryContainer
                            .withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Contoh 1 baris:\n'
                        'Semester 1,Algoritma,3,A\n\n'
                        'SKS harus 1–6. Nilai yang tersedia: A, B+, B, C+, C, D, E.\n'
                        'Baris pertama boleh berupa judul kolom. Semester yang belum ada akan dibuat otomatis.',
                        style: Theme.of(dialogContext).textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: controller,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        labelText: 'Tempel data di sini',
                        hintText: 'Semester,Mata Kuliah,SKS,Nilai\nSemester 1,Algoritma,3,A\nSemester 1,Kalkulus,4,B+',
                        alignLabelWithHint: true,
                      ),
                    ),
                    if (errors.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      for (final err in errors.take(5))
                        Text(
                          '• $err',
                          style: TextStyle(
                            color: Theme.of(dialogContext).colorScheme.error,
                            fontSize: 12,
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
                          final result = BulkImportService.parseCsv(
                            controller.text,
                          );
                          if (result.items.isEmpty && result.errors.isEmpty) {
                            setState(() {
                              errors = const [
                                'Masukkan minimal satu baris data CSV.',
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
                            final imported = await studyProvider.importFromCsv(
                              result.items,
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
                                      'Impor selesai: $imported mata kuliah ditambahkan.',
                                    ),
                                  ),
                                );
                            }
                          } catch (e) {
                            if (!dialogContext.mounted) return;
                            setState(() {
                              isSaving = false;
                              errors = [e.toString()];
                            });
                          }
                        },
                  child: Text(isSaving ? 'Mengimpor...' : 'Impor'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.copy_all_outlined),
            title: const Text('Ekspor ke CSV (Salin)'),
            subtitle: const Text(
              'Salin seluruh semester & mata kuliah ke clipboard',
            ),
            onTap: () => _exportCsv(context),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.upload_file_outlined),
            title: const Text('Impor Banyak Data dengan Tempel'),
            subtitle: const Text(
              'Salin dari Excel/Spreadsheet, lalu tempel semua data sekaligus',
            ),
            onTap: () => _showImportDialog(context),
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final AuthProvider authProvider;

  const _AccountCard({required this.authProvider});

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: const Text(
          'Data studi Anda tetap tersimpan aman di perangkat ini dan akan muncul kembali saat Anda masuk lagi dengan akun yang sama.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await authProvider.signOut();
      if (context.mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final user = authProvider.user;

    if (user == null) {
      return Card(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: colorScheme.surfaceContainerHigh,
            child: Icon(
              Icons.person_outline,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          title: const Text('Mode Tamu'),
          subtitle: const Text('Data tersimpan lokal di perangkat'),
          trailing: TextButton(
            onPressed: () async {
              await authProvider.signOut();
              if (context.mounted) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
            child: const Text('Masuk'),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: colorScheme.primaryContainer,
              backgroundImage: user.photoUrl != null
                  ? NetworkImage(user.photoUrl!)
                  : null,
              child: user.photoUrl == null
                  ? Text(
                      user.initials,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: colorScheme.onPrimaryContainer),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.displayName?.trim().isNotEmpty == true
                        ? user.displayName!
                        : 'Pengguna Targetin',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (user.email != null)
                    Text(
                      user.email!,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                ],
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => _confirmSignOut(context),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Keluar'),
            ),
          ],
        ),
      ),
    );
  }
}
