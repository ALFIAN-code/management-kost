import 'package:flutter/material.dart';
import '../../../../core/theme/kost_palette.dart';

class KostLogo extends StatelessWidget {
  const KostLogo({
    super.key,
    this.showWordmark = true,
    this.size = 34,
    this.titleColor,
    this.subtitleColor,
  });

  final bool showWordmark;
  final double size;
  final Color? titleColor;
  final Color? subtitleColor;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final fg = titleColor ?? p.textPrimary;
    final sub = subtitleColor ?? p.textMuted;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _KostLogoPainter(strokeColor: fg, amber: p.amber),
          ),
        ),
        if (showWordmark) ...[
          const SizedBox(width: 11),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'KostFlow',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  height: 1.0,
                  color: fg,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Modular Kost OS',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: sub,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _KostLogoPainter extends CustomPainter {
  const _KostLogoPainter({required this.strokeColor, required this.amber});

  final Color strokeColor;
  final Color amber;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 32.0;
    final stroke = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4 * s;

    // Top-left rounded square
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(4 * s, 4 * s, 10.5 * s, 10.5 * s),
        Radius.circular(4 * s),
      ),
      stroke,
    );

    // Top-right warm amber pill
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(17.5 * s, 4 * s, 10.5 * s, 10.5 * s),
        Radius.circular(5.25 * s),
      ),
      Paint()..color = amber,
    );

    // Bottom-left tinted amber pill
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(4 * s, 17.5 * s, 10.5 * s, 10.5 * s),
        Radius.circular(5.25 * s),
      ),
      Paint()..color = amber.withValues(alpha: 0.28),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(4 * s, 17.5 * s, 10.5 * s, 10.5 * s),
        Radius.circular(5.25 * s),
      ),
      Paint()
        ..color = amber
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 * s,
    );

    // Bottom-right rounded square
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(17.5 * s, 17.5 * s, 10.5 * s, 10.5 * s),
        Radius.circular(4 * s),
      ),
      stroke,
    );

    // Center hub dot
    canvas.drawCircle(
      Offset(16 * s, 16 * s),
      2.6 * s,
      Paint()..color = strokeColor,
    );
  }

  @override
  bool shouldRepaint(covariant _KostLogoPainter oldDelegate) =>
      oldDelegate.strokeColor != strokeColor || oldDelegate.amber != amber;
}
