import 'package:flutter/material.dart';
import '../../../../core/theme/kost_palette.dart';

class KostBoardCard extends StatefulWidget {
  const KostBoardCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(20),
    this.borderColor,
    this.borderWidth = 1,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final double borderWidth;

  @override
  State<KostBoardCard> createState() => _KostBoardCardState();
}

class _KostBoardCardState extends State<KostBoardCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final activeBorder =
        widget.borderColor ?? (_hovered ? p.borderStrong : p.border);

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        transform: _hovered && widget.onTap != null
            ? Matrix4.translationValues(0, -3, 0)
            : Matrix4.identity(),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: activeBorder, width: widget.borderWidth),
          boxShadow: [
            BoxShadow(
              color: _hovered && widget.onTap != null
                  ? p.cardShadowHoverColor
                  : p.cardShadowColor,
              blurRadius: _hovered && widget.onTap != null ? 28 : 18,
              offset: Offset(0, _hovered && widget.onTap != null ? 12 : 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: widget.onTap,
            child: Padding(padding: widget.padding, child: widget.child),
          ),
        ),
      ),
    );
  }
}

class KostFilterPill extends StatelessWidget {
  const KostFilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.fromLTRB(14, 6, count != null ? 7 : 14, 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: selected
                ? LinearGradient(colors: [p.amber, p.amberLight])
                : null,
            color: selected ? null : p.surface,
            border: selected ? null : Border.all(color: p.border),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: p.amber.withValues(alpha: 0.28),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? const Color(0xFF111113) : p.textPrimary,
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: 8),
                Container(
                  constraints: const BoxConstraints(
                    minWidth: 22,
                    minHeight: 22,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xFF111113) : p.surfaceSubtle,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: selected ? Colors.white : p.textPrimary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class KostDualBadge extends StatelessWidget {
  const KostDualBadge({
    super.key,
    required this.primaryCode,
    required this.secondaryLabel,
    required this.secondaryBg,
    required this.secondaryFg,
    this.primaryBg,
  });

  final String primaryCode;
  final String secondaryLabel;
  final Color secondaryBg;
  final Color secondaryFg;
  final Color? primaryBg;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final badgeColor = primaryBg ?? p.amber;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: badgeColor,
            shape: BoxShape.circle,
            border: Border.all(color: p.surface, width: 2),
          ),
          child: Text(
            primaryCode,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111113),
            ),
          ),
        ),
        Transform.translate(
          offset: const Offset(-4, 0),
          child: Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: secondaryBg,
              shape: BoxShape.circle,
              border: Border.all(color: p.surface, width: 2),
            ),
            child: Text(
              secondaryLabel,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: secondaryFg,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

enum KostToastTone { dark, amber, green, rose }

class KostToast {
  KostToast._();

  static void show(
    BuildContext context, {
    required String title,
    String? subtitle,
    KostToastTone tone = KostToastTone.dark,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    final (bg, fg) = switch (tone) {
      KostToastTone.dark => (const Color(0xFF111113), Colors.white),
      KostToastTone.amber => (const Color(0xFFF5A623), const Color(0xFF111113)),
      KostToastTone.green => (const Color(0xFF16A34A), Colors.white),
      KostToastTone.rose => (const Color(0xFFDC2626), Colors.white),
    };

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          width: 380,
          backgroundColor: bg,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
              if (subtitle != null && subtitle.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: fg.withValues(alpha: 0.88),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
  }
}
