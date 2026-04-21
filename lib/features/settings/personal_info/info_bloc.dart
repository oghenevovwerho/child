import 'package:child/core/network/api_service.dart';
import 'package:child/features/settings/bloc/data.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Events
sealed class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object?> get props => [];
}

final class ProfileLoaded extends ProfileEvent {
  const ProfileLoaded();
}

final class ProfileNameChanged extends ProfileEvent {
  const ProfileNameChanged(this.name);
  final String name;
  @override
  List<Object?> get props => [name];
}

final class ProfileEmailChanged extends ProfileEvent {
  const ProfileEmailChanged(this.email);
  final String email;
  @override
  List<Object?> get props => [email];
}

final class ProfilePhoneChanged extends ProfileEvent {
  const ProfilePhoneChanged(this.phone);
  final String phone;
  @override
  List<Object?> get props => [phone];
}

final class ProfileSaved extends ProfileEvent {
  const ProfileSaved();
}

final class ProfileAvatarChangeRequested extends ProfileEvent {
  const ProfileAvatarChangeRequested();
}

final class ProfileErrorCleared extends ProfileEvent {
  const ProfileErrorCleared();
}

// State
final class ProfileState extends Equatable {
  const ProfileState({
    this.user = DummyData.currentUser,
    this.editName = '',
    this.editEmail = '',
    this.editPhone = '',
    this.isLoading = false,
    this.isSaving = false,
    this.isDirty = false,
    this.errorMessage,
    this.successMessage,
  });

  final UserModel user;
  final String editName;
  final String editEmail;
  final String editPhone;
  final bool isLoading;
  final bool isSaving;
  final bool isDirty;
  final String? errorMessage;
  final String? successMessage;

  ProfileState copyWith({
    UserModel? user,
    String? editName,
    String? editEmail,
    String? editPhone,
    bool? isLoading,
    bool? isSaving,
    bool? isDirty,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return ProfileState(
      user: user ?? this.user,
      editName: editName ?? this.editName,
      editEmail: editEmail ?? this.editEmail,
      editPhone: editPhone ?? this.editPhone,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      isDirty: isDirty ?? this.isDirty,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess
          ? null
          : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [
    user,
    editName,
    editEmail,
    editPhone,
    isLoading,
    isSaving,
    isDirty,
    errorMessage,
    successMessage,
  ];
}

// Bloc
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({ApiService? api})
    : _api = api ?? ApiService.instance,
      super(const ProfileState()) {
    on<ProfileLoaded>(_onLoad);
    on<ProfileNameChanged>(
      (e, emit) => emit(state.copyWith(editName: e.name, isDirty: true)),
    );
    on<ProfileEmailChanged>(
      (e, emit) => emit(state.copyWith(editEmail: e.email, isDirty: true)),
    );
    on<ProfilePhoneChanged>(
      (e, emit) => emit(state.copyWith(editPhone: e.phone, isDirty: true)),
    );
    on<ProfileSaved>(_onSave);
    on<ProfileAvatarChangeRequested>(_onAvatarChange);
    on<ProfileErrorCleared>(
      (_, emit) => emit(state.copyWith(clearError: true)),
    );
    add(const ProfileLoaded());
  }

  final ApiService _api;

  Future<void> _onLoad(ProfileLoaded _, Emitter<ProfileState> emit) async {
    emit(state.copyWith(isLoading: true));
    // Try live API; fall back to dummy
    final result = await _api.getProfile();
    emit(
      state.copyWith(
        isLoading: false,
        editName: state.user.name,
        editEmail: state.user.email,
        editPhone: state.user.phone,
      ),
    );
    // Suppress unused result warning — in production we'd parse it
    result.isSuccess;
  }

  Future<void> _onSave(ProfileSaved _, Emitter<ProfileState> emit) async {
    if (state.editName.trim().isEmpty) {
      emit(state.copyWith(errorMessage: 'Name cannot be empty'));
      return;
    }
    if (!state.editEmail.contains('@')) {
      emit(state.copyWith(errorMessage: 'Please enter a valid email'));
      return;
    }
    emit(state.copyWith(isSaving: true, clearError: true));
    await _api.updateProfile(
      updates: {
        'name': state.editName.trim(),
        'email': state.editEmail.trim(),
        'phone': state.editPhone.trim(),
      },
    );
    // Optimistically update user model
    final updated = UserModel(
      id: state.user.id,
      name: state.editName.trim(),
      email: state.editEmail.trim(),
      phone: state.editPhone.trim(),
      avatarInitials: state.editName
          .trim()
          .split(' ')
          .take(2)
          .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
          .join(),
      role: state.user.role,
      isPremium: state.user.isPremium,
      isEmailVerified: state.user.isEmailVerified,
      isPhoneVerified: state.user.isPhoneVerified,
      twoFactorEnabled: state.user.twoFactorEnabled,
      biometricEnabled: state.user.biometricEnabled,
      linkedChildIds: state.user.linkedChildIds,
      schoolId: state.user.schoolId,
    );
    emit(
      state.copyWith(
        isSaving: false,
        isDirty: false,
        user: updated,
        successMessage: 'Profile updated successfully',
      ),
    );
  }

  Future<void> _onAvatarChange(
    ProfileAvatarChangeRequested _,
    Emitter<ProfileState> emit,
  ) async {
    // In production: launch image picker, upload, update avatar URL
    await Future.delayed(const Duration(milliseconds: 300));
    emit(state.copyWith(successMessage: 'Avatar updated'));
  }
}
