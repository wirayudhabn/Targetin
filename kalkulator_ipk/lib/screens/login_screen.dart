import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

/// Layar Selamat Datang & Masuk (SC-07) dengan gaya Minimalist Warm UI:
/// - Latar krem hangat dengan dekorasi geometris abstrak di kiri & kanan atas
/// - Field berbingkai membulat dengan floating label Material 3
/// - Tombol penuh membulat (pill) untuk Email, Google, dan Mode Tamu
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Palet hangat khusus layar Login (oranye kontras >= 4,5:1 di atas putih/krem).
  static const Color _warmCreamBg = Color(0xFFFAF7F2);
  static const Color _warmOrangePrimary = Color(0xFFC2410C);
  static const Color _warmYellowShape = Color(0xFFFDE68A);
  static const Color _warmOrangeShape = Color(0xFFFDBA74);
  static const Color _warmFieldBg = Color(0xFFFFFFFF);
  static const Color _warmOutline = Color(0xFFE7E0D6);

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isRegisterMode = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitEmail(AuthProvider auth) async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    if (_isRegisterMode) {
      await auth.registerWithEmail(
        email: _emailController.text,
        password: _passwordController.text,
        displayName: _nameController.text,
      );
    } else {
      await auth.signInWithEmail(
        email: _emailController.text,
        password: _passwordController.text,
      );
    }
  }

  InputDecoration _warmInputDecoration({
    required String label,
    required IconData icon,
    required bool isDark,
    Widget? suffixIcon,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final fillColor = isDark ? colorScheme.surfaceContainerLow : _warmFieldBg;
    final borderColor = isDark ? colorScheme.outlineVariant : _warmOutline;
    final focusColor = isDark ? colorScheme.tertiary : _warmOrangePrimary;

    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: fillColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: focusColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: colorScheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: colorScheme.error, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();

    final bgColor = isDark ? colorScheme.surface : _warmCreamBg;
    final accentColor = isDark ? colorScheme.tertiary : _warmOrangePrimary;
    final buttonFg = isDark ? colorScheme.onTertiary : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // Dekorasi geometris abstrak di kiri atas (setengah lingkaran kuning)
          Positioned(
            top: -56,
            left: -48,
            child: IgnorePointer(
              child: Container(
                width: 164,
                height: 164,
                decoration: BoxDecoration(
                  color: (isDark ? colorScheme.tertiary : _warmYellowShape)
                      .withValues(alpha: isDark ? 0.16 : 0.65),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          // Dekorasi geometris abstrak di kanan atas (segitiga oranye)
          Positioned(
            top: 0,
            right: 0,
            child: IgnorePointer(
              child: CustomPaint(
                size: const Size(128, 128),
                painter: _TopRightTrianglePainter(
                  color: (isDark ? colorScheme.tertiary : _warmOrangeShape)
                      .withValues(alpha: isDark ? 0.18 : 0.45),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),
                      Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.asset(
                            'assets/branding/targetin-logo-512.png',
                            width: 72,
                            height: 72,
                            semanticLabel: 'Logo Targetin',
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Targetin',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Catat nilai, pantau IPK, dan rencanakan target studimu.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 28),
                      if (auth.errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colorScheme.error.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: colorScheme.error.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline_rounded,
                                color: colorScheme.error,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  auth.errorMessage!,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(color: colorScheme.error),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_isRegisterMode) ...[
                              TextFormField(
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                decoration: _warmInputDecoration(
                                  label: 'Nama Lengkap (opsional)',
                                  icon: Icons.person_outline,
                                  isDark: isDark,
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: _warmInputDecoration(
                                label: 'Email',
                                icon: Icons.email_outlined,
                                isDark: isDark,
                              ),
                              validator: (value) {
                                final text = value?.trim() ?? '';
                                if (text.isEmpty) {
                                  return 'Email wajib diisi.';
                                }
                                if (!text.contains('@') || !text.contains('.')) {
                                  return 'Format email tidak valid.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              decoration: _warmInputDecoration(
                                label: 'Kata Sandi',
                                icon: Icons.lock_outline,
                                isDark: isDark,
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? 'Tampilkan kata sandi'
                                      : 'Sembunyikan kata sandi',
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                              ),
                              validator: (value) {
                                final text = value ?? '';
                                if (text.isEmpty) {
                                  return 'Kata sandi wajib diisi.';
                                }
                                if (_isRegisterMode && text.length < 6) {
                                  return 'Kata sandi minimal 6 karakter.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: accentColor,
                                foregroundColor: buttonFg,
                                minimumSize: const Size(double.infinity, 52),
                                shape: const StadiumBorder(),
                              ),
                              onPressed: auth.isLoading
                                  ? null
                                  : () => _submitEmail(auth),
                              child: Text(
                                auth.isLoading
                                    ? 'Memproses...'
                                    : (_isRegisterMode ? 'Daftar' : 'Masuk'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor:
                              isDark ? colorScheme.surfaceContainerLow : _warmFieldBg,
                          side: BorderSide(
                            color: isDark ? colorScheme.outlineVariant : _warmOutline,
                          ),
                          minimumSize: const Size(double.infinity, 52),
                          shape: const StadiumBorder(),
                        ),
                        onPressed: auth.isLoading ? null : auth.signInWithGoogle,
                        icon: const Icon(Icons.g_mobiledata_rounded, size: 28),
                        label: const Text('Masuk dengan Google'),
                      ),
                      const SizedBox(height: 10),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          shape: const StadiumBorder(),
                        ),
                        onPressed: auth.isLoading ? null : auth.continueAsGuest,
                        icon: const Icon(Icons.person_off_outlined, size: 18),
                        label: const Text('Lanjut tanpa akun (Mode Tamu)'),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            _isRegisterMode
                                ? 'Sudah punya akun?'
                                : 'Belum punya akun?',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                          ),
                          TextButton(
                            onPressed: auth.isLoading
                                ? null
                                : () {
                                    auth.clearError();
                                    setState(() {
                                      _isRegisterMode = !_isRegisterMode;
                                    });
                                  },
                            child: Text(
                              _isRegisterMode ? 'Masuk' : 'Daftar Sekarang',
                              style: TextStyle(
                                color: accentColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopRightTrianglePainter extends CustomPainter {
  final Color color;

  const _TopRightTrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TopRightTrianglePainter oldDelegate) =>
      oldDelegate.color != color;
}
