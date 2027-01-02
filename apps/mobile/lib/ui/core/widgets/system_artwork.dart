import 'dart:math' as math;

import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_theme.dart';
import '../utils/app_icons.dart';

enum SystemArtworkKind { character, quest, archive }

class SystemArtwork extends StatelessWidget {
  const SystemArtwork({
    super.key,
    required this.kind,
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.detail,
    this.readout,
  });

  final SystemArtworkKind kind;
  final IconData icon;
  final String eyebrow;
  final String title;
  final String detail;
  final String? readout;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < AppTokens.compactBreakpoint;
        final symbolSize = compact ? 52.0 : 64.0;
        final symbol = ExcludeSemantics(
          child: Container(
            width: symbolSize,
            height: symbolSize,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              shape: BoxShape.circle,
              border: Border.all(color: colors.primary, width: 1.5),
            ),
            child: Icon(
              icon,
              size: compact ? AppTokens.iconStandard : AppTokens.iconFeature,
              color: colors.onPrimaryContainer,
            ),
          ),
        );

        return Container(
          key: ValueKey('system-artwork-${kind.name}'),
          width: constraints.hasBoundedWidth ? constraints.maxWidth : null,
          constraints: BoxConstraints(minHeight: compact ? 148 : 164),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors.surfaceContainerHighest,
                colors.primaryContainer.withAlpha(
                  colors.brightness == Brightness.dark ? 210 : 150,
                ),
              ],
            ),
            borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          ),
          child: Stack(
            children: [
              if (kind == SystemArtworkKind.quest)
                Positioned(
                  top: 0,
                  right: 0,
                  bottom: 0,
                  child: SizedBox(
                    key: const ValueKey('system-artwork-quest-visual-region'),
                    width: AppTokens.space4 + symbolSize + AppTokens.space3,
                    child: ExcludeSemantics(
                      child: CustomPaint(
                        painter: _SystemArtworkPainter(
                          kind: kind,
                          colors: colors,
                          compact: compact,
                        ),
                      ),
                    ),
                  ),
                )
              else
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      painter: _SystemArtworkPainter(
                        kind: kind,
                        colors: colors,
                        compact: compact,
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(AppTokens.space4),
                child: Row(
                  children: [
                    Expanded(
                      flex: kind == SystemArtworkKind.archive ? 6 : 1,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            eyebrow.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: colors.tertiary,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.1,
                                ),
                          ),
                          const SizedBox(height: AppTokens.space2),
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style:
                                (compact
                                        ? Theme.of(context).textTheme.titleLarge
                                        : Theme.of(
                                            context,
                                          ).textTheme.headlineSmall)
                                    ?.copyWith(
                                      color: colors.onSurface,
                                      fontWeight: FontWeight.w700,
                                    ),
                          ),
                          const SizedBox(height: AppTokens.space1),
                          Text(
                            detail,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                          if (readout != null) ...[
                            const SizedBox(height: AppTokens.space2),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                borderRadius: BorderRadius.circular(
                                  AppTokens.radiusInput,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppTokens.space2,
                                  vertical: AppTokens.space1,
                                ),
                                child: Text(
                                  readout!,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: colors.onPrimaryContainer,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: AppTokens.space3),
                    if (kind == SystemArtworkKind.archive)
                      Expanded(
                        flex: 4,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: symbol,
                        ),
                      )
                    else
                      symbol,
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SystemArtworkPainter extends CustomPainter {
  const _SystemArtworkPainter({
    required this.kind,
    required this.colors,
    required this.compact,
  });

  final SystemArtworkKind kind;
  final ColorScheme colors;
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final symbolSize = compact ? 52.0 : 64.0;
    final center = kind == SystemArtworkKind.quest
        ? Offset(
            size.width - AppTokens.space4 - symbolSize / 2,
            size.height * 0.5,
          )
        : Offset(size.width * 0.83, size.height * 0.5);
    final radius = kind == SystemArtworkKind.quest
        ? math.min(size.height * 0.36, symbolSize * 0.5)
        : math.min(
            size.height * 0.36,
            size.width * (kind == SystemArtworkKind.archive ? 0.14 : 0.18),
          );
    final orbitPaint = Paint()
      ..color = colors.tertiary.withAlpha(100)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (final factor in [0.68, 0.92, 1.18]) {
      canvas.drawCircle(center, radius * factor, orbitPaint);
    }
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 1.32),
      -math.pi * 0.84,
      math.pi * 0.52,
      false,
      Paint()
        ..color = colors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    switch (kind) {
      case SystemArtworkKind.character:
        _paintCharacterCrest(canvas, center, radius);
      case SystemArtworkKind.quest:
        _paintQuestTarget(canvas, center, radius);
      case SystemArtworkKind.archive:
        _paintArchive(canvas, center, radius);
    }
  }

  void _paintCharacterCrest(Canvas canvas, Offset center, double radius) {
    final crest = Path()
      ..moveTo(center.dx, center.dy - radius * 0.68)
      ..lineTo(center.dx + radius * 0.58, center.dy - radius * 0.38)
      ..lineTo(center.dx + radius * 0.48, center.dy + radius * 0.28)
      ..lineTo(center.dx, center.dy + radius * 0.7)
      ..lineTo(center.dx - radius * 0.48, center.dy + radius * 0.28)
      ..lineTo(center.dx - radius * 0.58, center.dy - radius * 0.38)
      ..close();
    canvas.drawPath(
      crest,
      Paint()
        ..color = colors.primaryContainer.withAlpha(190)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      crest,
      Paint()
        ..color = colors.tertiary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawCircle(center, radius * 0.16, Paint()..color = colors.primary);
  }

  void _paintQuestTarget(Canvas canvas, Offset center, double radius) {
    final targetPaint = Paint()
      ..color = colors.primaryContainer
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas
      ..drawCircle(center, radius * 0.66, targetPaint)
      ..drawCircle(center, radius * 0.34, targetPaint)
      ..drawLine(
        Offset(center.dx - radius * 0.95, center.dy),
        Offset(center.dx + radius * 0.95, center.dy),
        targetPaint,
      )
      ..drawLine(
        Offset(center.dx, center.dy - radius * 0.95),
        Offset(center.dx, center.dy + radius * 0.95),
        targetPaint,
      );
    canvas.drawCircle(center, radius * 0.12, Paint()..color = colors.tertiary);
  }

  void _paintArchive(Canvas canvas, Offset center, double radius) {
    final pagePaint = Paint()
      ..color = colors.primaryContainer.withAlpha(190)
      ..style = PaintingStyle.fill;
    final linePaint = Paint()
      ..color = colors.tertiary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final leftPage = Path()
      ..moveTo(center.dx - radius * 0.7, center.dy - radius * 0.5)
      ..quadraticBezierTo(
        center.dx - radius * 0.2,
        center.dy - radius * 0.68,
        center.dx,
        center.dy - radius * 0.3,
      )
      ..lineTo(center.dx, center.dy + radius * 0.58)
      ..quadraticBezierTo(
        center.dx - radius * 0.25,
        center.dy + radius * 0.26,
        center.dx - radius * 0.7,
        center.dy + radius * 0.5,
      )
      ..close();
    final rightPage = Path()
      ..moveTo(center.dx + radius * 0.7, center.dy - radius * 0.5)
      ..quadraticBezierTo(
        center.dx + radius * 0.2,
        center.dy - radius * 0.68,
        center.dx,
        center.dy - radius * 0.3,
      )
      ..lineTo(center.dx, center.dy + radius * 0.58)
      ..quadraticBezierTo(
        center.dx + radius * 0.25,
        center.dy + radius * 0.26,
        center.dx + radius * 0.7,
        center.dy + radius * 0.5,
      )
      ..close();
    canvas
      ..drawPath(leftPage, pagePaint)
      ..drawPath(rightPage, pagePaint)
      ..drawPath(leftPage, linePaint)
      ..drawPath(rightPage, linePaint)
      ..drawLine(
        Offset(center.dx - radius * 0.48, center.dy - radius * 0.12),
        Offset(center.dx - radius * 0.13, center.dy - radius * 0.18),
        linePaint,
      )
      ..drawLine(
        Offset(center.dx + radius * 0.13, center.dy - radius * 0.18),
        Offset(center.dx + radius * 0.48, center.dy - radius * 0.12),
        linePaint,
      );
  }

  @override
  bool shouldRepaint(covariant _SystemArtworkPainter oldDelegate) =>
      kind != oldDelegate.kind || colors != oldDelegate.colors;
}

@Preview(name: 'Hệ thống / Hồ sơ nhân vật', group: 'Thức Tỉnh')
Widget systemArtworkPreview() {
  return MaterialApp(
    theme: AppTheme.dark,
    home: const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(AppTokens.space4),
          child: SystemArtwork(
            kind: SystemArtworkKind.character,
            icon: AppIcons.shield,
            eyebrow: 'Hồ sơ / Nhân vật',
            title: 'Minh Anh',
            detail: 'Chiến binh · Cấp 4',
          ),
        ),
      ),
    ),
  );
}
