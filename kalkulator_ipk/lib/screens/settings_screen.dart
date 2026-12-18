import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Tampilan Tema',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: RadioGroup<ThemeMode>(
              groupValue: themeProvider.themeMode,
              onChanged: (mode) {
                if (mode != null) themeProvider.setThemeMode(mode);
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
                  final minIps = rule.minIpsInHundredths / GradingRules.scaleFactor;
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
        ],
      ),
    );
  }
}
