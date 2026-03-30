part of 'user_bloc.dart';

sealed class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object> get props => [];
}

class LoadUserEvent extends UserEvent {
  const LoadUserEvent();
}

class EditUserEvent extends UserEvent {
  final UserModel user;
  const EditUserEvent({required this.user});
}

class GetUserDetailsEvent extends UserEvent {
  final String userId;
  const GetUserDetailsEvent({required this.userId});
}
