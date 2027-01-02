import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

import '../theme/app_tokens.dart';

class AppPrimaryButton extends StatefulWidget {
  const AppPrimaryButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.isLoading = false,
    this.emphasized = false,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final bool isLoading;
  final bool emphasized;

  @override
  State<AppPrimaryButton> createState() => _AppPrimaryButtonState();
}

class _AppPrimaryButtonState extends State<AppPrimaryButton>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;
  bool _reduceMotion = false;
  bool _appIsActive = true;
  bool _tickerEnabled = true;
  bool _motionSettingsInitialized = false;

  bool get _shouldAnimate =>
      widget.emphasized &&
      widget.onPressed != null &&
      !widget.isLoading &&
      !_reduceMotion &&
      _appIsActive &&
      _tickerEnabled;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _appIsActive =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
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
  void didUpdateWidget(covariant AppPrimaryButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.emphasized != widget.emphasized ||
        oldWidget.isLoading != widget.isLoading ||
        (oldWidget.onPressed == null) != (widget.onPressed == null)) {
      _syncAnimation();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appIsActive = state == AppLifecycleState.resumed;
    _syncAnimation();
    setState(() {});
  }

  void _syncAnimation() {
    if (_shouldAnimate) {
      if (!_controller.isAnimating) _controller.repeat();
    } else if (_controller.isAnimating) {
      _controller.stop();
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
    final colors = Theme.of(context).colorScheme;
    final isAvailable = widget.onPressed != null && !widget.isLoading;
    final button = FButton(
      size: FButtonSizeVariant.lg,
      onPress: widget.isLoading ? null : widget.onPressed,
      child: Flexible(
        child: Center(
          child: widget.isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: FCircularProgress(
                    size: FCircularProgressSizeVariant.sm,
                  ),
                )
              : widget.child,
        ),
      ),
    );

    return SizedBox(
      width: double.infinity,
      child: widget.emphasized
          ? Stack(
              fit: StackFit.passthrough,
              children: [
                button,
                Positioned.fill(
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          key: const ValueKey(
                            'app-primary-button-emphasis-border',
                          ),
                          painter: _AppPrimaryButtonBorderPainter(
                            trackColor: isAvailable
                                ? colors.onPrimary
                                : colors.primary,
                            accentColor: colors.tertiary,
                            animation: _controller,
                            isAnimating: _shouldAnimate,
                          ),
                          willChange: _shouldAnimate,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )
          : button,
    );
  }
}

class _AppPrimaryButtonBorderPainter extends CustomPainter {
  _AppPrimaryButtonBorderPainter({
    required this.trackColor,
    required this.accentColor,
    required this.animation,
    required this.isAnimating,
  }) : super(repaint: isAnimating ? animation : null);

  final Color trackColor;
  final Color accentColor;
  final Animation<double> animation;
  final bool isAnimating;
  Size? _cachedSize;
  Path? _cachedPath;
  PathMetric? _cachedMetric;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 2.5;
    if (_cachedSize != size || _cachedPath == null || _cachedMetric == null) {
      final rect = (Offset.zero & size).deflate(strokeWidth / 2);
      final path = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            rect,
            const Radius.circular(AppTokens.radiusInput - strokeWidth / 2),
          ),
        );
      _cachedSize = size;
      _cachedPath = path;
      _cachedMetric = path.computeMetrics().single;
    }

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = isAnimating ? 1.5 : strokeWidth;
    final path = _cachedPath!;
    final metric = _cachedMetric!;
    canvas.drawPath(path, trackPaint);

    final segmentLength = metric.length * 0.2;
    final start = isAnimating ? animation.value * metric.length : 0.0;
    final end = start + segmentLength;
    final accentPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    if (end <= metric.length) {
      canvas.drawPath(metric.extractPath(start, end), accentPaint);
    } else {
      final segment = Path()
        ..addPath(metric.extractPath(start, metric.length), Offset.zero)
        ..addPath(metric.extractPath(0, end - metric.length), Offset.zero);
      canvas.drawPath(segment, accentPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AppPrimaryButtonBorderPainter oldDelegate) =>
      oldDelegate.trackColor != trackColor ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.animation != animation ||
      oldDelegate.isAnimating != isAnimating;
}
