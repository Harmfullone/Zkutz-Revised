import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:zkutz_barber/shared/models/user_model.dart';
import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';
import 'package:zkutz_barber/shared/services/user_service.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc() : super(_getInitialState()) {
    on<LoadProfile>(_onLoadProfile);
  }

  static ProfileState _getInitialState() {
    final cachedUser = SharedPrefsService.getUser();
    if (cachedUser != null) {
      return ProfileLoaded(user: cachedUser);
    }
    return const ProfileLoading(); // only on first ever launch
  }

  // Future<void> _onLoadProfile(
  //   LoadProfile event,
  //   Emitter<ProfileState> emit,
  // ) async {
  //   // Always use cached data – no API call because endpoint doesn't exist
  //   final cachedUser = SharedPrefsService.getUser();
  //   if (cachedUser != null) {
  //     emit(ProfileLoaded(user: cachedUser));
  //   } else {
  //     emit(
  //       const ProfileError(message: 'No user data found. Please log in again.'),
  //     );
  //   }
  // }
  // In profile_bloc.dart
  Future<void> _onLoadProfile(
    LoadProfile event,
    Emitter<ProfileState> emit,
  ) async {
    if (event.forceRefresh) {
      await UserService.fetchAndStoreUserDetails();
    }
    final cachedUser = SharedPrefsService.getUser();
    if (cachedUser != null) {
      emit(ProfileLoaded(user: cachedUser));
    } else {
      emit(const ProfileError(message: 'No user data found.'));
    }
  }
}
