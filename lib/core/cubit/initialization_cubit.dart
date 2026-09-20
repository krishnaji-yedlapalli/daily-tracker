import 'package:daily_tracker_feature/domain/repository/profile_cache.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:daily_tracker_feature/domain/repository/session_repository.dart';

part 'initialization_state.dart';

class InitializationCubit extends Cubit<InitializationState> {
  final SessionRepository _sessionRepository;
  final ProfileCache _profileCache;

  InitializationCubit(this._sessionRepository, this._profileCache)
      : super(Initializing());

  Future<void> load() async {
    await _sessionRepository.loadSession();

    final profile = _sessionRepository.profile;
    if (profile != null) {
      _profileCache.setSelectedProfile(profile);
    }
    emit(Initialized());
  }
}
