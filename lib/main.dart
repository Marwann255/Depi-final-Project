
import 'package:camera/camera.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:pharoh_lense/core/router/app_routes.dart';
import 'package:pharoh_lense/core/router/route_name.dart';
import 'package:pharoh_lense/core/theme/app_theme.dart';
import 'package:pharoh_lense/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase only if it hasn't been initialized.
  if (Firebase.apps.isEmpty) {
    // Android creates the default Firebase app from google-services.json before
    // Flutter starts. Let the native SDK provide that app instead of passing a
    // second set of options that can conflict with the existing native app.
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
       ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
    providerApple: kDebugMode
        ? const AppleDebugProvider()
        : const AppleAppAttestProvider(),
  );

  // Get available cameras.
  final cameras = await availableCameras();

  runApp(
    MyApp(
      camera: cameras.isEmpty ? null : cameras.first,
    ),
  );
}

class MyApp extends StatelessWidget {
  final CameraDescription? camera;

  const MyApp({
    super.key,
    required this.camera,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pharoh Lense',
      routes: AppRoutes.routes,
      initialRoute: RouteName.splash,
      theme: AppTheme.darkTheme,
    );
  }
}
