import 'package:flutter/material.dart';
import '../../../../core/theme/kost_palette.dart';

class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final style = _styleForStatus(status, p);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: style.foreground,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            style.label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: style.foreground,
            ),
          ),
        ],
      ),
    );
  }

  _BadgeStyle _styleForStatus(String raw, KostPalette p) {
    return switch (raw.toLowerCase()) {
      'available' => _BadgeStyle(
        label: 'Tersedia',
        background: p.pillGreenBg,
        foreground: p.pillGreenFg,
      ),
      'occupied' || 'active' => _BadgeStyle(
        label: 'Terisi / Aktif',
        background: p.pillBlueBg,
        foreground: p.pillBlueFg,
      ),
      'reserved' => _BadgeStyle(
        label: 'Dipesan',
        background: p.pillAmberBg,
        foreground: p.pillAmberFg,
      ),
      'pending_approval' => _BadgeStyle(
        label: 'Menunggu Persetujuan',
        background: p.pillAmberBg,
        foreground: p.pillAmberFg,
      ),
      'pending_payment' => _BadgeStyle(
        label: 'Menunggu Pembayaran',
        background: p.pillAmberBg,
        foreground: p.pillAmberFg,
      ),
      'under_maintenance' => _BadgeStyle(
        label: 'Perawatan',
        background: p.pillRoseBg,
        foreground: p.pillRoseFg,
      ),
      'completed' => _BadgeStyle(
        label: 'Selesai',
        background: p.surfaceSubtle,
        foreground: p.textSecondary,
      ),
      'cancelled' || 'rejected' || 'expired' => _BadgeStyle(
        label: raw.toUpperCase(),
        background: p.pillRoseBg,
        foreground: p.pillRoseFg,
      ),
      _ => _BadgeStyle(
        label: raw,
        background: p.surfaceSubtle,
        foreground: p.textSecondary,
      ),
    };
  }
}

class _BadgeStyle {
  const _BadgeStyle({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;
}
