import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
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
    AuthProvider? authProvider;
    try {
      authProvider = context.watch<AuthProvider>();
    } catch (_) {
      authProvider = null;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (authProvider != null) ...[
            Text(
              'Akun',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _AccountCard(authProvider: authProvider),
            const SizedBox(height: 24),
          ],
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
              backgroundImage:
                  user.photoUrl != null ? NetworkImage(user.photoUrl!) : null,
              child: user.photoUrl == null
                  ? Text(
                      user.initials,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                          ),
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
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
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
