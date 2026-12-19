import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/semester.dart';
import '../providers/study_provider.dart';
import '../services/grading_rules.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/state_views.dart';

/// Layar Grafik IPS per semester menggunakan `fl_chart` dengan animasi halus.
class GpaChartScreen extends StatelessWidget {
  final VoidCallback? onGoToSemesters;

  const GpaChartScreen({super.key, this.onGoToSemesters});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Grafik IPS')),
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

          final points = <_SemesterPoint>[];
          for (final semester in provider.semesters) {
            final ips = provider.getIpsForSemester(semester);
            if (ips != null) {
              points.add(
                _SemesterPoint(
                  semester: semester,
                  ips: ips,
                  credits: provider.getCreditsForSemester(semester),
                ),
              );
            }
          }

          if (points.isEmpty) {
            return EmptyStateView(
              icon: Icons.show_chart_rounded,
              title: 'Belum Ada Data Grafik',
              description: 'Tambahkan mata kuliah pada semester untuk melihat grafik perkembangan IPS per semester.',
              actionLabel: onGoToSemesters != null
                  ? 'Buka Daftar Semester'
                  : null,
              onAction: onGoToSemesters,
            );
          }

          final colorScheme = Theme.of(context).colorScheme;
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final chartLineColor = isDark
              ? colorScheme.primary
              : AppTheme.brandTealLarge;
          final firstCreditRule = GradingRules.creditLimitRules.first;
          final targetThreshold =
              firstCreditRule.minIpsInHundredths / GradingRules.scaleFactor;
          final spots = List.generate(
            points.length,
            (i) => FlSpot(i.toDouble(), points[i].ips),
          );

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tren IPS per Semester',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'IPK Kumulatif saat ini: ${formatGpa(provider.ipk)}',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 240,
                        child: LineChart(
                          LineChartData(
                            minY: 0,
                            maxY: GradingRules.maxIps,
                            minX: 0,
                            maxX: points.length == 1
                                ? 1
                                : (points.length - 1).toDouble(),
                            extraLinesData: ExtraLinesData(
                              horizontalLines: [
                                HorizontalLine(
                                  y: targetThreshold,
                                  color: colorScheme.tertiary,
                                  strokeWidth: 1.5,
                                  dashArray: [6, 4],
                                  label: HorizontalLineLabel(
                                    show: true,
                                    alignment: Alignment.topRight,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(color: colorScheme.tertiary),
                                    labelResolver: (_) =>
                                        'Ambang ${firstCreditRule.maxCredits} SKS: ${formatGpa(targetThreshold)}',
                                  ),
                                ),
                              ],
                            ),
                            gridData: FlGridData(
                              show: true,
                              horizontalInterval: 1.0,
                              drawVerticalLine: false,
                              getDrawingHorizontalLine: (value) => FlLine(
                                color: colorScheme.outlineVariant,
                                strokeWidth: 1,
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            titlesData: FlTitlesData(
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 38,
                                  interval: 1.0,
                                  getTitlesWidget: (value, meta) => Text(
                                    value.toStringAsFixed(1),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium,
                                  ),
                                ),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  interval: 1,
                                  reservedSize: 30,
                                  getTitlesWidget: (value, meta) {
                                    final idx = value.toInt();
                                    if (value != idx.toDouble() ||
                                        idx < 0 ||
                                        idx >= points.length) {
                                      return const SizedBox.shrink();
                                    }
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        'S${idx + 1}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            lineTouchData: LineTouchData(
                              touchTooltipData: LineTouchTooltipData(
                                getTooltipItems: (touchedSpots) {
                                  return touchedSpots.map((spot) {
                                    final idx = spot.x.toInt();
                                    final point = points[idx];
                                    return LineTooltipItem(
                                      '${point.semester.name}\nIPS: ${formatGpa(point.ips)}',
                                      const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    );
                                  }).toList();
                                },
                              ),
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                spots: spots,
                                isCurved: true,
                                preventCurveOverShooting: true,
                                color: chartLineColor,
                                barWidth: 3.5,
                                dotData: FlDotData(
                                  show: true,
                                  getDotPainter: (spot, percent, bar, index) =>
                                      FlDotCirclePainter(
                                        radius: 5,
                                        color: chartLineColor,
                                        strokeWidth: 2,
                                        strokeColor: colorScheme.surface,
                                      ),
                                ),
                                belowBarData: BarAreaData(
                                  show: true,
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      chartLineColor.withValues(alpha: 0.28),
                                      chartLineColor.withValues(alpha: 0.02),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          duration: AppTheme.motionDuration(
                            context,
                            milliseconds: 300,
                          ),
                          curve: Curves.easeOutCubic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Rincian per Semester',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              ...List.generate(points.length, (i) {
                final item = points[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: colorScheme.primaryContainer,
                        foregroundColor: colorScheme.onPrimaryContainer,
                        child: Text('S${i + 1}'),
                      ),
                      title: Text(item.semester.name),
                      subtitle: Text('${item.credits} SKS'),
                      trailing: Text(
                        formatGpa(item.ips),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: colorScheme.primary),
                      ),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _SemesterPoint {
  final Semester semester;
  final double ips;
  final int credits;

  const _SemesterPoint({
    required this.semester,
    required this.ips,
    required this.credits,
  });
}
