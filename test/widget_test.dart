import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharoh_lense/core/router/route_name.dart';
import 'package:pharoh_lense/core/theme/app_colors.dart';
import 'package:pharoh_lense/core/theme/cubit/theme_cubit.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/main.dart';
import 'package:pharoh_lense/ui/auth/login/screen/login_screen.dart';
import 'package:pharoh_lense/ui/auth/model/auth_user_model.dart';
import 'package:pharoh_lense/ui/auth/repository/auth_repository.dart';
import 'package:pharoh_lense/ui/home/screen/home_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/screens/dashboard_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/model/user_profile_model.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/repository/profile_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/screen/profile_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/screen/settings_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/repository/trip_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/screen/trip_tracking_screen.dart';
import 'package:pharoh_lense/ui/onboarding/screen/onboarding_screen.dart';
import 'package:pharoh_lense/ui/splash/screen/splash_screen.dart';

class _TestAuthRepository implements AuthRepository {
  _TestAuthRepository({AuthUserModel? initialUser}) : _current = initialUser;

  AuthUserModel? _current;
  final _controller = StreamController<AuthUserModel?>.broadcast();

  @override
  Stream<AuthUserModel?> get authStateChanges async* {
    yield _current;
    yield* _controller.stream;
  }

  @override
  AuthUserModel? get currentUser => _current;

  @override
  Future<AuthUserModel> signInWithGoogle() async {
    _current = const AuthUserModel(
      uid: 'uid_google_1',
      displayName: 'Nefertiti Explorer',
      email: 'nefertiti@example.com',
      providerId: 'google.com',
    );
    _controller.add(_current);
    return _current!;
  }

  @override
  Future<AuthUserModel?> signInAsGuest() async {
    _current = null;
    _controller.add(null);
    return null;
  }

  @override
  Future<void> updateDisplayName(String displayName) async {
    if (_current != null) {
      _current = AuthUserModel(
        uid: _current!.uid,
        displayName: displayName,
        email: _current!.email,
        photoUrl: _current!.photoUrl,
        isAnonymous: _current!.isAnonymous,
        providerId: _current!.providerId,
      );
      _controller.add(_current);
    }
  }

  @override
  Future<void> signOut() async {
    _current = null;
    _controller.add(null);
  }
}

void main() {
  testWidgets('Full app navigation: Onboarding -> Login -> Home tabs & Theme', (
    tester,
  ) async {
    final authRepo = _TestAuthRepository();
    final profileRepo = LocalProfileRepository(
      initialProfile: UserProfileModel.guest(),
    );
    final tripRepo = LocalTripRepository();
    final themeVm = ThemeCubit(initialMode: ThemeMode.dark);

    await tester.pumpWidget(
      MyApp(
        authRepository: authRepo,
        profileRepository: profileRepo,
        tripRepository: tripRepo,
        themeCubit: themeVm,
        initialRoute: RouteName.onboarding,
      ),
    );
    await tester.pumpAndSettle();

    // 1. Onboarding screen renders and navigates to Login.
    expect(find.byType(OnboardingScreen), findsOneWidget);
    await tester.tap(find.text("Let's Start"));
    await tester.pumpAndSettle();

    // 2. Login screen renders and signs in with Google -> syncs profile -> opens Home.
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    // 3. HomeScreen renders Dashboard without infinite recursion.
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.textContaining('Nefertiti'), findsOneWidget);

    // 4. Context extension provides dark colors, then toggles to light colors.
    BuildContext dashContext = tester.element(find.byType(DashboardScreen));
    expect(dashContext.isDark, isTrue);
    expect(dashContext.colors.background, AppColors.darkBackgroundColor);

    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pumpAndSettle();

    dashContext = tester.element(find.byType(DashboardScreen));
    expect(dashContext.isDark, isFalse);
    expect(dashContext.colors.background, AppColors.lightBackgroundColor);
    expect(dashContext.colors.textPrimary, AppColors.lightTextColor);

    // 5. Switch through bottom navigation tabs: Trips, Profile, Settings.
    await tester.tap(find.byIcon(Icons.route_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(TripTrackingScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('Nefertiti Explorer'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('SplashScreen navigates to Onboarding when signed out', (
    tester,
  ) async {
    final authRepo = _TestAuthRepository();
    await tester.pumpWidget(
      MyApp(
        authRepository: authRepo,
        profileRepository: LocalProfileRepository(),
        tripRepository: LocalTripRepository(),
        initialRoute: RouteName.splash,
      ),
    );
    expect(find.byType(SplashScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });
}
