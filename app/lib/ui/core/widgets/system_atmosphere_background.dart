import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class SystemAtmosphereBackground extends StatefulWidget {
  const SystemAtmosphereBackground({super.key, required this.child});

  static const meteorCycleDuration = Duration(seconds: 48);
  static const meteorStreakCount = 5;
  static const _meteorMotionWidthFraction = 0.25;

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
  Timer? _meteorScheduleTimer;
  late final ValueNotifier<int> _meteorIndex = ValueNotifier(0);
  late final ValueNotifier<bool> _meteorVisible = ValueNotifier(false);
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
      duration: const Duration(seconds: 1),
    )..addStatusListener(_handleAnimationStatus);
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
    _meteorScheduleTimer?.cancel();
    _meteorScheduleTimer = null;
    if (_reduceMotion || !_appIsActive || !_tickerEnabled) {
      _controller.stop();
      _controller.value = 0;
      _meteorIndex.value = 0;
      _meteorVisible.value = false;
    } else {
      _meteorIndex.value = 0;
      _meteorVisible.value = true;
      _controller.forward(from: 0);
      _meteorScheduleTimer = Timer.periodic(
        Duration(
          milliseconds:
              SystemAtmosphereBackground.meteorCycleDuration.inMilliseconds ~/
              SystemAtmosphereBackground.meteorStreakCount,
        ),
        (_) {
          if (_reduceMotion || !_appIsActive || !_tickerEnabled) return;
          _meteorIndex.value =
              (_meteorIndex.value + 1) %
              SystemAtmosphereBackground.meteorStreakCount;
          _meteorVisible.value = true;
          _controller.forward(from: 0);
        },
      );
    }
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _meteorVisible.value = false;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _meteorScheduleTimer?.cancel();
    _controller.dispose();
    _meteorIndex.dispose();
    _meteorVisible.dispose();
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
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                fit: StackFit.expand,
                children: [
                  RepaintBoundary(
                    key: const ValueKey('system-atmosphere-repaint-boundary'),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CustomPaint(
                          key: const ValueKey('system-atmosphere-painter'),
                          painter: _SystemAtmospherePainter(
                            colorScheme: colorScheme,
                          ),
                        ),
                        CustomPaint(
                          key: const ValueKey('system-atmosphere-orbit-marker'),
                          painter: _SystemOrbitMarkerPainter(
                            color: colorScheme.primary,
                            isDark: colorScheme.brightness == Brightness.dark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    bottom: 0,
                    width:
                        constraints.maxWidth *
                        SystemAtmosphereBackground._meteorMotionWidthFraction,
                    child: RepaintBoundary(
                      key: const ValueKey(
                        'system-atmosphere-motion-repaint-boundary',
                      ),
                      child: CustomPaint(
                        key: const ValueKey('system-atmosphere-meteors'),
                        painter: _SystemMeteorPainter(
                          color: colorScheme.primary,
                          isDark: colorScheme.brightness == Brightness.dark,
                          controller: _controller,
                          meteorIndex: _meteorIndex,
                          meteorVisible: _meteorVisible,
                        ),
                        willChange: true,
                      ),
                    ),
                  ),
                ],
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
  const _SystemAtmospherePainter({required this.colorScheme});

  final ColorScheme colorScheme;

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
      oldDelegate.colorScheme != colorScheme;
}

class _SystemOrbitMarkerPainter extends CustomPainter {
  const _SystemOrbitMarkerPainter({required this.color, required this.isDark});

  final Color color;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final orbitCenter = Offset(size.width * 0.88, size.height * 0.14);
    final orbitRadius = math.min(size.width, size.height) * 0.31;
    final orbitRect = Rect.fromCircle(center: orbitCenter, radius: orbitRadius);
    const markerAngle = math.pi * 0.25;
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
        ..color = color.withAlpha(isDark ? 76 : 64)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      marker,
      3,
      Paint()..color = color.withAlpha(isDark ? 100 : 84),
    );
  }

  @override
  bool shouldRepaint(covariant _SystemOrbitMarkerPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.isDark != isDark;
}

class _SystemMeteorPainter extends CustomPainter {
  _SystemMeteorPainter({
    required this.color,
    required this.isDark,
    required this.controller,
    required this.meteorIndex,
    required this.meteorVisible,
  }) : super(
         repaint: Listenable.merge([controller, meteorIndex, meteorVisible]),
       );

  final Color color;
  final bool isDark;
  final Animation<double> controller;
  final ValueNotifier<int> meteorIndex;
  final ValueNotifier<bool> meteorVisible;

  static const _lanes = [0.08, 0.16, 0.25, 0.84, 0.92];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || !meteorVisible.value) return;

    final progress = controller.value;
    if (progress >= 1) return;

    const motionWidthFraction =
        SystemAtmosphereBackground._meteorMotionWidthFraction;
    const screenLeft = 1 - motionWidthFraction;
    final trailLength = math.min(52.0, size.width * 0.12 / motionWidthFraction);
    final lane = _lanes[meteorIndex.value];
    final start = Offset(
      size.width * (1.04 - screenLeft) / motionWidthFraction,
      size.height * (lane - 0.02),
    );
    final end = Offset(
      size.width * (0.78 - screenLeft) / motionWidthFraction,
      size.height * (lane + 0.02),
    );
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

  @override
  bool shouldRepaint(covariant _SystemMeteorPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.isDark != isDark ||
      oldDelegate.controller != controller ||
      oldDelegate.meteorIndex != meteorIndex ||
      oldDelegate.meteorVisible != meteorVisible;
}
