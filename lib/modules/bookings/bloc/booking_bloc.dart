import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:zkutz_customer/modules/bookings/data/booking_repo.dart';
import 'package:zkutz_customer/shared/models/booking_model.dart';

part 'booking_event.dart';
part 'booking_state.dart';

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  final BookingRepo bookingRepo;

  BookingBloc({required this.bookingRepo}) : super(BookingInitial()) {
   

    on<LoadBookingsEvent>((event, emit) async {
      emit(BookingLoadingState());
      try {
        final bookings = await bookingRepo.getBookings(
          userId: event.userId,
          token: event.token,
        );
        log(" Bookings fetched: ${bookings.length}");
        emit(BookingLoadedState(bookings));
      } catch (e) {
        emit(BookingErrorState('Failed to load bookings'));
      }
    });
    
  }
}
