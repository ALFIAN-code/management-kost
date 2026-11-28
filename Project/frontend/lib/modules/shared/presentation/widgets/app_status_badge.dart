import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final style = _styleForStatus(status);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Text(
        style.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: style.foreground,
        ),
      ),
    );
  }

  _BadgeStyle _styleForStatus(String raw) {
    return switch (raw.toLowerCase()) {
      'available' => const _BadgeStyle(
        label: 'Tersedia',
        background: Color(0xFFDCFCE7),
        foreground: AppColors.success,
      ),
      'occupied' || 'active' => const _BadgeStyle(
        label: 'Terisi / Aktif',
        background: AppColors.primarySoft,
        foreground: AppColors.primaryDark,
      ),
      'reserved' => const _BadgeStyle(
        label: 'Dipesan',
        background: Color(0xFFFEF3C7),
        foreground: AppColors.warning,
      ),
      'pending_approval' => const _BadgeStyle(
        label: 'Menunggu Persetujuan',
        background: Color(0xFFFEF3C7),
        foreground: AppColors.warning,
      ),
      'pending_payment' => const _BadgeStyle(
        label: 'Menunggu Pembayaran',
        background: Color(0xFFFFEDD5),
        foreground: AppColors.warning,
      ),
      'under_maintenance' => const _BadgeStyle(
        label: 'Perawatan',
        background: Color(0xFFFEE2E2),
        foreground: AppColors.danger,
      ),
      'completed' => const _BadgeStyle(
        label: 'Selesai',
        background: AppColors.surfaceMuted,
        foreground: AppColors.textSecondary,
      ),
      'cancelled' || 'rejected' || 'expired' => _BadgeStyle(
        label: raw.toUpperCase(),
        background: const Color(0xFFFEE2E2),
        foreground: AppColors.danger,
      ),
      _ => _BadgeStyle(
        label: raw,
        background: AppColors.surfaceMuted,
        foreground: AppColors.textSecondary,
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
