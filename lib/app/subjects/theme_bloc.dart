import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─── Events ────────────────────────────────────────────────────────────────

abstract class ThemeEvent extends Equatable {
  const ThemeEvent();
  @override
  List<Object?> get props => [];
}

class ThemeLoadEvent extends ThemeEvent {
  const ThemeLoadEvent();
}

class ThemeToggleEvent extends ThemeEvent {
  const ThemeToggleEvent();
}

class ThemeSetEvent extends ThemeEvent {
  final ThemeMode mode;
  const ThemeSetEvent(this.mode);
  @override
  List<Object?> get props => [mode];
}

// ─── State ────────────────────────────────────────────────────────────────

class ThemeState extends Equatable {
  final ThemeMode themeMode;
  const ThemeState(this.themeMode);

  bool get isDark => themeMode == ThemeMode.dark;

  @override
  List<Object?> get props => [themeMode];
}

// ─── BLoC ─────────────────────────────────────────────────────────────────

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  static const _key = 'theme_mode';

  ThemeBloc() : super(const ThemeState(ThemeMode.dark)) {
    on<ThemeLoadEvent>(_onLoad);
    on<ThemeToggleEvent>(_onToggle);
    on<ThemeSetEvent>(_onSet);
  }

  Future<void> _onLoad(
      ThemeLoadEvent event, Emitter<ThemeState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    final mode = saved == 'light' ? ThemeMode.light : ThemeMode.dark;
    emit(ThemeState(mode));
  }

  Future<void> _onToggle(
      ThemeToggleEvent event, Emitter<ThemeState> emit) async {
    final newMode =
        state.isDark ? ThemeMode.light : ThemeMode.dark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, newMode == ThemeMode.dark ? 'dark' : 'light');
    emit(ThemeState(newMode));
  }

  Future<void> _onSet(
      ThemeSetEvent event, Emitter<ThemeState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, event.mode == ThemeMode.dark ? 'dark' : 'light');
    emit(ThemeState(event.mode));
  }
}
