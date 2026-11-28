import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../shared/presentation/widgets/app_button.dart';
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
    return Scaffold(
      body: Center(
        child: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state.status == AuthStatus.authenticated) {
              context.router.replaceAll([const DashboardHomeRoute()]);
            }
          },
          builder: (context, state) {
            if (widget.error != null || state.status == AuthStatus.failure) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    state.errorMessage ??
                        'Autentikasi dibatalkan: ${widget.error ?? 'tidak diketahui'}',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton(
                    label: 'Kembali ke Halaman Login',
                    onPressed: () =>
                        context.router.replaceAll([const LoginRoute()]),
                  ),
                ],
              );
            }
            return const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: AppSpacing.md),
                Text('Memverifikasi sesi Keycloak...'),
              ],
            );
          },
        ),
      ),
    );
  }
}
