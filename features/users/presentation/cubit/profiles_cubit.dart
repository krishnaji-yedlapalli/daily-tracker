import 'package:sample_latest/features/daily_tracker/core/services/session_manager.dart';
import 'package:sample_latest/features/daily_tracker/shared/models/profile_executed_task.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample_latest/features/daily_tracker/domain/entities/profile_entity.dart';
import 'package:sample_latest/features/daily_tracker/domain/usecases/create_edit_profile_usecase.dart';

import '../../../../domain/usecases/users_useCase.dart';
import '../../../../shared/params/profile_params.dart';

part 'profiles_cubit_state.dart';

class ProfilesCubit extends Cubit<ProfilesState> {
  ProfilesCubit(this._useCase, this._createOrEditProfileUseCase)
      : super(const ProfilesStateInitial());

  final ProfilesUseCase _useCase;

  final CreateOrEditProfileUseCase _createOrEditProfileUseCase;

  Future<void> loadExistingProfiles() async {
    emit(ProfilesStateLoading());

    var profiles = await _useCase.call();

    emit(ProfilesStateLoaded(profiles));
  }

  void onSelectionOfProfile(String id) {
    if (state is ProfilesStateLoaded) {
      final loadedState = state as ProfilesStateLoaded;
      for (var p in loadedState.profiles) {
        p.isSelected = false;
      }
      final profile = loadedState.profiles.firstWhere((p) => p.id == id);
      profile.isSelected = true;
      emit(ProfilesStateLoaded(loadedState.profiles, selectedProfile: profile));
    }
  }

  Future<void> createOrEditProfile(ProfileParams params) async {
    var res = await _createOrEditProfileUseCase.call(params);

    res.fold((profiles) {
      emit(ProfilesStateLoaded(profiles));
    }, (error) {});
  }

  void confirmProfileSelection() {
    if (state is ProfilesStateLoaded) {
      final loadedState = state as ProfilesStateLoaded;
      if (loadedState.selectedProfile != null) {
        final injector = GetIt.instance;
        final task = injector<ProfileExecutedTask>();
        final sessionManager = injector<SessionManager>();
        task.setProfile = loadedState.selectedProfile!;
        sessionManager.storeProfileDetails(loadedState.selectedProfile!);
        emit(ProfileSelectionConfirmed());
      }
    }
  }
}
