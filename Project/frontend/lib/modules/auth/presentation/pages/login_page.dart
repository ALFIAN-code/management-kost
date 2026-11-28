import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/kost_palette.dart';
import '../../../../core/theme/ui_preferences.dart';
import '../../../shared/presentation/widgets/app_button.dart';
import '../../../shared/presentation/widgets/kost_logo.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

@RoutePage()
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final prefs = UiPreferences.instance;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 820;

    return ListenableBuilder(
      listenable: prefs,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: p.canvas,
          body: Stack(
            children: [
              // Subtle top-right theme toggle
              Positioned(
                top: 24,
                right: 24,
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: prefs.toggleTheme,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: p.border),
                      boxShadow: [
                        BoxShadow(
                          color: p.cardShadowColor,
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          prefs.isDarkMode
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          size: 16,
                          color: p.amber,
                        ),
                        const SizedBox(width: 7),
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
                ),
              ),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: isWide ? 920 : 460),
                    child: Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: p.border),
                        boxShadow: [
                          BoxShadow(
                            color: p.cardShadowHoverColor,
                            blurRadius: 40,
                            offset: const Offset(0, 18),
                          ),
                        ],
                      ),
                      child: isWide
                          ? IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Expanded(
                                    flex: 11,
                                    child: _ObsidianShowcasePanel(),
                                  ),
                                  Expanded(flex: 10, child: _LoginFormPanel()),
                                ],
                              ),
                            )
                          : _LoginFormPanel(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ObsidianShowcasePanel extends StatelessWidget {
  const _ObsidianShowcasePanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF111113),
        gradient: RadialGradient(
          center: Alignment(0.85, -0.8),
          radius: 1.2,
          colors: [Color(0xFF282015), Color(0xFF111113)],
        ),
      ),
      padding: const EdgeInsets.all(36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(radius: 3.5, backgroundColor: Color(0xFFF5A623)),
                SizedBox(width: 8),
                Text(
                  'Modular Kost OS · Keycloak OIDC',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFF4F4F5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kelola rumah kost multi-gedung dalam satu alur yang tenang.',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                  letterSpacing: -0.6,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 14),
              Text(
                'Pantau okupansi real-time, kontrak sewa anti-bentrok, dan hak akses staf per gedung dengan satu autentikasi terpusat.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.55,
                  color: Color(0xFFA1A1AA),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const Column(
            children: [
              _ShowcasePoint(
                icon: Icons.apartment_rounded,
                title: 'Isolasi Multi-Gedung',
                desc: 'Row-level scoping per gedung dari satu akun pemilik.',
              ),
              SizedBox(height: 12),
              _ShowcasePoint(
                icon: Icons.tune_rounded,
                title: 'Kebijakan & Modul Plug-and-Play',
                desc: 'Sesuaikan DP, durasi min., dan saklar modul per gedung.',
              ),
              SizedBox(height: 12),
              _ShowcasePoint(
                icon: Icons.verified_user_outlined,
                title: 'Dynamic RBAC & Keamanan PKCE',
                desc: 'OAuth 2.0 Authorization Code + PKCE S256 via Keycloak.',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ShowcasePoint extends StatelessWidget {
  const _ShowcasePoint({
    required this.icon,
    required this.title,
    required this.desc,
  });

  final IconData icon;
  final String title;
  final String desc;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: const Color(0xFFF5A623).withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 17, color: const Color(0xFFF5A623)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFFA1A1AA),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LoginFormPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 44),
      child: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.status == AuthStatus.authenticated &&
              Router.maybeOf(context) != null) {
            context.router.replaceAll([const DashboardHomeRoute()]);
          }
        },
        builder: (context, state) {
          if (state.status == AuthStatus.authenticated) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted && Router.maybeOf(context) != null) {
                context.router.replaceAll([const DashboardHomeRoute()]);
              }
            });
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: KostLogo(showWordmark: true, size: 36),
              ),
              const SizedBox(height: 28),
              Text(
                'Sistem Manajemen Kost',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Masuk menggunakan akun terpusat Keycloak SSO untuk mengakses dasbor Pemilik, Pengelola, atau Portal Penghuni.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: p.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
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
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: p.pillRoseFg,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              AppButton(
                label: 'Masuk dengan Keycloak SSO',
                icon: Icons.login_rounded,
                isLoading: state.status == AuthStatus.loading,
                onPressed: () =>
                    context.read<AuthBloc>().add(const AuthLoginRequested()),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.surfaceSubtle,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline_rounded, size: 16, color: p.amber),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Autentikasi terenkripsi OAuth 2.0 + PKCE S256 melalui portal Keycloak KostFlow.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: p.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
