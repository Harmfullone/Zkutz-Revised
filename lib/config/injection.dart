import 'package:get_it/get_it.dart';
import 'package:zkutz_customer/modules/auth/data/repositories/auth_repository.dart';
import 'package:zkutz_customer/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:zkutz_customer/modules/home/bloc/home_bloc.dart';
import 'package:zkutz_customer/modules/barber_details/data/barber_details_repo.dart';
import 'package:zkutz_customer/modules/barber_details/bloc/barber_details_bloc.dart';
import 'package:zkutz_customer/modules/profile/data/profile_repo.dart';
import 'package:zkutz_customer/modules/profile/presentation/bloc/user_bloc.dart';
import 'package:zkutz_customer/shared/services/api_service.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';
import 'package:zkutz_customer/shared/services/shops_service.dart';
import 'package:zkutz_customer/modules/bookings/bloc/booking_bloc.dart';
import 'package:zkutz_customer/modules/bookings/data/booking_repo.dart';

final GetIt sl = GetIt.instance;

Future<void> setupDependencyInjection() async {
  // Initialize SharedPreferences
  await SharedPrefsService.init();

  // Initialize API Service
  sl.registerLazySingleton<ApiService>(() {
    final apiService = ApiService();
    apiService.init();
    apiService.clearAllAuthHeaders(); // Clear any existing auth headers
    return apiService;
  });

  // Services
  sl.registerLazySingleton<ShopsService>(() => ShopsService(apiService: sl()));

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepository(apiService: sl()),
  );
  sl.registerLazySingleton<BarberDetailsRepo>(() => BarberDetailsRepo());
  sl.registerLazySingleton<BookingRepo>(() => BookingRepo());

  // ✅ Add ProfileRepo here
  sl.registerLazySingleton<ProfileRepo>(() => ProfileRepo(apiService: sl()));

  // BLoCs
  sl.registerFactory<UserBloc>(() => UserBloc(profileRepo: sl()));
  sl.registerFactory<AuthBloc>(() => AuthBloc(authRepository: sl()));
  sl.registerFactory<HomeBloc>(() => HomeBloc(shopsService: sl()));
  sl.registerFactory<BarberDetailsBloc>(
    () => BarberDetailsBloc(shopsService: sl(), barberDetailsRepo: sl()),
  );
  sl.registerFactory<BookingBloc>(() => BookingBloc(bookingRepo: sl()));
}
