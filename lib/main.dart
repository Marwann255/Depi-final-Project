import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/core/router/app_routes.dart';
import 'package:pharoh_lense/core/router/route_name.dart';
import 'package:pharoh_lense/core/theme/app_theme.dart';
import 'package:pharoh_lense/core/theme/cubit/theme_cubit.dart';
import 'package:pharoh_lense/firebase_options.dart';
import 'package:pharoh_lense/ui/auth/repository/auth_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/repository/dashboard_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/repository/profile_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/repository/settings_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/repository/trip_repository.dart';

const _androidAppCheckDebugToken = String.fromEnvironment(
  'ANDROID_APP_CHECK_DEBUG_TOKEN',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Firebase.apps.isEmpty) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      await Firebase.initializeApp();
    } else {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  }

  // Initialize Firebase App Check.
  await FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode
        ? (_androidAppCheckDebugToken.isEmpty
              ? const AndroidDebugProvider()
              : AndroidDebugProvider(debugToken: _androidAppCheckDebugToken))
        : const AndroidPlayIntegrityProvider(),
    providerApple: kDebugMode
        ? const AppleDebugProvider()
        : const AppleAppAttestProvider(),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    this.authRepository,
    this.profileRepository,
    this.tripRepository,
    this.dashboardRepository,
    this.settingsRepository,
    this.themeCubit,
    this.initialRoute = RouteName.splash,
  });

  final AuthRepository? authRepository;
  final ProfileRepository? profileRepository;
  final TripRepository? tripRepository;
  final DashboardRepository? dashboardRepository;
  final SettingsRepository? settingsRepository;
  final ThemeCubit? themeCubit;
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    final app = BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Pharoh Lense',
          routes: AppRoutes.routes,
          initialRoute: initialRoute,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
        );
      },
    );

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(
          create: (_) => authRepository ?? FirebaseAuthRepository(),
        ),
        RepositoryProvider<ProfileRepository>(
          create: (ctx) =>
              profileRepository ??
              FirestoreProfileRepository(
                authRepository: ctx.read<AuthRepository>(),
              ),
        ),
        RepositoryProvider<TripRepository>(
          create: (ctx) =>
              tripRepository ??
              FirestoreTripRepository(
                authRepository: ctx.read<AuthRepository>(),
              ),
        ),
        RepositoryProvider<DashboardRepository>(
          create: (_) =>
              dashboardRepository ?? const LocalDashboardRepository(),
        ),
        RepositoryProvider<SettingsRepository>(
          create: (_) => settingsRepository ?? const LocalSettingsRepository(),
        ),
      ],
      child: themeCubit != null
          ? BlocProvider<ThemeCubit>.value(value: themeCubit!, child: app)
          : BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(), child: app),
    );
  }
}
