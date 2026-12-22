import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/analytics_exception_handler/error_presenter.dart';
import 'package:app_core/core/routing/routing_exports.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:daily_tracker_feature/domain/entities/profile_entity.dart';

import '../../../../domain/usecases/profile/create_edit_profile_usecase.dart';
import '../../../../domain/usecases/profile/profiles_use_case.dart';
import '../../../../domain/usecases/profile/select_profile_usecase.dart';
import '../../../../shared/params/profile_params.dart';

part 'profiles_cubit_state.dart';

class ProfilesCubit extends Cubit<ProfilesState> {
  ProfilesCubit(
    this._useCase,
    this._createOrEditProfileUseCase,
    this._selectProfileUseCase,
  ) : super(const ProfilesStateInitial());

  final ProfilesUseCase _useCase;
  final CreateOrEditProfileUseCase _createOrEditProfileUseCase;
  final SelectProfileUseCase _selectProfileUseCase;

  Future<void> loadExistingProfiles() async {
    emit(ProfilesStateLoading());
    final result = await _useCase.call();
    result.fold(
      (failure) => emit(ProfilesStateFailed(failure)),
      (profiles) => emit(ProfilesStateLoaded(profiles)),
    );
  }

  void onSelectionOfProfile(String? id) {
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
    final res = await _createOrEditProfileUseCase.call(params);
    res.fold((failure) {
      final context = NavigationKeys.navigatorKey.currentContext;
      if (context != null) ErrorPresenter.presentToast(failure, context);
    }, (profiles) {
      emit(ProfilesStateLoaded(profiles));
    });
  }

  Future<void> confirmProfileSelection() async {
    if (state is ProfilesStateLoaded) {
      final loadedState = state as ProfilesStateLoaded;
      if (loadedState.selectedProfile != null) {
        await _selectProfileUseCase.call(loadedState.selectedProfile!);
        emit(ProfileSelectionConfirmed());
      }
    }
  }
}
