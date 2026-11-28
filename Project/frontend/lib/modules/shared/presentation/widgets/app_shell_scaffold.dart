import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/domain/entities/auth_user.dart';
import 'app_button.dart';

class AppShellScaffold extends StatelessWidget {
  const AppShellScaffold({
    super.key,
    required this.title,
    required this.user,
    required this.onLogout,
    required this.body,
  });

  final String title;
  final AuthUser user;
  final VoidCallback onLogout;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return Scaffold(
      appBar: isWide
          ? null
          : AppBar(title: Text(title), backgroundColor: AppColors.surface),
      drawer: isWide ? null : Drawer(child: _SidebarContent(user: user)),
      body: Row(
        children: [
          if (isWide)
            SizedBox(
              width: 248,
              child: Material(
                color: AppColors.surface,
                child: _SidebarContent(user: user),
              ),
            ),
          if (isWide) const VerticalDivider(width: 1, color: AppColors.border),
          Expanded(
            child: Column(
              children: [
                if (isWide)
                  _TopBar(title: title, user: user, onLogout: onLogout),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: body,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.user,
    required this.onLogout,
  });

  final String title;
  final AuthUser user;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const Spacer(),
          Text(
            '${user.name} (${user.primaryRoleLabel})',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(width: AppSpacing.md),
          AppButton(
            label: 'Keluar',
            icon: Icons.logout,
            variant: AppButtonVariant.secondary,
            onPressed: onLogout,
          ),
        ],
      ),
    );
  }
}

class _SidebarContent extends StatelessWidget {
  const _SidebarContent({required this.user});

  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String)>[
      (Icons.dashboard_outlined, 'Ringkasan Hunian'),
      if (user.isOwner) (Icons.apartment_outlined, 'Kelola Gedung'),
      (Icons.meeting_room_outlined, 'Kamar & Tipe'),
      (Icons.receipt_long_outlined, 'Keuangan & Tagihan'),
      (Icons.build_outlined, 'Pemeliharaan'),
      (Icons.smart_toy_outlined, 'Asisten AI (MCP)'),
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const Text(
            'Manajemen Kost',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          for (final item in items)
            ListTile(
              leading: Icon(item.$1, color: AppColors.textSecondary),
              title: Text(item.$2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              onTap: () {},
            ),
        ],
      ),
    );
  }
}
