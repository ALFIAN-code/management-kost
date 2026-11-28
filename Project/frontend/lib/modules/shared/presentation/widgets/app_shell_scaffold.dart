import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/kost_palette.dart';
import '../../../../core/theme/ui_preferences.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../building/domain/entities/building.dart';
import '../../../building/presentation/cubit/building_context_cubit.dart';
import 'app_button.dart';
import 'kost_logo.dart';

class KostShellScope extends InheritedWidget {
  const KostShellScope({super.key, required super.child});

  static bool isInsideLayout(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<KostShellScope>() != null;
  }

  @override
  bool updateShouldNotify(KostShellScope oldWidget) => false;
}

String resolveKostSidebarRouteName(String topRouteName) {
  if (topRouteName == RoomDetailRoute.name ||
      topRouteName == RoomFormRoute.name ||
      topRouteName == RoomEditRoute.name) {
    return RoomsRoute.name;
  }
  return topRouteName;
}

List<KostNavCategory> buildKostNavCategories(AuthUser user) {
  final mainItems = <KostNavItem>[
    KostNavItem(
      routeName: DashboardHomeRoute.name,
      route: const DashboardHomeRoute(),
      icon: Icons.grid_view_rounded,
      label: 'Pantau Hunian',
    ),
    KostNavItem(
      routeName: RoomsRoute.name,
      route: const RoomsRoute(),
      icon: Icons.meeting_room_outlined,
      label: 'Kamar',
    ),
    KostNavItem(
      routeName: OccupanciesRoute.name,
      route: const OccupanciesRoute(),
      icon: Icons.assignment_turned_in_outlined,
      label: 'Kontrak Sewa',
    ),
  ];

  final settingsItems = <KostNavItem>[
    if (user.isOwner || user.hasPermission('building:read'))
      KostNavItem(
        routeName: BuildingsRoute.name,
        route: const BuildingsRoute(),
        icon: Icons.apartment_rounded,
        label: 'Gedung & Kebijakan',
      ),
    if (user.isOwner ||
        user.hasPermission('rbac:read') ||
        user.hasPermission('staff:manage'))
      KostNavItem(
        routeName: RbacRoute.name,
        route: const RbacRoute(),
        icon: Icons.verified_user_outlined,
        label: 'Peran & Staf',
      ),
  ];

  final accountItems = <KostNavItem>[
    KostNavItem(
      routeName: ProfileRoute.name,
      route: const ProfileRoute(),
      icon: Icons.person_outline_rounded,
      label: 'Profil Saya',
    ),
  ];

  return [
    KostNavCategory(label: 'UTAMA', items: mainItems),
    if (settingsItems.isNotEmpty)
      KostNavCategory(label: 'PENGATURAN', items: settingsItems),
    KostNavCategory(label: 'AKUN', items: accountItems),
  ];
}

String kostBookingPolicyLabel(String code) {
  return switch (code) {
    'ADMIN_ASSIGN_ONLY' => 'Khusus Alokasi Pengelola',
    'SELF_SERVICE_INSTANT' => 'Otomatis (Instan)',
    'SELF_SERVICE_APPROVAL' => 'Butuh Persetujuan Staf',
    _ => code,
  };
}

class AppShellScaffold extends StatelessWidget {
  const AppShellScaffold({
    super.key,
    required this.title,
    required this.activeRouteName,
    required this.body,
    this.headerFilters,
    this.headerActions,
    this.onBack,
    this.backTooltip = 'Kembali',
  });

  final String title;
  final String activeRouteName;
  final Widget body;
  final Widget? headerFilters;
  final Widget? headerActions;
  final VoidCallback? onBack;
  final String backTooltip;

  @override
  Widget build(BuildContext context) {
    final insideLayout = KostShellScope.isInsideLayout(context);
    final isWide = MediaQuery.sizeOf(context).width >= 960;

    if (insideLayout) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PageHeaderSection(
            title: title,
            isWide: isWide,
            headerFilters: headerFilters,
            headerActions: headerActions,
            onBack: onBack,
            backTooltip: backTooltip,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isWide ? 32 : 20,
                8,
                isWide ? 32 : 20,
                40,
              ),
              child: body,
            ),
          ),
        ],
      );
    }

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

    final p = context.kost;
    final prefs = UiPreferences.instance;
    final categories = buildKostNavCategories(user);

    return ListenableBuilder(
      listenable: prefs,
      builder: (context, _) {
        final expanded = prefs.sidebarExpanded;

        return Scaffold(
          backgroundColor: p.canvas,
          appBar: isWide
              ? null
              : AppBar(
                  backgroundColor: p.surface,
                  surfaceTintColor: Colors.transparent,
                  elevation: 0,
                  title: Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: p.textPrimary,
                    ),
                  ),
                  actions: [
                    IconButton(
                      tooltip: prefs.isDarkMode ? 'Mode Terang' : 'Mode Gelap',
                      icon: Icon(
                        prefs.isDarkMode
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        color: p.textPrimary,
                      ),
                      onPressed: prefs.toggleTheme,
                    ),
                    IconButton(
                      tooltip: 'Keluar',
                      icon: Icon(Icons.logout_rounded, color: p.textPrimary),
                      onPressed: () => context.read<AuthBloc>().add(
                        const AuthLogoutRequested(),
                      ),
                    ),
                  ],
                ),
          drawer: isWide
              ? null
              : Drawer(
                  backgroundColor: p.surface,
                  child: KostSidebarPanel(
                    categories: categories,
                    activeRouteName: activeRouteName,
                    expanded: true,
                    closeDrawerOnTap: true,
                    showCollapseToggle: false,
                    onToggleExpand: () {},
                  ),
                ),
          body: Row(
            children: [
              if (isWide)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: expanded ? 256 : 76,
                  decoration: BoxDecoration(
                    color: p.surface,
                    border: Border(right: BorderSide(color: p.border)),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final showLabels = constraints.maxWidth >= 190;
                      return KostSidebarPanel(
                        categories: categories,
                        activeRouteName: activeRouteName,
                        expanded: showLabels,
                        showCollapseToggle: true,
                        onToggleExpand: prefs.toggleSidebar,
                      );
                    },
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _StandaloneEditorialHeader(
                      title: title,
                      user: user,
                      isWide: isWide,
                      headerFilters: headerFilters,
                      headerActions: headerActions,
                      onBack: onBack,
                      backTooltip: backTooltip,
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          isWide ? 32 : 20,
                          8,
                          isWide ? 32 : 20,
                          40,
                        ),
                        child: body,
                      ),
                    ),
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

class _HeaderBackButton extends StatelessWidget {
  const _HeaderBackButton({required this.onPressed, required this.tooltip});

  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: p.surface,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: p.border),
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              size: 19,
              color: p.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _PageHeaderSection extends StatelessWidget {
  const _PageHeaderSection({
    required this.title,
    required this.isWide,
    this.headerFilters,
    this.headerActions,
    this.onBack,
    this.backTooltip = 'Kembali',
  });

  final String title;
  final bool isWide;
  final Widget? headerFilters;
  final Widget? headerActions;
  final VoidCallback? onBack;
  final String backTooltip;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        isWide ? 32 : 20,
        isWide ? 10 : 8,
        isWide ? 32 : 20,
        12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onBack != null) ...[
                    _HeaderBackButton(onPressed: onBack!, tooltip: backTooltip),
                    const SizedBox(width: 12),
                  ],
                  Flexible(
                    child: Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isWide ? 25 : 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                        height: 1.15,
                        color: p.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              ?headerActions,
            ],
          ),
          if (headerFilters != null) ...[
            const SizedBox(height: 14),
            headerFilters!,
          ],
        ],
      ),
    );
  }
}

class _StandaloneEditorialHeader extends StatelessWidget {
  const _StandaloneEditorialHeader({
    required this.title,
    required this.user,
    required this.isWide,
    this.headerFilters,
    this.headerActions,
    this.onBack,
    this.backTooltip = 'Kembali',
  });

  final String title;
  final AuthUser user;
  final bool isWide;
  final Widget? headerFilters;
  final Widget? headerActions;
  final VoidCallback? onBack;
  final String backTooltip;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final bState = context.watch<BuildingContextCubit>().state;
    final active = bState.activeBuilding;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isWide ? 32 : 20,
        isWide ? 24 : 16,
        isWide ? 32 : 20,
        12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onBack != null) ...[
                    _HeaderBackButton(onPressed: onBack!, tooltip: backTooltip),
                    const SizedBox(width: 12),
                  ],
                  if (isWide)
                    Flexible(
                      child: Text(
                        title,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                          height: 1.1,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                  if (active != null) ...[
                    if (isWide) const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: p.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: p.amber,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Scope: ${active.code}',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: p.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  ?headerActions,
                  if (bState.buildings.isNotEmpty)
                    KostBuildingSwitcherPill(
                      buildings: bState.buildings,
                      active: active,
                    ),
                  if (isWide)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: p.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 11,
                            backgroundColor: p.navActiveBg,
                            child: Text(
                              user.name.isNotEmpty
                                  ? user.name[0].toUpperCase()
                                  : 'U',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: p.navActiveFg,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${user.name} (${user.primaryRoleLabel})',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: p.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (isWide)
                    AppButton(
                      label: 'Keluar',
                      icon: Icons.logout_rounded,
                      variant: AppButtonVariant.secondary,
                      onPressed: () => context.read<AuthBloc>().add(
                        const AuthLogoutRequested(),
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (headerFilters != null) ...[
            const SizedBox(height: 16),
            headerFilters!,
          ],
        ],
      ),
    );
  }
}

class KostBuildingSwitcherPill extends StatelessWidget {
  const KostBuildingSwitcherPill({
    super.key,
    required this.buildings,
    this.active,
  });

  final List<BuildingEntity> buildings;
  final BuildingEntity? active;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: p.border),
        boxShadow: [
          BoxShadow(
            color: p.cardShadowColor,
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.location_on_outlined, size: 16, color: p.amber),
          const SizedBox(width: 8),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: active?.id ?? buildings.first.id,
              isDense: true,
              dropdownColor: p.surface,
              borderRadius: BorderRadius.circular(16),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: p.textPrimary,
              ),
              icon: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: p.textSecondary,
                ),
              ),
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
        ],
      ),
    );
  }
}

class KostSidebarPanel extends StatelessWidget {
  const KostSidebarPanel({
    super.key,
    required this.categories,
    required this.activeRouteName,
    required this.expanded,
    required this.showCollapseToggle,
    required this.onToggleExpand,
    this.closeDrawerOnTap = false,
    this.onNavigate,
  });

  final List<KostNavCategory> categories;
  final String activeRouteName;
  final bool expanded;
  final bool showCollapseToggle;
  final VoidCallback onToggleExpand;
  final bool closeDrawerOnTap;
  final ValueChanged<KostNavItem>? onNavigate;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final prefs = UiPreferences.instance;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              expanded ? 16 : 12,
              18,
              expanded ? 14 : 12,
              12,
            ),
            child: Row(
              mainAxisAlignment: expanded
                  ? MainAxisAlignment.spaceBetween
                  : MainAxisAlignment.center,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    if (closeDrawerOnTap) Navigator.of(context).pop();
                    if (Router.maybeOf(context) != null) {
                      if (onNavigate != null) {
                        onNavigate!(
                          KostNavItem(
                            routeName: DashboardHomeRoute.name,
                            route: const DashboardHomeRoute(),
                            icon: Icons.grid_view_rounded,
                            label: 'Pantau Hunian',
                          ),
                        );
                      } else {
                        context.router.replaceAll([const DashboardHomeRoute()]);
                      }
                    }
                  },
                  child: KostLogo(showWordmark: expanded, size: 32),
                ),
                if (showCollapseToggle && expanded)
                  _CollapseButton(expanded: true, onTap: onToggleExpand),
              ],
            ),
          ),
          if (showCollapseToggle && !expanded)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _CollapseButton(expanded: false, onTap: onToggleExpand),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                for (var idx = 0; idx < categories.length; idx++) ...[
                  if (expanded)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        10,
                        idx == 0 ? 4 : 14,
                        10,
                        6,
                      ),
                      child: Text(
                        categories[idx].label,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.9,
                          color: p.textMuted,
                        ),
                      ),
                    )
                  else if (idx > 0)
                    Container(
                      width: 24,
                      height: 1,
                      margin: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 14,
                      ),
                      color: p.borderStrong,
                    ),
                  for (final item in categories[idx].items)
                    _SidebarNavButton(
                      item: item,
                      expanded: expanded,
                      selected: item.routeName == activeRouteName,
                      onTap: () {
                        if (closeDrawerOnTap) Navigator.of(context).pop();
                        if (onNavigate != null) {
                          onNavigate!(item);
                        } else if (item.routeName != activeRouteName &&
                            Router.maybeOf(context) != null) {
                          context.router.replaceAll([item.route]);
                        }
                      },
                    ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: p.border)),
            ),
            child: _SidebarActionTile(
              icon: prefs.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              label: prefs.isDarkMode ? 'Mode Terang' : 'Mode Gelap',
              expanded: expanded,
              onTap: prefs.toggleTheme,
            ),
          ),
        ],
      ),
    );
  }
}

class _CollapseButton extends StatelessWidget {
  const _CollapseButton({required this.expanded, required this.onTap});

  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return Tooltip(
      message: expanded ? 'Ciutkan Sidebar' : 'Perluas Sidebar',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: p.surfaceSubtle,
            shape: BoxShape.circle,
            border: Border.all(color: p.border),
          ),
          child: Icon(
            expanded ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
            size: 16,
            color: p.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _SidebarNavButton extends StatelessWidget {
  const _SidebarNavButton({
    required this.item,
    required this.expanded,
    required this.selected,
    required this.onTap,
  });

  final KostNavItem item;
  final bool expanded;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final button = Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 42,
            padding: EdgeInsets.symmetric(horizontal: expanded ? 12 : 0),
            decoration: BoxDecoration(
              color: selected ? p.navActiveBg : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: expanded
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: [
                Icon(
                  item.icon,
                  size: 19,
                  color: selected ? p.navActiveFg : p.textSecondary,
                ),
                if (expanded) ...[
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      item.label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: selected ? p.navActiveFg : p.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    if (expanded) return button;
    return Tooltip(message: item.label, child: button);
  }
}

class _SidebarActionTile extends StatelessWidget {
  const _SidebarActionTile({
    required this.icon,
    required this.label,
    required this.expanded,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final tile = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 42,
        padding: EdgeInsets.symmetric(horizontal: expanded ? 12 : 0),
        decoration: BoxDecoration(
          color: p.surfaceSubtle,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.border),
        ),
        child: Row(
          mainAxisAlignment: expanded
              ? MainAxisAlignment.start
              : MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: p.textSecondary),
            if (expanded) ...[
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: p.textPrimary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    if (expanded) return tile;
    return Tooltip(message: label, child: tile);
  }
}

class KostNavCategory {
  const KostNavCategory({required this.label, required this.items});

  final String label;
  final List<KostNavItem> items;
}

class KostNavItem {
  const KostNavItem({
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
