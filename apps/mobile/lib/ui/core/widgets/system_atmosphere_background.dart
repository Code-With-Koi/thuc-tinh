import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class SystemAtmosphereBackground extends StatefulWidget {
  const SystemAtmosphereBackground({super.key, required this.child});

  static const meteorCycleDuration = Duration(seconds: 48);
  static const meteorStreakCount = 5;

  static Map<int, double> meteorProgressesAt(double cyclePhase) {
    final normalizedPhase = cyclePhase.clamp(0.0, 1.0);
    const flightFraction = 1 / 48;
    final progressByIndex = <int, double>{};

    for (var index = 0; index < meteorStreakCount; index++) {
      final startPhase = index / meteorStreakCount;
      final elapsed = normalizedPhase - startPhase;
      if (elapsed >= 0 && elapsed < flightFraction) {
        progressByIndex[index] = elapsed / flightFraction;
      }
    }

    return progressByIndex;
  }

  final Widget child;

  @override
  State<SystemAtmosphereBackground> createState() =>
      _SystemAtmosphereBackgroundState();
}

class _SystemAtmosphereBackgroundState extends State<SystemAtmosphereBackground>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;
  bool _reduceMotion = false;
  bool _appIsActive = true;
  bool _tickerEnabled = true;
  bool _motionSettingsInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _appIsActive =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    _controller = AnimationController(
      vsync: this,
      duration: SystemAtmosphereBackground.meteorCycleDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final tickerEnabled = TickerMode.valuesOf(context).enabled;
    if (!_motionSettingsInitialized ||
        reduceMotion != _reduceMotion ||
        tickerEnabled != _tickerEnabled) {
      _reduceMotion = reduceMotion;
      _tickerEnabled = tickerEnabled;
      _motionSettingsInitialized = true;
      _syncAnimation();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    setState(() => _appIsActive = state == AppLifecycleState.resumed);
    _syncAnimation();
  }

  void _syncAnimation() {
    if (_reduceMotion || !_appIsActive || !_tickerEnabled) {
      _controller.stop();
    } else {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: ExcludeSemantics(
            child: RepaintBoundary(
              key: const ValueKey('system-atmosphere-repaint-boundary'),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => Stack(
                  fit: StackFit.expand,
                  children: [
                    CustomPaint(
                      key: const ValueKey('system-atmosphere-painter'),
                      painter: _SystemAtmospherePainter(
                        colorScheme: colorScheme,
                        phase: _reduceMotion ? 0 : _controller.value,
                      ),
                      willChange: !_reduceMotion,
                    ),
                    if (!_reduceMotion && _appIsActive && _tickerEnabled)
                      CustomPaint(
                        key: const ValueKey('system-atmosphere-meteors'),
                        painter: _SystemMeteorPainter(
                          color: colorScheme.primary,
                          isDark: colorScheme.brightness == Brightness.dark,
                          phase: _controller.value,
                        ),
                        willChange: true,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _SystemAtmospherePainter extends CustomPainter {
  const _SystemAtmospherePainter({
    required this.colorScheme,
    required this.phase,
  });

  final ColorScheme colorScheme;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final isDark = colorScheme.brightness == Brightness.dark;
    final accent = colorScheme.primary;
    final orbitCenter = Offset(size.width * 0.88, size.height * 0.14);
    final ambientRadius = math.max(size.width, size.height) * 0.52;
    final ambientRect = Rect.fromCircle(
      center: orbitCenter,
      radius: ambientRadius,
    );
    canvas.drawCircle(
      orbitCenter,
      ambientRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accent.withAlpha(isDark ? 38 : 34),
            accent.withAlpha(isDark ? 16 : 16),
            Colors.transparent,
          ],
          stops: const [0, 0.48, 1],
        ).createShader(ambientRect),
    );

    final lowerCenter = Offset(size.width * 0.12, size.height * 0.86);
    final lowerRadius = math.min(size.width, size.height) * 0.28;
    canvas.drawCircle(
      lowerCenter,
      lowerRadius,
      Paint()
        ..shader =
            RadialGradient(
              colors: [accent.withAlpha(isDark ? 18 : 20), Colors.transparent],
            ).createShader(
              Rect.fromCircle(center: lowerCenter, radius: lowerRadius),
            ),
    );

    final guidePaint = Paint()
      ..color = accent.withAlpha(isDark ? 38 : 42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final faintPaint = Paint()
      ..color = accent.withAlpha(isDark ? 24 : 26)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final orbitRadius = math.min(size.width, size.height) * 0.31;
    final orbitRect = Rect.fromCircle(center: orbitCenter, radius: orbitRadius);
    final planetRadius = math.max(
      9.0,
      math.min(size.width, size.height) * 0.045,
    );
    final planetRect = Rect.fromCircle(
      center: orbitCenter,
      radius: planetRadius,
    );
    canvas.drawCircle(
      orbitCenter,
      planetRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accent.withAlpha(isDark ? 58 : 50),
            accent.withAlpha(isDark ? 24 : 26),
            Colors.transparent,
          ],
          stops: const [0, 0.58, 1],
        ).createShader(planetRect),
    );
    canvas.drawCircle(
      orbitCenter,
      planetRadius * 0.34,
      Paint()..color = accent.withAlpha(isDark ? 74 : 64),
    );
    canvas.drawArc(
      orbitRect,
      math.pi * 0.15,
      math.pi * 0.58,
      false,
      guidePaint,
    );
    canvas.drawArc(
      orbitRect.inflate(12),
      math.pi * 1.15,
      math.pi * 0.23,
      false,
      faintPaint,
    );

    canvas.drawArc(
      Rect.fromCircle(
        center: lowerCenter,
        radius: math.min(size.width, size.height) * 0.24,
      ),
      -math.pi * 0.18,
      math.pi * 0.42,
      false,
      faintPaint,
    );

    final markerAngle = math.pi * (0.25 + phase * 0.58);
    final marker = Offset(
      orbitCenter.dx + math.cos(markerAngle) * orbitRadius,
      orbitCenter.dy + math.sin(markerAngle) * orbitRadius,
    );
    canvas.drawArc(
      orbitRect,
      markerAngle - 0.06,
      0.12,
      false,
      Paint()
        ..color = accent.withAlpha(isDark ? 76 : 64)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      marker,
      3,
      Paint()..color = accent.withAlpha(isDark ? 100 : 84),
    );

    const stars = [
      Offset(0.18, 0.16),
      Offset(0.39, 0.12),
      Offset(0.68, 0.22),
      Offset(0.23, 0.48),
      Offset(0.82, 0.43),
      Offset(0.41, 0.74),
      Offset(0.73, 0.84),
      Offset(0.55, 0.91),
    ];
    final starPaint = Paint()..color = accent.withAlpha(isDark ? 46 : 42);
    for (var index = 0; index < stars.length; index++) {
      final star = stars[index];
      canvas.drawCircle(
        Offset(size.width * star.dx, size.height * star.dy),
        index.isEven ? 1.6 : 1.1,
        starPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SystemAtmospherePainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.colorScheme != colorScheme;
}

class _SystemMeteorPainter extends CustomPainter {
  const _SystemMeteorPainter({
    required this.color,
    required this.isDark,
    required this.phase,
  });

  final Color color;
  final bool isDark;
  final double phase;

  static const _lanes = [0.08, 0.16, 0.25, 0.84, 0.92];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final trailLength = math.min(52.0, size.width * 0.12);
    for (final entry in SystemAtmosphereBackground.meteorProgressesAt(
      phase,
    ).entries) {
      final progress = entry.value;
      final lane = _lanes[entry.key];
      final start = Offset(size.width * 1.04, size.height * (lane - 0.02));
      final end = Offset(size.width * 0.78, size.height * (lane + 0.02));
      final head = Offset.lerp(start, end, progress)!;
      final tail = head + Offset(trailLength, -trailLength * 0.32);
      final fade = math.sin(progress * math.pi);
      final baseAlpha = isDark ? 72 : 48;

      canvas.drawLine(
        tail,
        head,
        Paint()
          ..color = color.withAlpha((baseAlpha * fade).round())
          ..strokeWidth = 1.0
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        head,
        1.3,
        Paint()..color = color.withAlpha(((baseAlpha + 42) * fade).round()),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SystemMeteorPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.isDark != isDark ||
      oldDelegate.phase != phase;
}
