part of 'booking_bloc.dart';

sealed class BookingState extends Equatable {
  const BookingState();
  
  @override
  List<Object> get props => [];
}

final class BookingInitial extends BookingState {}

final class BookingLoadedState extends BookingState {
  final List<BookingModel> bookings;

  const BookingLoadedState(this.bookings);

}
final class BookingLoadingState extends BookingState {}
final class BookingErrorState extends BookingState {
  final String message;

  const BookingErrorState(this.message);
}
