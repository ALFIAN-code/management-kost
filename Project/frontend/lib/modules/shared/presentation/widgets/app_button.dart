import 'package:flutter/material.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/kost_palette.dart';

enum AppButtonVariant { primary, amber, secondary, ghost, danger }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final child = isLoading
        ? SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: variant == AppButtonVariant.primary
                  ? p.navActiveFg
                  : p.textPrimary,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          );

    const padding = EdgeInsets.symmetric(horizontal: 18, vertical: 12);
    const pillShape = StadiumBorder();

    return switch (variant) {
      AppButtonVariant.primary => FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: p.navActiveBg,
          foregroundColor: p.navActiveFg,
          shape: pillShape,
          padding: padding,
        ),
        onPressed: isLoading ? null : onPressed,
        child: child,
      ),
      AppButtonVariant.amber => FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: p.amber,
          foregroundColor: const Color(0xFF111113),
          shape: pillShape,
          padding: padding,
        ),
        onPressed: isLoading ? null : onPressed,
        child: child,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: p.surface,
          foregroundColor: p.textPrimary,
          side: BorderSide(color: p.border),
          shape: pillShape,
          padding: padding,
        ),
        onPressed: isLoading ? null : onPressed,
        child: child,
      ),
      AppButtonVariant.danger => FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: p.pillRoseBg,
          foregroundColor: p.pillRoseFg,
          shape: pillShape,
          padding: padding,
        ),
        onPressed: isLoading ? null : onPressed,
        child: child,
      ),
      AppButtonVariant.ghost => TextButton(
        style: TextButton.styleFrom(
          foregroundColor: p.textSecondary,
          shape: pillShape,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        ),
        onPressed: isLoading ? null : onPressed,
        child: child,
      ),
    };
  }
}
