import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/dio_error_parser.dart';
import '../../domain/usecases/update_profile_usecase.dart';

class ProfileState extends Equatable {
  const ProfileState({
    this.isSaving = false,
    this.errorMessage,
    this.successMessage,
  });

  final bool isSaving;
  final String? errorMessage;
  final String? successMessage;

  @override
  List<Object?> get props => [isSaving, errorMessage, successMessage];
}

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._updateProfile) : super(const ProfileState());

  final UpdateProfileUseCase _updateProfile;

  Future<bool> save(Map<String, dynamic> payload) async {
    emit(const ProfileState(isSaving: true));
    try {
      await _updateProfile(payload);
      emit(
        const ProfileState(
          successMessage: 'Profil biodata berhasil diperbarui',
        ),
      );
      return true;
    } catch (err) {
      emit(ProfileState(errorMessage: extractServerErrorMessage(err)));
      return false;
    }
  }
}
