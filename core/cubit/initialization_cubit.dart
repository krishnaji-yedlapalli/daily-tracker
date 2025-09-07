import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';
import 'package:sample_latest/features/daily_tracker/core/services/session_manager.dart';
import 'package:sample_latest/features/daily_tracker/shared/models/profile_executed_task.dart';

part 'initialization_state.dart';

class InitializationCubit extends Cubit<InitializationState> {
  final SessionManager _sessionManager;
  final ProfileExecutedTask _profileExecutedTask;

  InitializationCubit(this._sessionManager, this._profileExecutedTask)
      : super(Initializing());

  Future<void> load() async {
    await _sessionManager.loadSessionFromStorage();
    final profile = _sessionManager.profile;

    if (profile != null) {
      _profileExecutedTask.setProfile = profile;
    }
    emit(Initialized());
  }
}
