import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pharoh_lense/core/router/app_routes.dart';
import 'package:pharoh_lense/core/service/recognizer.dart';
import 'package:pharoh_lense/core/theme/app_colors.dart';
import 'package:pharoh_lense/core/theme/app_theme.dart';
import 'package:pharoh_lense/core/theme/cubit/theme_cubit.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/auth/login/cubit/login_state.dart';
import 'package:pharoh_lense/ui/auth/login/cubit/login_cubit.dart';
import 'package:pharoh_lense/ui/auth/model/auth_user_model.dart';
import 'package:pharoh_lense/ui/auth/repository/auth_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/repository/dashboard_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/cubit/dashboard_cubit.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/model/user_profile_model.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/repository/profile_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/screen/profile_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/cubit/profile_state.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/cubit/profile_cubit.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/repository/chat_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/repository/scanner_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/screen/chatbot_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/screen/info_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/cubit/chat_cubit.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/cubit/info_cubit.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/cubit/scanner_state.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/cubit/scanner_cubit.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/repository/settings_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/screen/settings_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/cubit/settings_cubit.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/repository/trip_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/screen/trip_details_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/screen/trip_tracking_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/cubit/trip_details_cubit.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/cubit/trips_cubit.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthUserModel? initialUser, this.failGoogle = false})
      : _current = initialUser;

  AuthUserModel? _current;
  bool failGoogle;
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
    if (failGoogle) {
      throw const AuthException('Google sign-in canceled', code: 'canceled');
    }
    _current = const AuthUserModel(
      uid: 'uid_123',
      displayName: 'Marwan Ahmed',
      email: 'marwan@example.com',
      photoUrl: null,
      providerId: 'google.com',
    );
    _controller.add(_current);
    return _current!;
  }

  @override
  Future<AuthUserModel?> signInAsGuest() async {
    _current = const AuthUserModel(
      uid: 'anon_123',
      isAnonymous: true,
      providerId: 'anonymous',
    );
    _controller.add(_current);
    return _current;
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

class FakeChatRepository implements ChatRepository {
  @override
  Stream<String> sendMessage(String prompt) async* {
    yield 'Tutankhamun ';
    yield 'ruled during the 18th Dynasty.';
  }
}

class FakeScannerRepository implements ScannerRepository {
  FakeScannerRepository({this.shouldFailInit = false});

  final bool shouldFailInit;
  bool disposed = false;

  @override
  Future<void> initialize() async {
    if (shouldFailInit) {
      throw StateError('Missing model');
    }
  }

  @override
  Future<ScanOutput?> pickAndRecognize(ImageSource source) async {
    return ScanOutput(
      photoPath: '/tmp/statue.jpg',
      matches: [RecMatch(42, 0.91)],
    );
  }

  @override
  Map<String, dynamic>? getArtifactById(int id) {
    if (id == 42) {
      return {
        'title': 'Statue of Hatshepsut',
        'period': 'New Kingdom',
        'category': 'Sculpture',
        'start_bce': -1479,
        'end_bce': -1458,
      };
    }
    return null;
  }

  @override
  void dispose() {
    disposed = true;
  }
}

void main() {
  group('Theme & Context Extension', () {
    test('ThemeCubit toggles between dark and light', () {
      final vm = ThemeCubit(initialMode: ThemeMode.dark);
      expect(vm.state, ThemeMode.dark);
      vm.toggleTheme();
      expect(vm.state, ThemeMode.light);
      vm.setThemeMode(ThemeMode.system);
      expect(vm.state, ThemeMode.system);
      vm.close();
    });

    test('Light and Dark themes provide distinct readable AppThemeColors', () {
      final lightColors = AppTheme.lightTheme.extension<AppThemeColors>()!;
      final darkColors = AppTheme.darkTheme.extension<AppThemeColors>()!;

      expect(lightColors.background, isNot(darkColors.background));
      expect(lightColors.textPrimary, isNot(lightColors.background));
      expect(darkColors.textPrimary, isNot(darkColors.background));
      expect(
        ThemeData.estimateBrightnessForColor(lightColors.textPrimary),
        Brightness.dark,
      );
      expect(
        ThemeData.estimateBrightnessForColor(darkColors.textPrimary),
        Brightness.light,
      );
    });

    testWidgets('context.colors resolves light and dark themes accurately', (
      tester,
    ) async {
      AppThemeColors? capturedLight;
      AppThemeColors? capturedDark;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          themeMode: ThemeMode.light,
          home: Builder(
            builder: (context) {
              capturedLight = context.colors;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(capturedLight, AppThemeColors.light);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          home: Builder(
            builder: (context) {
              capturedDark = context.colors;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(capturedDark, AppThemeColors.dark);
    });
  });

  group('Auth & Profile MVVM', () {
    test('UserProfileModel initials, firstName, and fromAuthUser work', () {
      const user = AuthUserModel(
        uid: 'u1',
        displayName: 'Hatshepsut Maat',
        email: 'hatshepsut@egypt.org',
      );
      final profile = UserProfileModel.fromAuthUser(user);
      expect(profile.firstName, 'Hatshepsut');
      expect(profile.initials, 'HM');
      expect(profile.isGuest, isFalse);

      final guest = UserProfileModel.guest();
      expect(guest.isGuest, isTrue);
      expect(guest.initials, 'PE');
    });

    test('LoginCubit Google sign-in syncs ProfileRepository', () async {
      final authRepo = FakeAuthRepository();
      final profileRepo = LocalProfileRepository();
      final vm = LoginCubit(
        authRepository: authRepo,
        profileRepository: profileRepo,
      );

      await vm.signInWithGoogle();
      expect(vm.state.status, LoginStatus.success);
      final synced = await profileRepo.getProfile();
      expect(synced.id, 'uid_123');
      expect(synced.name, 'Marwan Ahmed');
      expect(synced.email, 'marwan@example.com');
      await vm.close();
    });

    test('LoginCubit handles Google error cleanly', () async {
      final authRepo = FakeAuthRepository(failGoogle: true);
      final profileRepo = LocalProfileRepository();
      final vm = LoginCubit(
        authRepository: authRepo,
        profileRepository: profileRepo,
      );

      await vm.signInWithGoogle();
      expect(vm.state.status, LoginStatus.error);
      expect(vm.state.errorMessage, 'Google sign-in canceled');
      await vm.close();
    });

    test('ProfileCubit updates profile and handles sign out', () async {
      final authRepo = FakeAuthRepository(
        initialUser: const AuthUserModel(
          uid: 'uid_1',
          displayName: 'Ali Ezz',
          email: 'ali@example.com',
        ),
      );
      final profileRepo = LocalProfileRepository(
        initialProfile: const UserProfileModel(
          id: 'uid_1',
          name: 'Ali Ezz',
          email: 'ali@example.com',
        ),
      );
      final vm = ProfileCubit(
        profileRepository: profileRepo,
        authRepository: authRepo,
      );
      vm.watchProfile();
      await Future<void>.delayed(Duration.zero);
      expect(vm.state.status, ProfileStatus.loaded);
      expect(vm.state.profile?.name, 'Ali Ezz');

      final ok = await vm.updateProfile(
        name: 'Ali El-Masry',
        bio: 'Love Old Kingdom architecture',
        favoriteEra: 'Old Kingdom',
      );
      expect(ok, isTrue);
      expect(vm.state.profile?.name, 'Ali El-Masry');
      expect(vm.state.profile?.bio, 'Love Old Kingdom architecture');
      expect(vm.state.profile?.favoriteEra, 'Old Kingdom');

      await vm.signOut();
      expect(vm.state.signedOut, isTrue);
      await vm.close();
    });
  });

  group('Dashboard, TripTracker, Settings, Scanner, Info, Chat Cubits', () {
    test('TripModel clamping & TripsCubit CRUD + TripDetailsCubit', () async {
      final repo = LocalTripRepository();
      final tripsVm = TripsCubit(repo)..watchTrips();
      await Future<void>.delayed(Duration.zero);
      expect(tripsVm.state.trips, isEmpty);

      final created = await tripsVm.createTrip('Luxor Journey');
      expect(created, isNotNull);
      expect(created!.name, 'Luxor Journey');

      final detailsVm = TripDetailsCubit(repo, created)..watchPlaces();
      await Future<void>.delayed(Duration.zero);
      await detailsVm.addPlace('Karnak Temple');
      await detailsVm.addPlace('Valley of the Kings');
      await Future<void>.delayed(Duration.zero);

      expect(detailsVm.state.places.length, 2);
      expect(detailsVm.state.progressPercent, 0);

      await detailsVm.toggleVisited(detailsVm.state.places.first);
      await Future<void>.delayed(Duration.zero);
      expect(detailsVm.state.visitedCount, 1);
      expect(detailsVm.state.progressPercent, 50);

      await detailsVm.deletePlace(detailsVm.state.places.last);
      await Future<void>.delayed(Duration.zero);
      expect(detailsVm.state.places.length, 1);
      expect(detailsVm.state.progressPercent, 100);

      await tripsVm.deleteTrip(created.id);
      await Future<void>.delayed(Duration.zero);
      expect(tripsVm.state.trips, isEmpty);

      await detailsVm.close();
      await tripsVm.close();
    });

    test('DashboardCubit merges profile name and active trip', () async {
      final profileRepo = LocalProfileRepository(
        initialProfile: const UserProfileModel(
          id: 'u1',
          name: 'Cleopatra VII',
          email: 'cleo@egypt.org',
        ),
      );
      final tripRepo = LocalTripRepository();
      await tripRepo.createTrip('Alexandria Tour');

      final vm = DashboardCubit(
        dashboardRepository: const LocalDashboardRepository(),
        profileRepository: profileRepo,
        tripRepository: tripRepo,
      )..load();
      await Future<void>.delayed(Duration.zero);

      expect(vm.state.userName, 'Cleopatra');
      expect(vm.state.activeTrip?.name, 'Alexandria Tour');
      expect(vm.state.recentPlaces.length, 2);
      await vm.close();
    });

    test('SettingsCubit loads sections for light/dark and signs out', () async {
      final authRepo = FakeAuthRepository();
      final vm = SettingsCubit(
        settingsRepository: const LocalSettingsRepository(),
        authRepository: authRepo,
      );

      vm.loadSettings(isDark: true);
      expect(vm.state.sections.length, 2);
      expect(vm.state.sections.first.actions.first.title, 'Switch to Light Theme');

      vm.loadSettings(isDark: false);
      expect(vm.state.sections.first.actions.first.title, 'Switch to Dark Theme');

      await vm.signOut();
      expect(vm.state.signedOut, isTrue);
      await vm.close();
    });

    test('ScannerCubit initializes, scans, and exposes navigation', () async {
      final repo = FakeScannerRepository();
      final vm = ScannerCubit(repo);
      await vm.initialize();
      expect(vm.state.status, ScannerStatus.ready);

      await vm.scan(ImageSource.camera);
      expect(vm.state.results.length, 1);
      expect(vm.state.pendingNavigationId, 42);
      expect(vm.artifactById(42)?['title'], 'Statue of Hatshepsut');

      vm.consumeNavigation();
      expect(vm.state.pendingNavigationId, isNull);
      await vm.close();
      expect(repo.disposed, isTrue);
    });

    test('InfoCubit loads artifact from route arguments', () async {
      final vm = InfoCubit(
        lookupArtifact: (id) => id == 42
            ? {
                'title': 'Statue of Hatshepsut',
                'period': 'New Kingdom',
                'category': 'Sculpture',
                'start_bce': -1479,
                'end_bce': -1458,
              }
            : null,
      );

      await vm.loadFromArguments({'id': 42, 'score': 0.92});
      expect(vm.state.isAvailable, isTrue);
      expect(vm.state.title, 'Statue of Hatshepsut');
      expect(vm.state.dates, '1479 – 1458 BCE');
      await vm.close();
    });

    test('ChatCubit streams responses and tracks context', () async {
      final vm = ChatCubit(FakeChatRepository());
      vm.initContext({'title': 'Golden Mask of Tutankhamun'});
      expect(vm.state.artifactTitle, 'Golden Mask of Tutankhamun');

      await vm.send('Who made this?');
      expect(vm.state.isSending, isFalse);
      expect(vm.state.messages.length, 2);
      expect(vm.state.messages.last.text, 'Tutankhamun ruled during the 18th Dynasty.');
      await vm.close();
    });
  });

  group('Widget tests for screens in Light & Dark theme', () {
    testWidgets('ProfileScreen edits profile and reflects changes', (
      tester,
    ) async {
      final authRepo = FakeAuthRepository();
      final profileRepo = LocalProfileRepository(
        initialProfile: UserProfileModel.guest(),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          themeMode: ThemeMode.light,
          home: ProfileScreen(
            profileRepository: profileRepo,
            authRepository: authRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pharoh Explorer'), findsOneWidget);
      expect(find.text('Connect Google Account'), findsOneWidget);

      await tester.tap(find.text('Edit Profile'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'Khufu Builder');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Khufu Builder'), findsOneWidget);
    });

    testWidgets('SettingsScreen toggles ThemeCubit and shows About dialog', (
      tester,
    ) async {
      final authRepo = FakeAuthRepository();
      final themeVm = ThemeCubit(initialMode: ThemeMode.dark);

      await tester.pumpWidget(
        BlocProvider<ThemeCubit>.value(
          value: themeVm,
          child: BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (_, mode) => MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: mode,
              home: SettingsScreen(authRepository: authRepo),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Switch to Light Theme'), findsOneWidget);
      await tester.tap(find.text('Switch to Light Theme'));
      await tester.pumpAndSettle();

      expect(themeVm.state, ThemeMode.light);
      expect(find.text('Switch to Dark Theme'), findsOneWidget);

      await tester.tap(find.text('About Pharoh Lense'));
      await tester.pumpAndSettle();
      expect(find.text('Close'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      await themeVm.close();
    });

    testWidgets('TripTrackingScreen creates trip and opens TripDetailsScreen', (
      tester,
    ) async {
      final tripRepo = LocalTripRepository();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: TripTrackingScreen(repository: tripRepo),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No Trips Found'), findsOneWidget);
      await tester.tap(find.text('Add a Trip'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Giza Day Trip');
      await tester.tap(find.text('Create Trip'));
      await tester.pumpAndSettle();

      expect(find.byType(TripDetailsScreen), findsOneWidget);
      expect(find.text('Giza Day Trip'), findsOneWidget);
    });

    testWidgets('InfoScreen renders artifact and ChatbotScreen sends messages', (
      tester,
    ) async {
      final infoVm = InfoCubit(
        lookupArtifact: (_) => {
          'title': 'Rosetta Stone',
          'period': 'Ptolemaic',
          'category': 'Stele',
          'start_bce': -196,
          'end_bce': -196,
        },
      );
      await infoVm.loadFromArguments({'id': 1, 'score': 0.88});

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          routes: AppRoutes.routes,
          home: InfoScreen(viewModel: infoVm),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Rosetta Stone'), findsOneWidget);
      expect(find.text('Match confidence 88%'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: ChatbotScreen(repository: FakeChatRepository()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Tell me about Tut');
      await tester.tap(find.byIcon(Icons.send));
      await tester.pumpAndSettle();

      expect(find.text('Tell me about Tut'), findsOneWidget);
      expect(
        find.text('Tutankhamun ruled during the 18th Dynasty.'),
        findsOneWidget,
      );
    });
  });
}
