import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/kost_palette.dart';
import '../../../../core/theme/ui_preferences.dart';
import '../../../shared/presentation/widgets/app_button.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

@RoutePage()
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  static const Color _heroAmber = Color(0xFFF0A94A);
  static const Color _heroInk = Color(0xFF141416);
  static const Color _heroCream = Color(0xFFFFF8EE);

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final prefs = UiPreferences.instance;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 860;

    return ListenableBuilder(
      listenable: prefs,
      builder: (context, _) {
        return BlocListener<AuthBloc, AuthState>(
          listenWhen: (prev, curr) => prev.status != curr.status,
          listener: (context, state) {
            if (state.status == AuthStatus.authenticated &&
                Router.maybeOf(context) != null) {
              context.router.replaceAll([const AppLayoutRoute()]);
            }
          },
          child: Scaffold(
            backgroundColor: p.canvas,
            body: SafeArea(
              child: isDesktop
                  ? _buildDesktopLayout(context, width, prefs)
                  : _buildMobileLayout(context, prefs),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDesktopLayout(
    BuildContext context,
    double width,
    UiPreferences prefs,
  ) {
    final headlineSize = width >= 1120 ? 40.0 : 32.0;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _AmberHeroPanel(
              headlineSize: headlineSize,
              illustrationScale: width >= 1120 ? 1.0 : 0.84,
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned(
                  top: 4,
                  right: 4,
                  child: _ThemeTogglePill(prefs: prefs),
                ),
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 48,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 410),
                      child: _SsoWelcomeCard(padding: const EdgeInsets.all(32)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, UiPreferences prefs) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _AmberHeroBannerMobile(
                onToggleTheme: prefs.toggleTheme,
                isDarkMode: prefs.isDarkMode,
              ),
              const SizedBox(height: 16),
              const _SsoWelcomeCard(padding: EdgeInsets.all(24)),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _AmberHeroPanel extends StatelessWidget {
  const _AmberHeroPanel({
    required this.headlineSize,
    required this.illustrationScale,
  });

  final double headlineSize;
  final double illustrationScale;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(38, 34, 38, 38),
      decoration: BoxDecoration(
        color: LoginPage._heroAmber,
        borderRadius: BorderRadius.circular(28),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isTightHeight = constraints.maxHeight < 540;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'KostFlow',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: LoginPage._heroInk,
                ),
              ),
              if (isTightHeight)
                const SizedBox(height: 20)
              else
                const Spacer(flex: 2),
              Text(
                'Urus kost jadi ringkas,\nuntuk pemilik dan\npenghuni.',
                style: TextStyle(
                  fontSize: headlineSize,
                  fontWeight: FontWeight.w800,
                  height: 1.12,
                  letterSpacing: -1.2,
                  color: LoginPage._heroInk,
                ),
              ),
              if (isTightHeight)
                const SizedBox(height: 20)
              else
                const Spacer(flex: 3),
              Padding(
                padding: const EdgeInsets.only(left: 20),
                child: _KostBuildingsIllustration(scale: illustrationScale),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AmberHeroBannerMobile extends StatelessWidget {
  const _AmberHeroBannerMobile({
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
      decoration: BoxDecoration(
        color: LoginPage._heroAmber,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'KostFlow',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: LoginPage._heroInk,
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: onToggleTheme,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Icon(
                    isDarkMode
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    size: 16,
                    color: LoginPage._heroInk,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Urus kost jadi ringkas,\nuntuk pemilik dan\npenghuni.',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              height: 1.15,
              letterSpacing: -0.7,
              color: LoginPage._heroInk,
            ),
          ),
          const SizedBox(height: 18),
          const _KostBuildingsIllustration(scale: 0.62),
        ],
      ),
    );
  }
}

class _KostBuildingsIllustration extends StatelessWidget {
  const _KostBuildingsIllustration({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Left taller cream building
        Container(
          width: 112 * s,
          height: 146 * s,
          padding: EdgeInsets.fromLTRB(16 * s, 18 * s, 16 * s, 0),
          decoration: BoxDecoration(
            color: LoginPage._heroCream,
            borderRadius: BorderRadius.circular(18 * s),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  _windowRow(s, LoginPage._heroAmber, gap: 14 * s),
                  SizedBox(height: 12 * s),
                  _windowRow(s, LoginPage._heroAmber, gap: 14 * s),
                ],
              ),
              Container(
                width: 30 * s,
                height: 40 * s,
                decoration: BoxDecoration(
                  color: LoginPage._heroInk,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(8 * s),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 14 * s),
        // Right wider obsidian building
        Container(
          width: 132 * s,
          height: 112 * s,
          padding: EdgeInsets.fromLTRB(18 * s, 18 * s, 18 * s, 0),
          decoration: BoxDecoration(
            color: LoginPage._heroInk,
            borderRadius: BorderRadius.circular(18 * s),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _windowRow(s, LoginPage._heroAmber, gap: 16 * s),
              Container(
                width: 32 * s,
                height: 36 * s,
                decoration: BoxDecoration(
                  color: LoginPage._heroAmber,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(8 * s),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _windowRow(double s, Color color, {required double gap}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _windowTile(s, color),
        SizedBox(width: gap),
        _windowTile(s, color),
      ],
    );
  }

  Widget _windowTile(double s, Color color) {
    return Container(
      width: 30 * s,
      height: 22 * s,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6 * s),
      ),
    );
  }
}

class _SsoWelcomeCard extends StatelessWidget {
  const _SsoWelcomeCard({required this.padding});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.border),
        boxShadow: [
          BoxShadow(
            color: p.cardShadowColor,
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state.status == AuthStatus.authenticated) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted && Router.maybeOf(context) != null) {
                context.router.replaceAll([const AppLayoutRoute()]);
              }
            });
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Selamat datang',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Masuk untuk mengelola kost atau melihat sewa Anda.',
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: p.textSecondary,
                ),
              ),
              const SizedBox(height: 22),
              if (state.errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.pillRoseBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    state.errorMessage!,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: p.pillRoseFg,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              SizedBox(
                height: 48,
                child: AppButton(
                  label: 'Masuk dengan SSO',
                  icon: Icons.lock_outline_rounded,
                  isLoading: state.status == AuthStatus.loading,
                  onPressed: () {
                    context.read<AuthBloc>().add(const AuthLoginRequested());
                  },
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Anda akan diarahkan ke halaman login aman (Keycloak), lalu kembali ke sini sesuai peran akun Anda.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.45,
                  color: p.textMuted,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ThemeTogglePill extends StatelessWidget {
  const _ThemeTogglePill({required this.prefs});

  final UiPreferences prefs;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: prefs.toggleTheme,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: p.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              prefs.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              size: 16,
              color: p.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              prefs.isDarkMode ? 'Mode Terang' : 'Mode Gelap',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: p.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
