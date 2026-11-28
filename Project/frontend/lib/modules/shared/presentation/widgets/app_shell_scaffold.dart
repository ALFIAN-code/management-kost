import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../building/domain/entities/building.dart';
import '../../../building/presentation/cubit/building_context_cubit.dart';
import 'app_button.dart';

class AppShellScaffold extends StatelessWidget {
  const AppShellScaffold({
    super.key,
    required this.title,
    required this.activeRouteName,
    required this.body,
  });

  final String title;
  final String activeRouteName;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState.user;
    if (user == null) {
      if (authState.status == AuthStatus.unauthenticated ||
          authState.status == AuthStatus.failure) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted && Router.maybeOf(context) != null) {
            context.router.replaceAll([const LoginRoute()]);
          }
        });
      }
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isWide = MediaQuery.sizeOf(context).width >= 960;
    final navItems = _buildNavItems(user);

    return Scaffold(
      appBar: isWide
          ? null
          : AppBar(
              title: Text(title),
              backgroundColor: AppColors.surface,
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () =>
                      context.read<AuthBloc>().add(const AuthLogoutRequested()),
                ),
              ],
            ),
      drawer: isWide
          ? null
          : Drawer(
              child: _SidebarNav(
                items: navItems,
                activeRouteName: activeRouteName,
                closeDrawerOnTap: true,
              ),
            ),
      body: Row(
        children: [
          if (isWide)
            SizedBox(
              width: 248,
              child: Material(
                color: AppColors.surface,
                child: _SidebarNav(
                  items: navItems,
                  activeRouteName: activeRouteName,
                ),
              ),
            ),
          if (isWide) const VerticalDivider(width: 1, color: AppColors.border),
          Expanded(
            child: Column(
              children: [
                _TopBar(title: title, user: user, isWide: isWide),
                Expanded(
                  child: SingleChildScrollView(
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

  List<_NavItem> _buildNavItems(AuthUser user) {
    return [
      _NavItem(
        routeName: DashboardHomeRoute.name,
        route: const DashboardHomeRoute(),
        icon: Icons.dashboard_outlined,
        label: 'Dashboard Hunian',
      ),
      if (user.isOwner || user.hasPermission('building:read'))
        _NavItem(
          routeName: BuildingsRoute.name,
          route: const BuildingsRoute(),
          icon: Icons.apartment_outlined,
          label: 'Gedung & Kebijakan',
        ),
      if (user.isOwner || user.hasPermission('room:read'))
        _NavItem(
          routeName: RoomsRoute.name,
          route: const RoomsRoute(),
          icon: Icons.meeting_room_outlined,
          label: 'Kamar & Tipe',
        ),
      if (user.isOwner || user.hasPermission('occupancy:read'))
        _NavItem(
          routeName: OccupanciesRoute.name,
          route: const OccupanciesRoute(),
          icon: Icons.assignment_turned_in_outlined,
          label: 'Kontrak Sewa',
        ),
      _NavItem(
        routeName: CatalogBookingRoute.name,
        route: const CatalogBookingRoute(),
        icon: Icons.bedroom_parent_outlined,
        label: 'Katalog & Pesan Kamar',
      ),
      if (user.isOwner ||
          user.hasPermission('rbac:read') ||
          user.hasPermission('staff:manage'))
        _NavItem(
          routeName: RbacRoute.name,
          route: const RbacRoute(),
          icon: Icons.admin_panel_settings_outlined,
          label: 'Peran & Staf',
        ),
      _NavItem(
        routeName: ProfileRoute.name,
        route: const ProfileRoute(),
        icon: Icons.person_outline,
        label: 'Profil Saya',
      ),
    ];
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.user,
    required this.isWide,
  });

  final String title;
  final AuthUser user;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final bState = context.watch<BuildingContextCubit>().state;

    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.sm,
        children: [
          if (isWide)
            Text(title, style: Theme.of(context).textTheme.titleLarge),
          if (bState.buildings.isNotEmpty)
            _BuildingSwitcher(
              buildings: bState.buildings,
              active: bState.activeBuilding,
            ),
          if (isWide)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${user.name} (${user.primaryRoleLabel})',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                AppButton(
                  label: 'Keluar',
                  icon: Icons.logout,
                  variant: AppButtonVariant.secondary,
                  onPressed: () =>
                      context.read<AuthBloc>().add(const AuthLogoutRequested()),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _BuildingSwitcher extends StatelessWidget {
  const _BuildingSwitcher({required this.buildings, this.active});

  final List<BuildingEntity> buildings;
  final BuildingEntity? active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: active?.id ?? buildings.first.id,
          icon: const Icon(Icons.apartment, size: 18),
          items: [
            for (final b in buildings)
              DropdownMenuItem(
                value: b.id,
                child: Text('${b.code} — ${b.name}'),
              ),
          ],
          onChanged: (id) {
            if (id == null) return;
            final chosen = buildings.firstWhere((b) => b.id == id);
            context.read<BuildingContextCubit>().selectBuilding(chosen);
          },
        ),
      ),
    );
  }
}

class _SidebarNav extends StatelessWidget {
  const _SidebarNav({
    required this.items,
    required this.activeRouteName,
    this.closeDrawerOnTap = false,
  });

  final List<_NavItem> items;
  final String activeRouteName;
  final bool closeDrawerOnTap;

  @override
  Widget build(BuildContext context) {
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
            _SidebarTile(
              item: item,
              selected: item.routeName == activeRouteName,
              onTap: () {
                if (closeDrawerOnTap) Navigator.of(context).pop();
                if (item.routeName != activeRouteName) {
                  context.router.replaceAll([item.route]);
                }
              },
            ),
        ],
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: ListTile(
        selected: selected,
        selectedTileColor: AppColors.primarySoft,
        leading: Icon(
          item.icon,
          color: selected ? AppColors.primaryDark : AppColors.textSecondary,
        ),
        title: Text(
          item.label,
          style: TextStyle(
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? AppColors.primaryDark : AppColors.textPrimary,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        onTap: onTap,
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.routeName,
    required this.route,
    required this.icon,
    required this.label,
  });

  final String routeName;
  final PageRouteInfo route;
  final IconData icon;
  final String label;
}
