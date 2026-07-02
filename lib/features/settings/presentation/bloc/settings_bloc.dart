import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_settings_usecase.dart';
import '../../domain/usecases/save_settings_usecase.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final GetSettingsUseCase getSettingsUseCase;
  final SaveSettingsUseCase saveSettingsUseCase;

  SettingsBloc({
    required this.getSettingsUseCase,
    required this.saveSettingsUseCase,
  }) : super(SettingsInitial()) {
    on<LoadSettings>(_onLoadSettings);
    on<ToggleDarkMode>(_onToggleDarkMode);
    on<ToggleMockLocation>(_onToggleMockLocation);
    on<ToggleActive>(_onToggleActive);
  }

  void _onLoadSettings(LoadSettings event, Emitter<SettingsState> emit) {
    emit(SettingsLoading());
    try {
      final settings = getSettingsUseCase();
      emit(SettingsLoaded(settings));
    } catch (e) {
      emit(SettingsError(e.toString()));
    }
  }

  Future<void> _onToggleDarkMode(ToggleDarkMode event, Emitter<SettingsState> emit) async {
    final current = state;
    if (current is SettingsLoaded) {
      final updated = current.settings.copyWith(isDarkMode: !current.settings.isDarkMode);
      await saveSettingsUseCase(updated);
      emit(SettingsLoaded(updated));
    }
  }

  Future<void> _onToggleMockLocation(ToggleMockLocation event, Emitter<SettingsState> emit) async {
    final current = state;
    if (current is SettingsLoaded) {
      final updated = current.settings.copyWith(useMockLocation: !current.settings.useMockLocation);
      await saveSettingsUseCase(updated);
      emit(SettingsLoaded(updated));
    }
  }

  Future<void> _onToggleActive(ToggleActive event, Emitter<SettingsState> emit) async {
    final current = state;
    if (current is SettingsLoaded) {
      final updated = current.settings.copyWith(isActive: !current.settings.isActive);
      await saveSettingsUseCase(updated);
      emit(SettingsLoaded(updated));
    }
  }
}
