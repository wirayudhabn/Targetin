import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/semester.dart';
import '../providers/study_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/state_views.dart';
import 'semester_detail_screen.dart';
import 'settings_screen.dart';

/// Layar Beranda/Dashboard yang menampilkan ringkasan IPK, tren IPS,
/// total SKS, batas SKS semester berikutnya, dan daftar semester terbaru.
class DashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const DashboardScreen({
    super.key,
    required this.onNavigateTab,
  });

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
          IconButton(
            tooltip: 'Pengaturan Tema',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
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
              onRetry: provider.loadSemesters,
            );
          }
          if (provider.isEmpty) {
            return EmptyStateView(
              icon: Icons.school_outlined,
              title: 'Belum Ada Data Studi',
              description:
                  'Tambahkan semester pertama dan nilai mata kuliah untuk mulai menghitung IPK dan batas SKS.',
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
                ...provider.semesters.reversed.take(3).map(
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

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.heroCardGradient(brightness),
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'IPK Kumulatif',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
              ),
              if (trend != null) _TrendBadge(trend: trend),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            formatGpa(ipk),
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: Colors.white,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            ipk == null
                ? 'Belum ada mata kuliah yang tercatat.'
                : 'Dihitung dari ${provider.totalCredits} SKS pada ${provider.semesters.length} semester',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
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
    final bgColor = isUp
        ? const Color(0xFF16A34A)
        : isDown
            ? const Color(0xFFDC2626)
            : Colors.white24;

    return Container(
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
            '${formatTrend(trend)} IPS',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Colors.white,
                ),
          ),
        ],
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

    return Row(
      children: [
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total SKS',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 6),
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
                children: [
                  Text(
                    'Batas SKS Depan',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    maxCredits == null ? '-' : '$maxCredits SKS',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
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
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        TextButton(
          onPressed: onAction,
          child: Text(actionLabel),
        ),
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
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                ),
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
