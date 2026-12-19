import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/semester.dart';
import '../providers/study_provider.dart';
import '../services/grading_rules.dart';
import '../services/input_validator.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/state_views.dart';
import 'semester_detail_screen.dart';
import 'settings_screen.dart';

/// Layar Beranda/Dashboard yang menampilkan ringkasan IPK, tren IPS,
/// total SKS, batas SKS semester berikutnya, dan daftar semester terbaru.
class DashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const DashboardScreen({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/branding/targetin-logo-512.png',
                width: 28,
                height: 28,
                semanticLabel: 'Logo Targetin',
              ),
            ),
            const SizedBox(width: 10),
            const Text('Targetin'),
          ],
        ),
        actions: [
          Semantics(
            button: true,
            label: 'Buka Pengaturan',
            child: IconButton(
              tooltip: 'Pengaturan',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
          ),
        ],
      ),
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
          if (provider.isEmpty) {
            return EmptyStateView(
              icon: Icons.school_outlined,
              title: 'Belum Ada Data Studi',
              description: 'Tambahkan semester pertama dan nilai mata kuliah untuk mulai menghitung IPK dan batas SKS.',
              actionLabel: 'Buka Daftar Semester',
              onAction: () => onNavigateTab(1),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.loadSemesters,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _HeroIpkCard(provider: provider),
                const SizedBox(height: 16),
                _QuickStatsRow(provider: provider),
                const SizedBox(height: 24),
                _SectionHeader(
                  title: 'Ringkasan Semester',
                  actionLabel: 'Lihat Semua',
                  onAction: () => onNavigateTab(1),
                ),
                const SizedBox(height: 12),
                ...provider.semesters.reversed
                    .take(3)
                    .map(
                      (semester) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _SemesterSummaryTile(
                          semester: semester,
                          ips: provider.getIpsForSemester(semester),
                          credits: provider.getCreditsForSemester(semester),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SemesterDetailScreen(
                                  semesterId: semester.id!,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                const SizedBox(height: 16),
                _QuickActionRow(onNavigateTab: onNavigateTab),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HeroIpkCard extends StatelessWidget {
  final StudyProvider provider;

  const _HeroIpkCard({required this.provider});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final ipk = provider.ipk;
    final trend = provider.ipsTrend;
    final predicate = GradingRules.getPredicate(ipk);

    return AnimatedContainer(
      duration: AppTheme.motionDuration(context),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.heroCardGradient(brightness),
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: brightness == Brightness.dark ? 0.25 : 0.08,
            ),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Text(
                'IPK Kumulatif',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: Colors.white.withValues(alpha: 0.95)),
              ),
              if (trend != null) _TrendBadge(trend: trend),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatGpa(ipk),
                style: Theme.of(context).textTheme.displayMedium
                    ?.copyWith(color: Colors.white),
              ),
              if (predicate != null) ...[
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      predicate,
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            ipk == null
                ? 'Belum ada mata kuliah yang tercatat.'
                : 'Dihitung dari ${provider.totalCredits} SKS pada ${provider.semesters.length} semester',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: Colors.white.withValues(alpha: 0.92)),
          ),
          const SizedBox(height: 16),
          _TargetProgressBar(provider: provider),
        ],
      ),
    );
  }
}

class _TargetProgressBar extends StatelessWidget {
  final StudyProvider provider;

  const _TargetProgressBar({required this.provider});

  Future<void> _editTargetIpk(BuildContext context) async {
    final controller = TextEditingController(
      text: formatGpa(provider.targetIpk),
    );
    final formKey = GlobalKey<FormState>();

    final newTarget = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ubah Target IPK'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Target IPK (0,00 - 4,00)',
              hintText: 'Contoh: 3,75',
            ),
            validator: InputValidator.validateTargetIpkText,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              final parsed = InputValidator.parseDecimal(controller.text);
              Navigator.of(dialogContext).pop(parsed);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (newTarget != null) {
      try {
        await provider.setTargetIpk(newTarget);
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = provider.targetIpkProgress;
    final percent = (progress * 100).round();
    final isReached =
        provider.ipk != null && provider.ipk! >= provider.targetIpk;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.flag_rounded,
                size: 16,
                color: Color(0xFFFBBF24),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Target IPK: ${formatGpa(provider.targetIpk)}',
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: Colors.white),
                ),
              ),
              Text(
                isReached ? 'Tercapai!' : '$percent%',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: const Color(0xFFFDE68A)),
              ),
              const SizedBox(width: 4),
              Semantics(
                button: true,
                label: 'Ubah target IPK',
                child: InkWell(
                  onTap: () => _editTargetIpk(context),
                  borderRadius: BorderRadius.circular(16),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.edit_outlined,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Semantics(
            label: 'Progres menuju target IPK $percent persen',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: progress),
                duration: AppTheme.motionDuration(context, milliseconds: 450),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return LinearProgressIndicator(
                    value: value,
                    minHeight: 8,
                    backgroundColor: Colors.white.withValues(alpha: 0.24),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFFFBBF24),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendBadge extends StatelessWidget {
  final double trend;

  const _TrendBadge({required this.trend});

  @override
  Widget build(BuildContext context) {
    final isUp = trend > 0;
    final isDown = trend < 0;
    final icon = isUp
        ? Icons.trending_up_rounded
        : isDown
        ? Icons.trending_down_rounded
        : Icons.trending_flat_rounded;
    final directionLabel = isUp
        ? 'Naik'
        : isDown
        ? 'Turun'
        : 'Stabil';
    // Warna latar badge dipilih agar kontras teks putih tetap >= 4,5:1.
    final bgColor = isUp
        ? const Color(0xFF15803D)
        : isDown
        ? const Color(0xFFB91C1C)
        : Colors.black.withValues(alpha: 0.28);

    return Semantics(
      label: 'Tren IPS $directionLabel ${formatTrend(trend)}',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: Colors.white),
            const SizedBox(width: 4),
            Text(
              '$directionLabel ${formatTrend(trend)}',
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickStatsRow extends StatelessWidget {
  final StudyProvider provider;

  const _QuickStatsRow({required this.provider});

  @override
  Widget build(BuildContext context) {
    final maxCredits = provider.nextSemesterMaxCredits;
    final latestIps = provider.latestSemesterIps;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.menu_book_outlined,
                          size: 16,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Total SKS',
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${provider.totalCredits} SKS',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'IPS Terakhir: ${formatGpa(latestIps)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.speed_outlined,
                          size: 16,
                          color: Theme.of(context).colorScheme.tertiary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Batas SKS Depan',
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      maxCredits == null ? '-' : '$maxCredits SKS',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: Theme.of(context).colorScheme.tertiary,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      maxCredits == null
                          ? 'Isi mata kuliah dulu'
                          : 'Berdasarkan IPS akhir',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }
}

class _SemesterSummaryTile extends StatelessWidget {
  final Semester semester;
  final double? ips;
  final int credits;
  final VoidCallback onTap;

  const _SemesterSummaryTile({
    required this.semester,
    required this.ips,
    required this.credits,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        ),
        onTap: onTap,
        title: Text(
          semester.name,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text('${semester.courses.length} mata kuliah • $credits SKS'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            'IPS ${formatGpa(ips)}',
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: colorScheme.onPrimaryContainer),
          ),
        ),
      ),
    );
  }
}

class _QuickActionRow extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const _QuickActionRow({required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => onNavigateTab(2),
            icon: const Icon(Icons.track_changes_outlined),
            label: const Text('Simulasi Target'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => onNavigateTab(3),
            icon: const Icon(Icons.show_chart_rounded),
            label: const Text('Grafik IPS'),
          ),
        ),
      ],
    );
  }
}
