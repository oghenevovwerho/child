import 'package:child/features/settings/bloc/data.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Events
sealed class SettingsEvent extends Equatable {
  const SettingsEvent();
  @override
  List<Object?> get props => [];
}

final class SettingsLoaded extends SettingsEvent {
  const SettingsLoaded();
}

final class NotificationSettingChanged extends SettingsEvent {
  const NotificationSettingChanged(this.settings);
  final NotificationSettings settings;
  @override
  List<Object?> get props => [settings];
}

final class PushToggled extends SettingsEvent {
  const PushToggled();
}

final class EmailToggled extends SettingsEvent {
  const EmailToggled();
}

final class SmsToggled extends SettingsEvent {
  const SmsToggled();
}

final class PaymentAlertToggled extends SettingsEvent {
  const PaymentAlertToggled();
}

final class AttendanceAlertToggled extends SettingsEvent {
  const AttendanceAlertToggled();
}

final class GradeAlertToggled extends SettingsEvent {
  const GradeAlertToggled();
}

final class AnnouncementAlertToggled extends SettingsEvent {
  const AnnouncementAlertToggled();
}

final class ReminderAlertToggled extends SettingsEvent {
  const ReminderAlertToggled();
}

// State
final class SettingsState extends Equatable {
  const SettingsState({
    this.user = DummyData.currentUser,
    this.notifications = const NotificationSettings(),
    this.isLoading = false,
  });

  final UserModel user;
  final NotificationSettings notifications;
  final bool isLoading;

  SettingsState copyWith({
    UserModel? user,
    NotificationSettings? notifications,
    bool? isLoading,
  }) {
    return SettingsState(
      user: user ?? this.user,
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [user, notifications, isLoading];
}

// Bloc
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc() : super(const SettingsState()) {
    on<SettingsLoaded>(_onLoad);
    on<PushToggled>(
      (_, emit) => emit(
        state.copyWith(
          notifications: state.notifications.copyWith(
            pushEnabled: !state.notifications.pushEnabled,
          ),
        ),
      ),
    );
    on<EmailToggled>(
      (_, emit) => emit(
        state.copyWith(
          notifications: state.notifications.copyWith(
            emailEnabled: !state.notifications.emailEnabled,
          ),
        ),
      ),
    );
    on<SmsToggled>(
      (_, emit) => emit(
        state.copyWith(
          notifications: state.notifications.copyWith(
            smsEnabled: !state.notifications.smsEnabled,
          ),
        ),
      ),
    );
    on<PaymentAlertToggled>(
      (_, emit) => emit(
        state.copyWith(
          notifications: state.notifications.copyWith(
            paymentAlerts: !state.notifications.paymentAlerts,
          ),
        ),
      ),
    );
    on<AttendanceAlertToggled>(
      (_, emit) => emit(
        state.copyWith(
          notifications: state.notifications.copyWith(
            attendanceAlerts: !state.notifications.attendanceAlerts,
          ),
        ),
      ),
    );
    on<GradeAlertToggled>(
      (_, emit) => emit(
        state.copyWith(
          notifications: state.notifications.copyWith(
            gradeAlerts: !state.notifications.gradeAlerts,
          ),
        ),
      ),
    );
    on<AnnouncementAlertToggled>(
      (_, emit) => emit(
        state.copyWith(
          notifications: state.notifications.copyWith(
            announcementAlerts: !state.notifications.announcementAlerts,
          ),
        ),
      ),
    );
    on<ReminderAlertToggled>(
      (_, emit) => emit(
        state.copyWith(
          notifications: state.notifications.copyWith(
            reminderAlerts: !state.notifications.reminderAlerts,
          ),
        ),
      ),
    );
  }

  Future<void> _onLoad(SettingsLoaded _, Emitter<SettingsState> emit) async {
    emit(state.copyWith(isLoading: true));
    await Future.delayed(const Duration(milliseconds: 400));
    emit(state.copyWith(isLoading: false));
  }
}
