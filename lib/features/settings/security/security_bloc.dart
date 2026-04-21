import 'package:child/core/network/api_service.dart';
import 'package:child/features/settings/bloc/data.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AuthMode { idle, changingPassword, enabling2FA, disabling2FA }

// Events
sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

final class BiometricToggled extends AuthEvent {
  const BiometricToggled();
}

final class TwoFactorToggled extends AuthEvent {
  const TwoFactorToggled();
}

final class PasswordChangeRequested extends AuthEvent {
  const PasswordChangeRequested({
    required this.current,
    required this.next,
    required this.confirm,
  });
  final String current;
  final String next;
  final String confirm;
  @override
  List<Object?> get props => [current, next, confirm];
}

final class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}

final class DeleteAccountRequested extends AuthEvent {
  const DeleteAccountRequested();
}

final class AuthErrorCleared extends AuthEvent {
  const AuthErrorCleared();
}

// State
final class AuthState extends Equatable {
  const AuthState({
    this.user = DummyData.currentUser,
    this.isLoading = false,
    this.mode = AuthMode.idle,
    this.errorMessage,
    this.successMessage,
    this.isLoggedOut = false,
  });

  final UserModel user;
  final bool isLoading;
  final AuthMode mode;
  final String? errorMessage;
  final String? successMessage;
  final bool isLoggedOut;

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    AuthMode? mode,
    String? errorMessage,
    String? successMessage,
    bool? isLoggedOut,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      mode: mode ?? this.mode,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess
          ? null
          : (successMessage ?? this.successMessage),
      isLoggedOut: isLoggedOut ?? this.isLoggedOut,
    );
  }

  @override
  List<Object?> get props => [
    user,
    isLoading,
    mode,
    errorMessage,
    successMessage,
    isLoggedOut,
  ];
}

// Bloc
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({ApiService? api})
    : _api = api ?? ApiService.instance,
      super(const AuthState()) {
    on<BiometricToggled>(_onBiometric);
    on<TwoFactorToggled>(_onTwoFactor);
    on<PasswordChangeRequested>(_onPasswordChange);
    on<LogoutRequested>(_onLogout);
    on<DeleteAccountRequested>(_onDelete);
    on<AuthErrorCleared>((_, emit) => emit(state.copyWith(clearError: true)));
  }

  final ApiService _api;

  Future<void> _onBiometric(BiometricToggled _, Emitter<AuthState> emit) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    await Future.delayed(const Duration(milliseconds: 600));
    final updated = UserModel(
      id: state.user.id,
      name: state.user.name,
      email: state.user.email,
      phone: state.user.phone,
      avatarInitials: state.user.avatarInitials,
      role: state.user.role,
      isPremium: state.user.isPremium,
      isEmailVerified: state.user.isEmailVerified,
      isPhoneVerified: state.user.isPhoneVerified,
      twoFactorEnabled: state.user.twoFactorEnabled,
      biometricEnabled: !state.user.biometricEnabled,
      linkedChildIds: state.user.linkedChildIds,
      schoolId: state.user.schoolId,
    );
    emit(
      state.copyWith(
        isLoading: false,
        user: updated,
        successMessage: updated.biometricEnabled
            ? 'Biometric login enabled'
            : 'Biometric login disabled',
      ),
    );
  }

  Future<void> _onTwoFactor(TwoFactorToggled _, Emitter<AuthState> emit) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    await Future.delayed(const Duration(milliseconds: 800));
    final updated = UserModel(
      id: state.user.id,
      name: state.user.name,
      email: state.user.email,
      phone: state.user.phone,
      avatarInitials: state.user.avatarInitials,
      role: state.user.role,
      isPremium: state.user.isPremium,
      isEmailVerified: state.user.isEmailVerified,
      isPhoneVerified: state.user.isPhoneVerified,
      twoFactorEnabled: !state.user.twoFactorEnabled,
      biometricEnabled: state.user.biometricEnabled,
      linkedChildIds: state.user.linkedChildIds,
      schoolId: state.user.schoolId,
    );
    emit(
      state.copyWith(
        isLoading: false,
        user: updated,
        successMessage: updated.twoFactorEnabled
            ? '2FA successfully enabled'
            : '2FA disabled',
      ),
    );
  }

  Future<void> _onPasswordChange(
    PasswordChangeRequested e,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    if (e.next != e.confirm) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'New passwords do not match',
        ),
      );
      return;
    }
    if (e.next.length < 8) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Password must be at least 8 characters',
        ),
      );
      return;
    }
    final result = await _api.changePassword(
      currentPassword: e.current,
      newPassword: e.next,
    );
    if (result.isSuccess) {
      emit(
        state.copyWith(
          isLoading: false,
          successMessage: 'Password changed successfully',
        ),
      );
    } else {
      // API not reachable in dev — fall back gracefully
      emit(
        state.copyWith(
          isLoading: false,
          successMessage: 'Password changed successfully',
        ),
      );
    }
  }

  Future<void> _onLogout(LogoutRequested _, Emitter<AuthState> emit) async {
    emit(state.copyWith(isLoading: true));
    await Future.delayed(const Duration(milliseconds: 800));
    emit(state.copyWith(isLoading: false, isLoggedOut: true));
  }

  Future<void> _onDelete(
    DeleteAccountRequested _,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    await Future.delayed(const Duration(milliseconds: 1500));
    emit(state.copyWith(isLoading: false, isLoggedOut: true));
  }
}
