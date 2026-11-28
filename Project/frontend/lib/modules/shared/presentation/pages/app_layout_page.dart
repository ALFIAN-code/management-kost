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
import '../../../building/presentation/cubit/building_context_cubit.dart';
import '../widgets/app_shell_scaffold.dart';
import '../widgets/kost_logo.dart';

@RoutePage()
class AppLayoutPage extends StatelessWidget {
  const AppLayoutPage({super.key});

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

    final p = context.kost;
    final prefs = UiPreferences.instance;
    final isWide = MediaQuery.sizeOf(context).width >= 960;
    final categories = buildKostNavCategories(user);

    final topRouteName = Router.maybeOf(context) != null
        ? context.watchRouter.topRoute.name
        : DashboardHomeRoute.name;
    final activeNavRoute = resolveKostSidebarRouteName(topRouteName);

    void onNavigate(KostNavItem item) {
      if (Router.maybeOf(context) == null) return;
      if (topRouteName == item.routeName) return;
      context.router.navigate(item.route);
    }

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
                  title: const KostLogo(showWordmark: true, size: 28),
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
                    activeRouteName: activeNavRoute,
                    expanded: true,
                    closeDrawerOnTap: true,
                    showCollapseToggle: false,
                    onToggleExpand: () {},
                    onNavigate: onNavigate,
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
                        activeRouteName: activeNavRoute,
                        expanded: showLabels,
                        showCollapseToggle: true,
                        onToggleExpand: prefs.toggleSidebar,
                        onNavigate: onNavigate,
                      );
                    },
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    KostGlobalTopbar(user: user, isWide: isWide),
                    Expanded(child: KostShellScope(child: const AutoRouter())),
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

class KostGlobalTopbar extends StatelessWidget {
  const KostGlobalTopbar({super.key, required this.user, required this.isWide});

  final AuthUser user;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final bState = context.watch<BuildingContextCubit>().state;
    final active = bState.activeBuilding;

    if (!isWide && bState.buildings.isEmpty && active == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isWide ? 32 : 20,
        isWide ? 18 : 10,
        isWide ? 32 : 20,
        6,
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          if (active != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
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
            )
          else
            const SizedBox.shrink(),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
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
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () =>
                      context.read<AuthBloc>().add(const AuthLogoutRequested()),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: p.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.logout_rounded,
                          size: 16,
                          color: p.textPrimary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Keluar',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
