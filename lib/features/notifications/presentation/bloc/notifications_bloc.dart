import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:child/core/utils/app_models.dart';

// Events
abstract class NotificationsEvent extends Equatable {
  const NotificationsEvent();

  @override
  List<Object?> get props => [];
}

class NotificationsLoaded extends NotificationsEvent {
  const NotificationsLoaded();
}

class NotificationMarkedRead extends NotificationsEvent {
  final String id;
  const NotificationMarkedRead(this.id);

  @override
  List<Object?> get props => [id];
}

class AllNotificationsMarkedRead extends NotificationsEvent {
  const AllNotificationsMarkedRead();
}

// States
abstract class NotificationsState extends Equatable {
  const NotificationsState();

  @override
  List<Object?> get props => [];
}

class NotificationsInitial extends NotificationsState {
  const NotificationsInitial();
}

class NotificationsLoading extends NotificationsState {
  const NotificationsLoading();
}

class NotificationsSuccess extends NotificationsState {
  final List<AppNotification> notifications;
  final int unreadCount;

  const NotificationsSuccess({
    required this.notifications,
    required this.unreadCount,
  });

  @override
  List<Object?> get props => [notifications, unreadCount];
}

// BLoC
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  List<AppNotification> _notifications = [];

  NotificationsBloc() : super(const NotificationsInitial()) {
    on<NotificationsLoaded>(_onLoaded);
    on<NotificationMarkedRead>(_onMarkedRead);
    on<AllNotificationsMarkedRead>(_onAllMarkedRead);
  }

  Future<void> _onLoaded(
    NotificationsLoaded event,
    Emitter<NotificationsState> emit,
  ) async {
    emit(const NotificationsLoading());
    await Future.delayed(const Duration(milliseconds: 400));
    _notifications = List.from(DummyData.notifications);
    _emitSuccess(emit);
  }

  void _onMarkedRead(
    NotificationMarkedRead event,
    Emitter<NotificationsState> emit,
  ) {
    _notifications = _notifications
        .map(
          (n) => n.id == event.id
              ? AppNotification(
                  id: n.id,
                  title: n.title,
                  body: n.body,
                  createdAt: n.createdAt,
                  isRead: true,
                  type: n.type,
                )
              : n,
        )
        .toList();
    _emitSuccess(emit);
  }

  void _onAllMarkedRead(
    AllNotificationsMarkedRead event,
    Emitter<NotificationsState> emit,
  ) {
    _notifications = _notifications
        .map(
          (n) => AppNotification(
            id: n.id,
            title: n.title,
            body: n.body,
            createdAt: n.createdAt,
            isRead: true,
            type: n.type,
          ),
        )
        .toList();
    _emitSuccess(emit);
  }

  void _emitSuccess(Emitter<NotificationsState> emit) {
    final unread = _notifications.where((n) => !n.isRead).length;
    emit(
      NotificationsSuccess(
        notifications: _notifications,
        unreadCount: unread,
      ),
    );
  }
}
