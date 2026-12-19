import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../models/semester.dart';
import '../providers/study_provider.dart';
import '../services/gpa_calculator.dart';
import '../services/grading_rules.dart';
import '../services/input_validator.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/state_views.dart';

/// Layar Simulasi Target IPK untuk menghitung IPS minimal semester depan
/// agar IPK kumulatif mencapai target yang diinginkan.
class TargetSimulationScreen extends StatefulWidget {
  final VoidCallback? onGoToSemesters;

  const TargetSimulationScreen({super.key, this.onGoToSemesters});

  @override
  State<TargetSimulationScreen> createState() => _TargetSimulationScreenState();
}

class _TargetSimulationScreenState extends State<TargetSimulationScreen> {
  /// SKS bawaan bila batas SKS semester depan belum tersedia.
  static const int _defaultNextCredits = 20;

  final _formKey = GlobalKey<FormState>();
  final _targetController = TextEditingController(text: '3,50');
  int? _nextCredits;
  bool _initializedDefaults = false;

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Simulasi Target IPK')),
      body: Consumer<StudyProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const LoadingStateView();
          }
          if (provider.hasError) {
            return ErrorStateView(
              message: provider.errorMessage!,
              onRetry: provider.retryLoad,
            );
          }
          if (provider.totalCredits == 0) {
            return EmptyStateView(
              icon: Icons.track_changes_outlined,
              title: 'Belum Ada Data Nilai',
              description: 'Tambahkan minimal satu mata kuliah terlebih dahulu agar simulasi target IPK dapat dihitung.',
              actionLabel: widget.onGoToSemesters != null
                  ? 'Isi Data Semester'
                  : null,
              onAction: widget.onGoToSemesters,
            );
          }

          if (!_initializedDefaults) {
            _nextCredits =
                provider.nextSemesterMaxCredits ?? _defaultNextCredits;
            _initializedDefaults = true;
          }
          final maxAllowedCredits =
              GradingRules.creditLimitRules.first.maxCredits;
          final nextCredits =
              (_nextCredits ??
                      provider.nextSemesterMaxCredits ??
                      _defaultNextCredits)
                  .clamp(1, maxAllowedCredits);
          final parsedTarget = InputValidator.parseDecimal(
            _targetController.text,
          );
          final targetError = InputValidator.validateTargetIpkText(
            _targetController.text,
          );

          TargetSimulationResult? simulation;
          if (targetError == null && parsedTarget != null) {
            simulation = provider.simulateTarget(
              targetIpk: parsedTarget,
              nextSemesterCredits: nextCredits,
            );
          }

          final sliderTarget = (parsedTarget ?? 3.50).clamp(
            0.0,
            GradingRules.maxIps,
          );

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _SummaryItem(
                          label: 'IPK Saat Ini',
                          value: formatGpa(provider.ipk),
                        ),
                      ),
                      Expanded(
                        child: _SummaryItem(
                          label: 'SKS Ditempuh',
                          value: '${provider.totalCredits} SKS',
                        ),
                      ),
                      Expanded(
                        child: _SummaryItem(
                          label: 'Batas SKS',
                          value:
                              '${provider.nextSemesterMaxCredits ?? '-'} SKS',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Atur Target',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _targetController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Target IPK (0,00 - 4,00)',
                            hintText: 'Contoh: 3,50',
                          ),
                          validator: InputValidator.validateTargetIpkText,
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 8),
                        Slider(
                          value: sliderTarget,
                          min: 0.0,
                          max: GradingRules.maxIps,
                          divisions: 80,
                          label: formatGpa(sliderTarget),
                          onChanged: (value) {
                            setState(() {
                              _targetController.text = formatGpa(value);
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Rencana SKS Semester Depan',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              '$nextCredits SKS',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                        Slider(
                          value: nextCredits.toDouble(),
                          min: 1,
                          max: maxAllowedCredits.toDouble(),
                          divisions: maxAllowedCredits > 1
                              ? maxAllowedCredits - 1
                              : null,
                          label: '$nextCredits SKS',
                          onChanged: (value) {
                            setState(() {
                              _nextCredits = value.round();
                            });
                          },
                        ),
                        if (provider.nextSemesterMaxCredits != null &&
                            nextCredits > provider.nextSemesterMaxCredits!)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'Catatan: Rencana SKS melebihi batas SKS (${provider.nextSemesterMaxCredits} SKS).',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.tertiary,
                                fontSize: 13,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (simulation != null) _SimulationResultCard(result: simulation),
              const SizedBox(height: 24),
              _WhatIfSection(provider: provider),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryItem({required this.label, required this.value});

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
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

class _SimulationResultCard extends StatelessWidget {
  final TargetSimulationResult result;

  const _SimulationResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    late final IconData icon;
    late final Color accentColor;
    late final String badgeLabel;
    late final String title;
    late final String description;
    String? highlightValue;

    switch (result.status) {
      case TargetSimulationStatus.achievable:
        icon = Icons.track_changes_rounded;
        accentColor = colorScheme.primary;
        badgeLabel = 'Target Dapat Dicapai';
        highlightValue = formatGpa(result.requiredIps);
        title = 'IPS minimal yang dibutuhkan di semester depan';
        description = 'Nilai dibulatkan ke atas 2 desimal agar IPS yang disarankan benar-benar cukup untuk mencapai target IPK.';
      case TargetSimulationStatus.alreadyAchieved:
        icon = Icons.celebration_outlined;
        accentColor = isDark
            ? const Color(0xFF4ADE80)
            : const Color(0xFF15803D);
        badgeLabel = 'Sudah Tercapai';
        title = 'Target sudah tercapai!';
        description = 'IPK kamu saat ini sudah memenuhi atau melampaui target yang ditentukan.';
      case TargetSimulationStatus.impossible:
        icon = Icons.warning_amber_rounded;
        accentColor = colorScheme.error;
        badgeLabel = 'Perlu Penyesuaian';
        title = 'Target tidak mungkin dicapai dalam satu semester';
        description =
            'IPS yang dibutuhkan melebihi batas maksimum ${formatGpa(GradingRules.maxIps)}. Coba turunkan target atau tambah SKS.';
    }

    return Semantics(
      label: '$badgeLabel. $title ${highlightValue ?? ''}',
      child: AnimatedContainer(
        duration: AppTheme.motionDuration(context),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          border: Border.all(color: accentColor.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: accentColor, size: 28),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    badgeLabel,
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: accentColor),
                  ),
                ),
              ],
            ),
            if (highlightValue != null) ...[
              const SizedBox(height: 14),
              Text(
                highlightValue,
                style: Theme.of(context).textTheme.displayMedium
                    ?.copyWith(color: accentColor),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: accentColor),
            ),
            const SizedBox(height: 6),
            Text(description, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

/// Rencana mata kuliah sementara untuk simulasi What-If (tidak disimpan ke DB).
class _WhatIfCourse {
  final String label;
  final int credits;
  final String grade;

  const _WhatIfCourse({
    required this.label,
    required this.credits,
    required this.grade,
  });
}

class _WhatIfSection extends StatefulWidget {
  final StudyProvider provider;

  const _WhatIfSection({required this.provider});

  @override
  State<_WhatIfSection> createState() => _WhatIfSectionState();
}

class _WhatIfSectionState extends State<_WhatIfSection> {
  final List<_WhatIfCourse> _planned = [];
  int _selectedCredits = 3;
  String _selectedGrade = 'A';

  void _addPlanned() {
    setState(() {
      _planned.add(
        _WhatIfCourse(
          label: 'Rencana MK ${_planned.length + 1}',
          credits: _selectedCredits,
          grade: _selectedGrade,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final plannedCourses = _planned
        .map(
          (item) => Course(
            semesterId: -1,
            name: item.label,
            credits: item.credits,
            grade: item.grade,
          ),
        )
        .toList();

    final plannedIps = GpaCalculator.calculateIps(plannedCourses);
    final plannedCredits = GpaCalculator.calculateTotalCredits(plannedCourses);
    final projectedIpk = GpaCalculator.calculateIpk([
      ...widget.provider.semesters,
      if (plannedCourses.isNotEmpty)
        Semester(
          name: 'Simulasi',
          orderIndex: widget.provider.semesters.length,
          courses: plannedCourses,
        ),
    ]);
    final projectedPredicate = GradingRules.getPredicate(projectedIpk);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Simulasi "What-If" Mata Kuliah',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (_planned.isNotEmpty)
                  TextButton(
                    onPressed: () => setState(_planned.clear),
                    child: const Text('Reset'),
                  ),
              ],
            ),
            Text(
              'Coba kombinasi SKS dan nilai semester depan untuk melihat proyeksi IPK tanpa mengubah data tersimpan.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    isExpanded: true,
                    initialValue: _selectedCredits,
                    decoration: const InputDecoration(
                      labelText: 'SKS',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 12,
                      ),
                    ),
                    items: List.generate(
                      GradingRules.maxCreditsPerCourse -
                          GradingRules.minCreditsPerCourse +
                          1,
                      (i) {
                        final sks = GradingRules.minCreditsPerCourse + i;
                        return DropdownMenuItem(
                          value: sks,
                          child: Text('$sks SKS'),
                        );
                      },
                    ),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedCredits = value);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _selectedGrade,
                    decoration: const InputDecoration(
                      labelText: 'Nilai',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 12,
                      ),
                    ),
                    items: GradingRules.validGrades
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedGrade = value);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: _addPlanned,
                  child: const Text('Tambah'),
                ),
              ],
            ),
            if (_planned.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < _planned.length; i++)
                    InputChip(
                      label: Text(
                        '${_planned[i].credits} SKS • ${_planned[i].grade}',
                      ),
                      onDeleted: () => setState(() => _planned.removeAt(i)),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryItem(
                            label: 'IPS Rencana',
                            value: formatGpa(plannedIps),
                          ),
                        ),
                        Expanded(
                          child: _SummaryItem(
                            label: 'SKS Rencana',
                            value: '$plannedCredits SKS',
                          ),
                        ),
                        Expanded(
                          child: _SummaryItem(
                            label: 'Proyeksi IPK',
                            value: formatGpa(projectedIpk),
                          ),
                        ),
                      ],
                    ),
                    if (projectedPredicate != null) ...[
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          'Predikat proyeksi: $projectedPredicate',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(color: colorScheme.onPrimaryContainer),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
