import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:sukkanama/core/services/establishment_service.dart';
import 'package:sukkanama/screens/rooms/establishment_detail_screen.dart';
import 'package:sukkanama/widgets/network_aware.dart';
import 'package:sukkanama/core/services/room_service.dart';
import 'package:sukkanama/core/services/staff_service.dart';
import 'package:sukkanama/providers/notification_provider.dart';
import 'firebase_options.dart';
import 'config/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/dashboard_provider.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/main/main_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/admin/admin_banner_screen.dart';
import 'screens/rooms/room_type_selection_screen.dart';
import 'screens/rooms/hourly_booking_screen.dart';
import 'screens/rooms/search_results_screen.dart';

import 'screens/rooms/day_search_result_screen.dart';
import 'screens/reviews/add_review_screen.dart';
import 'screens/bookings/booking_confirmation_screen.dart';
import 'core/models/booking_model.dart';
import 'core/models/room_model.dart';
import 'screens/rooms/room_details_screen.dart';

import 'screens/bookings/my_bookings_screen.dart';
import 'screens/admin/pending_bookings_screen.dart';
import 'screens/bookings/payslip_viewer_screen.dart';
import 'screens/rooms/day_charge_search_screen.dart';
import 'screens/rooms/hourly_charge_search_screen.dart';
import 'screens/bookings/add_pay_slip_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.playIntegrity,
    appleProvider: AppleProvider.appAttest,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthProvider()),
        ChangeNotifierProvider(create: (context) => DashboardProvider()),
        ChangeNotifierProvider(create: (context) => NotificationProvider()),
        Provider(create: (context) => EstablishmentService()),
        Provider(create: (context) => RoomService()),
        Provider(create: (context) => StaffService()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return NetworkAwareWidget(
      child: MaterialApp(
        title: 'Sukkanama',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/signup': (context) => const SignUpScreen(),
          '/forgot_password': (context) => ForgotPasswordScreen(),
          '/main': (context) => const MainScreen(),
          '/admin_banners': (context) => AdminBannerScreen(),
          '/room_type_selection': (context) => const RoomTypeSelectionScreen(),
          '/day_charge_search': (context) => DayChargeSearchScreen(),
          '/hourly_charge_search': (context) => HourlyChargeSearchScreen(),
          '/hourly_booking': (context) => const HourlyBookingScreen(),
          '/day_search_result': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>?;
            return DaySearchResultScreen(
              district: args?['district'] as String?,
              nearestCity: args?['nearestCity'] as String?,
              elderCount: args?['elderCount'] as int?,
              childCount: args?['childCount'] as int?,
              childrenAges: args?['childrenAges'] as List<int>?,
              checkInDate: args?['checkInDate'] as DateTime?,
              numberOfDays: args?['numberOfDays'] as int?,
              checkoutDate: args?['checkoutDate'] as DateTime?,
            );
          },
          '/establishment_detail': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>?;
            return EstablishmentDetailScreen(
              searchType: args?['searchType'] as SearchType?,
              establishmentId: args?['establishmentId'] as String,
              selectedDate: args?['selectedDate'] ?? DateTime.now(),
              numberOfDays: args?['numberOfDays'],
              checkoutDate: args?['checkoutDate'],
              elderCount: args?['elderCount'],
              childCount: args?['childCount'],
              childrenAges: args?['childrenAges'],
              district: args?['district'],
              nearestCity: args?['nearestCity'],
            );
          },
          '/room_details': (context) {
            final room = ModalRoute.of(context)!.settings.arguments as Room;
            return RoomDetailsScreen(room: room);
          },
          '/add_review': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>;
            return AddReviewScreen(
              establishmentId: args['establishmentId'] as String,
              establishmentName: args['establishmentName'] as String?,
            );
          },
          '/booking_confirmation': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>;
            return BookingConfirmationScreen(
              establishmentId: args['establishmentId'] as String,
              roomId: args['roomId'] as String,
              roomType: args['roomType'] as String,
              startDate: args['startDate'] as DateTime,
              endDate: args['endDate'] as DateTime,
              totalAmount: args['totalAmount'] as double,
              numberOfDays: args['numberOfDays'] as int,
              establishmentName: args['establishmentName'] as String,
              roomName: args['roomName'] as String,
              selectedTime: args['selectedTime'] as String?,
            );
          },

          '/search_results': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>;
            return SearchResultsScreen(
              searchType: args['searchType'] as SearchType,
              selectedLocation: args['selectedLocation'] as String,
              selectedDate: args['selectedDate'] as DateTime,
              numberOfDays: args['numberOfDays'] as int?,
            );
          },
          '/my_bookings': (context) => const MyBookingsScreen(),
          '/pending_bookings': (context) => const PendingBookingsScreen(),
          '/payslip_viewer': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>;
            return PayslipViewerScreen(
              payslipUrl: args['payslipUrl'] as String,
            );
          },
          '/add_pay_slip': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>;
            return AddPaySlipScreen(bookingId: args['bookingId'] as String);
          },
        },
      ),
    );
  }
}
