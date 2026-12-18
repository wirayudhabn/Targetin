import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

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

  const TargetSimulationScreen({
    super.key,
    this.onGoToSemesters,
  });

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
      appBar: AppBar(
        title: const Text('Simulasi Target IPK'),
      ),
      body: Consumer<StudyProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const LoadingStateView();
          }
          if (provider.hasError) {
            return ErrorStateView(
              message: provider.errorMessage!,
              onRetry: provider.loadSemesters,
            );
          }
          if (provider.totalCredits == 0) {
            return EmptyStateView(
              icon: Icons.track_changes_outlined,
              title: 'Belum Ada Data Nilai',
              description:
                  'Tambahkan minimal satu mata kuliah terlebih dahulu agar simulasi target IPK dapat dihitung.',
              actionLabel:
                  widget.onGoToSemesters != null ? 'Isi Data Semester' : null,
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
          final parsedTarget = InputValidator.parseDecimal(_targetController.text);
          final targetError =
              InputValidator.validateTargetIpkText(_targetController.text);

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
                          value: '${provider.nextSemesterMaxCredits ?? '-'} SKS',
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
                          divisions:
                              maxAllowedCredits > 1 ? maxAllowedCredits - 1 : null,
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
              if (simulation != null)
                _SimulationResultCard(result: simulation),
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
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium,
        ),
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
        description =
            'Nilai dibulatkan ke atas 2 desimal agar IPS yang disarankan benar-benar cukup untuk mencapai target IPK.';
      case TargetSimulationStatus.alreadyAchieved:
        icon = Icons.celebration_outlined;
        accentColor = isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D);
        badgeLabel = 'Sudah Tercapai';
        title = 'Target sudah tercapai!';
        description =
            'IPK kamu saat ini sudah memenuhi atau melampaui target yang ditentukan.';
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
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: accentColor,
                        ),
                  ),
                ),
              ],
            ),
            if (highlightValue != null) ...[
              const SizedBox(height: 14),
              Text(
                highlightValue,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: accentColor,
                    ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: accentColor,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
