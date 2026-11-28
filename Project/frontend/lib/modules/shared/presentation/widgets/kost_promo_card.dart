import 'package:flutter/material.dart';

class KostPromoCard extends StatefulWidget {
  const KostPromoCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String ctaLabel;
  final VoidCallback onTap;

  @override
  State<KostPromoCard> createState() => _KostPromoCardState();
}

class _KostPromoCardState extends State<KostPromoCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        transform: _hovered
            ? Matrix4.translationValues(0, -3, 0)
            : Matrix4.identity(),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF9B349), Color(0xFFF5A623), Color(0xFFEE9314)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(
                0xFFF5A623,
              ).withValues(alpha: _hovered ? 0.36 : 0.24),
              blurRadius: _hovered ? 28 : 20,
              offset: Offset(0, _hovered ? 14 : 10),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                      letterSpacing: -0.3,
                      color: Color(0xFF111113),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF111113).withValues(alpha: 0.78),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF111113),
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.18),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.ctaLabel,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: Color(0xFFF5A623),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(
                        width: 110,
                        height: 64,
                        child: CustomPaint(painter: _PromoArtPainter()),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PromoArtPainter extends CustomPainter {
  const _PromoArtPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 110.0;
    // Left chart block
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(2 * s, 16 * s, 40 * s, 40 * s),
        Radius.circular(8 * s),
      ),
      Paint()..color = const Color(0xFFFFF8EC),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(9 * s, 36 * s, 6 * s, 14 * s),
        Radius.circular(3 * s),
      ),
      Paint()..color = const Color(0xFFF5A623),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(19 * s, 28 * s, 6 * s, 22 * s),
        Radius.circular(3 * s),
      ),
      Paint()..color = const Color(0xFF111113),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(29 * s, 22 * s, 6 * s, 28 * s),
        Radius.circular(3 * s),
      ),
      Paint()..color = const Color(0xFF2563EB),
    );

    // Building block
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(48 * s, 6 * s, 54 * s, 50 * s),
        Radius.circular(10 * s),
      ),
      Paint()..color = const Color(0xFF18181B),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(56 * s, 15 * s, 14 * s, 11 * s),
        Radius.circular(3 * s),
      ),
      Paint()..color = const Color(0xFFFDE68A),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(78 * s, 15 * s, 14 * s, 11 * s),
        Radius.circular(3 * s),
      ),
      Paint()..color = const Color(0xFFFFF8EC),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(56 * s, 32 * s, 14 * s, 11 * s),
        Radius.circular(3 * s),
      ),
      Paint()..color = const Color(0xFFFFF8EC),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(78 * s, 32 * s, 14 * s, 11 * s),
        Radius.circular(3 * s),
      ),
      Paint()..color = const Color(0xFFF5A623),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
