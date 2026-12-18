import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pockaw/core/app.dart';
import 'package:pockaw/features/splash/presentation/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Preload the tiny 22KB Lottie vector composition (~5ms) so Frame 1 draws it instantly,
  // while heavy platform channels & SQLite init are deferred until after Splash mounts.
  await SplashScreen.preloadComposition();

  runApp(const ProviderScope(child: MyApp()));
}
