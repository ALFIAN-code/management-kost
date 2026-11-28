import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../shared/presentation/widgets/app_button.dart';
import '../../../shared/presentation/widgets/app_shell_scaffold.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../cubit/profile_cubit.dart';

@RoutePage()
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileCubit _cubit;
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _nikCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _emgNameCtrl = TextEditingController();
  final _emgPhoneCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cubit = sl<ProfileCubit>();
    final user = context.read<AuthBloc>().state.user;
    if (user != null) {
      _nameCtrl.text = user.name;
      _phoneCtrl.text = user.phone ?? '';
      _nikCtrl.text = user.profile?.nikKtp ?? '';
      _addressCtrl.text = user.profile?.address ?? '';
      _emgNameCtrl.text = user.profile?.emergencyContactName ?? '';
      _emgPhoneCtrl.text = user.profile?.emergencyContactPhone ?? '';
    }
  }

  @override
  void dispose() {
    _cubit.close();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _nikCtrl.dispose();
    _addressCtrl.dispose();
    _emgNameCtrl.dispose();
    _emgPhoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: AppShellScaffold(
        title: 'Profil & Biodata Saya',
        activeRouteName: ProfileRoute.name,
        body: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: BlocBuilder<ProfileCubit, ProfileState>(
                builder: (context, state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nama Lengkap',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _phoneCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nomor HP / WhatsApp',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _nikCtrl,
                        decoration: const InputDecoration(labelText: 'NIK KTP'),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _addressCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Alamat Asal',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _emgNameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nama Kontak Darurat',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _emgPhoneCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Telepon Kontak Darurat',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (state.errorMessage != null)
                        Text(
                          state.errorMessage!,
                          style: const TextStyle(color: AppColors.danger),
                        ),
                      if (state.successMessage != null)
                        Text(
                          state.successMessage!,
                          style: const TextStyle(color: AppColors.success),
                        ),
                      const SizedBox(height: AppSpacing.sm),
                      AppButton(
                        label: 'Simpan Profil',
                        icon: Icons.save_outlined,
                        isLoading: state.isSaving,
                        onPressed: () async {
                          final ok = await _cubit.save({
                            'name': _nameCtrl.text.trim(),
                            'phone': _phoneCtrl.text.trim(),
                            'nikKtp': _nikCtrl.text.trim(),
                            'address': _addressCtrl.text.trim(),
                            'emergencyContactName': _emgNameCtrl.text.trim(),
                            'emergencyContactPhone': _emgPhoneCtrl.text.trim(),
                          });
                          if (ok && context.mounted) {
                            context.read<AuthBloc>().add(
                              const AuthSessionChecked(),
                            );
                          }
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
