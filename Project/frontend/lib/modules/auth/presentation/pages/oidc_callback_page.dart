import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/kost_palette.dart';
import '../../../shared/presentation/widgets/app_button.dart';
import '../../../shared/presentation/widgets/kost_logo.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

@RoutePage()
class OidcCallbackPage extends StatefulWidget {
  const OidcCallbackPage({
    super.key,
    @QueryParam('code') this.code,
    @QueryParam('error') this.error,
  });

  final String? code;
  final String? error;

  @override
  State<OidcCallbackPage> createState() => _OidcCallbackPageState();
}

class _OidcCallbackPageState extends State<OidcCallbackPage> {
  @override
  void initState() {
    super.initState();
    final authCode = widget.code ?? Uri.base.queryParameters['code'];
    if (authCode != null && authCode.isNotEmpty) {
      context.read<AuthBloc>().add(AuthCallbackReceived(authCode));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return Scaffold(
      backgroundColor: p.canvas,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: p.border),
              boxShadow: [
                BoxShadow(
                  color: p.cardShadowHoverColor,
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: BlocConsumer<AuthBloc, AuthState>(
              listener: (context, state) {
                if (state.status == AuthStatus.authenticated) {
                  context.router.replaceAll([const DashboardHomeRoute()]);
                }
              },
              builder: (context, state) {
                if (widget.error != null ||
                    state.status == AuthStatus.failure) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const KostLogo(showWordmark: false, size: 42),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: p.pillRoseBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          state.errorMessage ??
                              'Autentikasi dibatalkan: ${widget.error ?? 'tidak diketahui'}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: p.pillRoseFg,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      AppButton(
                        label: 'Kembali ke Halaman Login',
                        onPressed: () =>
                            context.router.replaceAll([const LoginRoute()]),
                      ),
                    ],
                  );
                }

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const KostLogo(showWordmark: false, size: 42),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: p.amber,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Memverifikasi sesi KostFlow...',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Menghubungkan token PKCE Keycloak',
                      style: TextStyle(fontSize: 12, color: p.textSecondary),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
