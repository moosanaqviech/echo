import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'services/preferences_service.dart';
import 'theme/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (FirebaseAuth.instance.currentUser == null) {
    await FirebaseAuth.instance.signInAnonymously();
  }

  final onboardingComplete = await PreferencesService().isOnboardingComplete();

  runApp(ProviderScope(
    child: EchoApp(showOnboarding: !onboardingComplete),
  ));
}

class EchoApp extends StatelessWidget {
  final bool showOnboarding;
  const EchoApp({super.key, required this.showOnboarding});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Echo',
        debugShowCheckedModeBanner: false,
        theme: EchoTheme.light,
        home: showOnboarding ? const OnboardingScreen() : const HomeScreen(),
      );
}