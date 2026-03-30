part of 'booking_bloc.dart';

sealed class BookingEvent extends Equatable {
  const BookingEvent();

  @override
  List<Object> get props => [];
}


final class LoadBookingsEvent extends BookingEvent {
  final String userId;
  final String token;

  const LoadBookingsEvent(this.userId, this.token);

  @override
  List<Object> get props => [userId, token];
}
