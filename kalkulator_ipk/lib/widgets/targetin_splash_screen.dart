import 'package:material_ui/material_ui.dart';

/// Layar splash animasi yang dibuka setiap kali aplikasi Targetin dijalankan.
///
/// Menggambar ulang elemen logo Targetin secara vektor (garis tren IPS naik
/// putih menuju cincin target amber) agar animasinya tajam dan halus di
/// segala ukuran layar.
class TargetinSplashScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const TargetinSplashScreen({
    super.key,
    required this.onFinished,
  });

  @override
  State<TargetinSplashScreen> createState() => _TargetinSplashScreenState();
}

class _TargetinSplashScreenState extends State<TargetinSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _bgScale;
  late final Animation<double> _lineProgress;
  late final Animation<double> _targetRingScale;
  late final Animation<double> _targetDotScale;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;
  bool _hasCompleted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1650),
    );

    _bgScale = Tween<double>(begin: 0.84, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.30, curve: Curves.easeOutCubic),
      ),
    );

    _lineProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.18, 0.62, curve: Curves.easeInOutCubic),
      ),
    );

    _targetRingScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.50, 0.78, curve: Curves.easeOutBack),
      ),
    );

    _targetDotScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.64, 0.86, curve: Curves.easeOutBack),
      ),
    );

    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.56, 0.86, curve: Curves.easeOut),
      ),
    );

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.56, 0.88, curve: Curves.easeOutCubic),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_hasCompleted) {
        _hasCompleted = true;
        Future<void>.delayed(const Duration(milliseconds: 220), () {
          if (mounted) widget.onFinished();
        });
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      if (!_hasCompleted) {
        _hasCompleted = true;
        _controller.value = 1.0;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onFinished();
        });
      }
    } else if (_controller.status == AnimationStatus.dismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [Color(0xFF0B1314), Color(0xFF0F2F2E)]
                : const [Color(0xFF0F766E), Color(0xFF115E59)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.scale(
                      scale: _bgScale.value,
                      child: Container(
                        width: 124,
                        height: 124,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.22),
                              blurRadius: 28,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: CustomPaint(
                          size: const Size(124, 124),
                          painter: _TargetinLogoPainter(
                            lineProgress: _lineProgress.value,
                            targetRingScale: _targetRingScale.value,
                            targetDotScale: _targetDotScale.value,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SlideTransition(
                      position: _textSlide,
                      child: Opacity(
                        opacity: _textOpacity.value,
                        child: Column(
                          children: [
                            const Text(
                              'Targetin',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Kalkulator IPK & Rencana Studi',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Menggambar logo Targetin berdasarkan koordinat asli `assets/branding/targetin-logo.svg`.
class _TargetinLogoPainter extends CustomPainter {
  final double lineProgress;
  final double targetRingScale;
  final double targetDotScale;

  const _TargetinLogoPainter({
    required this.lineProgress,
    required this.targetRingScale,
    required this.targetDotScale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 1024.0;
    canvas.save();
    canvas.scale(scale, scale);

    // Latar kotak membulat dengan gradien teal.
    final bgRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, 1024, 1024),
      const Radius.circular(224),
    );
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF14B8A6), Color(0xFF0F766E)],
      ).createShader(const Rect.fromLTWH(0, 0, 1024, 1024));
    canvas.drawRRect(bgRect, bgPaint);

    // Garis tren IPS naik berwarna putih yang tergambar progresif.
    if (lineProgress > 0) {
      final path = Path()
        ..moveTo(214, 700)
        ..lineTo(394, 560)
        ..lineTo(534, 630)
        ..lineTo(622, 510);

      final metrics = path.computeMetrics().toList();
      if (metrics.isNotEmpty) {
        final metric = metrics.first;
        final partial = metric.extractPath(0, metric.length * lineProgress);
        final linePaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 72
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        canvas.drawPath(partial, linePaint);
      }
    }

    // Cincin target amber di ujung garis.
    const targetCenter = Offset(738, 352);
    if (targetRingScale > 0) {
      final ringPaint = Paint()
        ..color = const Color(0xFFFBBF24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 56;
      canvas.drawCircle(targetCenter, 118 * targetRingScale, ringPaint);
    }

    // Titik tengah target amber.
    if (targetDotScale > 0) {
      final dotPaint = Paint()
        ..color = const Color(0xFFFBBF24)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(targetCenter, 34 * targetDotScale, dotPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TargetinLogoPainter oldDelegate) {
    return oldDelegate.lineProgress != lineProgress ||
        oldDelegate.targetRingScale != targetRingScale ||
        oldDelegate.targetDotScale != targetDotScale;
  }
}
