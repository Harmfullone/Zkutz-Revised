// import 'package:bloc/bloc.dart';
// import 'package:equatable/equatable.dart';
// import 'package:zkutz_customer/shared/models/user_model.dart';
// import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';
// import 'package:zkutz_customer/modules/profile/data/profile_repo.dart';

// part 'user_event.dart';
// part 'user_state.dart';

// class UserBloc extends Bloc<UserEvent, UserState> {
//   UserBloc() : super(const UserInitial()) {
//     on<LoadUserEvent>((event, emit) async {
//       final user = SharedPrefsService.getUser();
//       if (user != null) {
//         emit(UserLoaded(user));
//       } else {
//         emit(const UserInitial());
//       }
//     });
//     on<GetUserDetailsEvent>((event, emit) async {
//       final user = SharedPrefsService.getUser();
//       if (user != null && user.token != null) {
//         final repo = ProfileRepo();
//         try {
//           final result = await repo.getProfile(
//             userId: event.userId,
//             token: user.token!,
//           );
//           // Create updated user from API response
//           final updatedUser = UserModel.fromJson(result);
//           // Save updated user locally
//           await SharedPrefsService.saveUser(updatedUser);
//           emit(UserLoaded(updatedUser));
//         } catch (e) {
//           emit(UserError(e.toString()));
//         }
//       } else {
//         emit(const UserError('User not found or token missing'));
//       }
//     });
//     on<EditUserEvent>((event, emit) async {
//       final user = event.user;
//       final repo = ProfileRepo();
//       try {
//         final result = await repo.updateProfile(
//           userId: user.id ?? '',
//           token: user.token ?? '',
//           firstName: user.firstName,
//           lastName: user.lastName,
//           profilePicturePath: user.profilePicture != null && !user.profilePicture!.startsWith('http') ? user.profilePicture : null,
//         );
//         if (result['first_name'] == null && result['last_name'] == null) {
//           emit(UserError('Failed to update profile'));
//           return;
//         }
//         // Update the user with API response data
//         final updatedUser = user.copyWith(
//           firstName: result['first_name'] ,
//           lastName: result['last_name'] ,
//           profilePicture: result['profile_picture'] ,
//         );
//         // Save updated user locally
//         await SharedPrefsService.saveUser(updatedUser);
//         emit(UserLoaded(updatedUser));
//       } catch (e) {
//         emit(UserError(e.toString()));
//       }
//     });
//   }
// }

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:zkutz_customer/config/logger.dart';
import 'package:zkutz_customer/shared/models/user_model.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';
import 'package:zkutz_customer/modules/profile/data/profile_repo.dart';

part 'user_event.dart';
part 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final ProfileRepo _profileRepo; // ✅ injected repository

  UserBloc({required ProfileRepo profileRepo})
    : _profileRepo = profileRepo,
      super(const UserInitial()) {
    on<LoadUserEvent>(_onLoadUser);
    on<GetUserDetailsEvent>(_onGetUserDetails);
    on<EditUserEvent>(_onEditUser);
  }

  Future<void> _onLoadUser(LoadUserEvent event, Emitter<UserState> emit) async {
    final user = SharedPrefsService.getUser();
    if (user != null) {
      emit(UserLoaded(user));
    } else {
      emit(const UserInitial());
    }
  }

  // Future<void> _onLoadUser(LoadUserEvent event, Emitter<UserState> emit) async {
  //   final user = SharedPrefsService.getUser();
  //   if (user != null) {
  //     emit(UserLoaded(user));
  //     // 🔥 After loading local user, fetch latest profile from server
  //     if (user.id != null && user.id!.isNotEmpty) {
  //       add(GetUserDetailsEvent(userId: user.id!));
  //     }
  //   } else {
  //     emit(const UserInitial());
  //   }
  // }

  Future<void> _onGetUserDetails(
    GetUserDetailsEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserLoading());
    final user = SharedPrefsService.getUser();
    if (user != null && user.token != null) {
      try {
        final result = await _profileRepo.getProfile(
          userId: event.userId,
          token: user.token!,
        );
        final updatedUser = UserModel.fromJson(result);
        await SharedPrefsService.saveUser(updatedUser);
        emit(UserLoaded(updatedUser));
      } catch (e) {
        emit(UserError(e.toString()));
      }
    } else {
      emit(const UserError('User not found or token missing'));
    }
  }

  Future<void> _onEditUser(EditUserEvent event, Emitter<UserState> emit) async {
    final user = event.user;
    try {
      final result = await _profileRepo.updateProfile(
        userId: user.id ?? '',
        token: user.token ?? '',
        firstName: user.firstName,
        lastName: user.lastName,
        profilePicturePath:
            user.profilePicture != null &&
                !user.profilePicture!.startsWith('http')
            ? user.profilePicture
            : null,
      );
      if (result['first_name'] == null && result['last_name'] == null) {
        emit(UserError('Failed to update profile'));
        return;
      }
      final updatedUser = user.copyWith(
        firstName: result['first_name'],
        lastName: result['last_name'],
        profilePicture: result['profile_picture'],
      );
      await SharedPrefsService.saveUser(updatedUser);
      emit(UserLoaded(updatedUser));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }
  // Future<void> _onEditUser(EditUserEvent event, Emitter<UserState> emit) async {
  //   emit(const UserLoading());
  //   final user = event.user;
  //   try {
  //     final result = await _profileRepo.updateProfile(
  //       userId: user.id ?? '',
  //       token: user.token ?? '',
  //       firstName: user.firstName,
  //       lastName: user.lastName,
  //       profilePicturePath:
  //           user.profilePicture != null &&
  //               !user.profilePicture!.startsWith('http')
  //           ? user.profilePicture
  //           : null,
  //     );

  //     // If result contains error or missing fields
  //     if (result['first_name'] == null && result['last_name'] == null) {
  //       emit(
  //         const UserError('Unable to update profile. Please contact support.'),
  //       );
  //       return;
  //     }

  //     final updatedUser = user.copyWith(
  //       firstName: result['first_name'],
  //       lastName: result['last_name'],
  //       profilePicture: result['profile_picture'],
  //     );
  //     await SharedPrefsService.saveUser(updatedUser);
  //     emit(UserLoaded(updatedUser));
  //   } on DioException catch (e) {
  //     if (e.response?.statusCode == 404) {
  //       emit(
  //         const UserError(
  //           'Profile not found on server. Please re-login or contact support.',
  //         ),
  //       );
  //     } else {
  //       emit(UserError('Update failed: ${e.message}'));
  //     }
  //   } catch (e) {
  //     emit(UserError('Unexpected error: $e'));
  //   }
  // }
}
