part of 'profile_bloc.dart';

@immutable
sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

final class LoadProfile extends ProfileEvent {
  final bool forceRefresh; // kept for consistency, but no longer used for API
  const LoadProfile({this.forceRefresh = false});

  @override
  List<Object?> get props => [forceRefresh];
}
