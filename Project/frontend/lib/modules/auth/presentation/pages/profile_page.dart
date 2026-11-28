import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/kost_palette.dart';
import '../../../shared/presentation/widgets/app_button.dart';
import '../../../shared/presentation/widgets/app_shell_scaffold.dart';
import '../../../shared/presentation/widgets/kost_board_card.dart';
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
    final p = context.kost;
    final user = context.watch<AuthBloc>().state.user;
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return BlocProvider.value(
      value: _cubit,
      child: AppShellScaffold(
        title: 'Profil & Biodata Saya',
        activeRouteName: ProfileRoute.name,
        body: BlocConsumer<ProfileCubit, ProfileState>(
          listener: (context, state) {
            if (state.successMessage != null) {
              KostToast.show(
                context,
                title: 'Profil Disimpan',
                subtitle: 'Biodata akun Anda berhasil diperbarui.',
                tone: KostToastTone.green,
              );
            }
          },
          builder: (context, state) {
            final identityCard = KostBoardCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: p.amber,
                        child: Text(
                          (user?.name.isNotEmpty ?? false)
                              ? user!.name[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF111113),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.name ?? '-',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: p.textPrimary,
                              ),
                            ),
                            Text(
                              user?.email ?? '-',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Divider(color: p.border),
                  ),
                  Text(
                    'Peran & Akses',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: p.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: p.pillAmberBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          user?.primaryRoleLabel ?? 'Pengguna',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: p.pillAmberFg,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: p.pillBlueBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          user?.isOwner == true
                              ? 'Pemilik (Semua Gedung)'
                              : '${user?.accessibleBuildingIds.length ?? 0} Gedung',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: p.pillBlueFg,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );

            final formCard = KostBoardCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Biodata & Kontak Darurat',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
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
                    decoration: const InputDecoration(labelText: 'Alamat Asal'),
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
                  const SizedBox(height: 16),
                  if (state.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        state.errorMessage!,
                        style: TextStyle(color: p.pillRoseFg),
                      ),
                    ),
                  if (state.successMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        state.successMessage!,
                        style: TextStyle(color: p.pillGreenFg),
                      ),
                    ),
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
              ),
            );

            return ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 4, child: identityCard),
                        const SizedBox(width: 20),
                        Expanded(flex: 6, child: formCard),
                      ],
                    )
                  : Column(
                      children: [
                        identityCard,
                        const SizedBox(height: 16),
                        formCard,
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }
}
