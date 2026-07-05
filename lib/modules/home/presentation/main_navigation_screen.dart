import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/modules/bookings/bloc/booking_bloc.dart';
import 'package:zkutz_customer/modules/bookings/data/booking_repo.dart';
import 'package:zkutz_customer/modules/home/presentation/pages/home_screen.dart';
import 'package:zkutz_customer/modules/bookings/presentation/pages/bookings_screen.dart';
import 'package:zkutz_customer/modules/onboarding/presentation/pages/onboarding_screen.dart';
import 'package:zkutz_customer/modules/wishlist/presentation/pages/wishlist_screen.dart';
import 'package:zkutz_customer/modules/profile/presentation/pages/profile_screen.dart';
import 'package:zkutz_customer/modules/home/widgets/bottom_navbar.dart';
import 'package:zkutz_customer/modules/home/bloc/home_bloc.dart';
import 'package:zkutz_customer/modules/wishlist/bloc/wishlist_bloc.dart';
import 'package:zkutz_customer/shared/models/user_model.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';

import 'package:zkutz_customer/shared/services/shops_service.dart';
import 'package:zkutz_customer/config/injection.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  // Persistent Blocs for Wishlist and Booking (HomeBloc is global)
  late final WishlistBloc _wishlistBloc;
  late final BookingBloc _bookingBloc;
  late UserModel? _user;

  final List<Widget> _screens = const [
    HomeScreen(),
    BookingsScreen(),
    WishlistScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Use the global HomeBloc instead of creating a new one
    final homeBloc = context.read<HomeBloc>();
    _wishlistBloc = WishlistBloc(shopsService: sl<ShopsService>());
    _wishlistBloc.add(LoadBookmarkedShops());

    // Initialize location only if not already loaded or loading
    final currentState = homeBloc.state;
    if (currentState is! HomeLocationLoaded &&
        currentState is! HomeLocationLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        homeBloc.add(InitializeLocation());
      });
    }

    _bookingBloc = BookingBloc(bookingRepo: sl<BookingRepo>());
    loadData();

    // Check if onboarding needs to be shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndShowOnboarding();
    });
  }

  static bool _onboardingShown = false;

  void _checkAndShowOnboarding() async {
    if (_onboardingShown) return;
    final hasSeen = SharedPrefsService.hasSeenOnboarding();
    if (!hasSeen) {
      _onboardingShown = true;
      final user = SharedPrefsService.getUser();
      if (user != null) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          barrierColor: Colors.transparent,
          builder: (_) => OnboardingDialog(user: user),
        );
      }
      _onboardingShown = false;
    }
  }

  Future<void> loadData() async {
    _user = SharedPrefsService.getUser();
    _bookingBloc.add(LoadBookingsEvent(_user!.id!, _user!.token!));
  }

  @override
  void dispose() {
    // Don't close the global HomeBloc, only close local blocs
    _wishlistBloc.close();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // HomeBloc is already provided globally in app.dart, no need to provide it again
        BlocProvider<WishlistBloc>.value(value: _wishlistBloc),
      ],
      child: Scaffold(
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(opacity: animation, child: child);
          },
          child: Container(
            color: AppColors.primary,
            child: IndexedStack(
              key: ValueKey<int>(_selectedIndex),
              index: _selectedIndex,
              children: _screens,
            ),
          ),
        ),
        bottomNavigationBar: FloatingBottomNavBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
        ),
        extendBody: true,
      ),
    );
  }
}
