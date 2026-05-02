import 'package:flutter/material.dart';
import 'core/theme.dart';

// Screens
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/onboarding_with_flags_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/home_screen.dart';
import 'screens/lesson_view_screen.dart';
import 'screens/listening_sprint_screen.dart';
import 'screens/personalized_review_screen.dart';
import 'screens/speaking_workshop_screen.dart';
import 'screens/vocabulary_flashcards_screen.dart';
import 'screens/challenge_view_screen.dart';
import 'screens/team_sprint_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/otp_verification_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/onboarding_profile_screen.dart';
import 'screens/root_screen.dart';

import 'package:flutter/services.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.init();
  
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark, // Android: Dark icons
    statusBarBrightness: Brightness.light,    // iOS: Dark icons (for light background)
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  
  // Force apply style
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  
  runApp(const LingoVibeApp());
}

class LingoVibeApp extends StatelessWidget {
  const LingoVibeApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LingoVibe Native',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const RootScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/verify_otp': (context) => const OtpVerificationScreen(),
        '/forgot_password': (context) => const ForgotPasswordScreen(),
        '/onboarding_profile': (context) => const OnboardingProfileScreen(),
        '/onboarding_flags': (context) => const OnboardingWithFlagsScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/home': (context) => const HomeScreen(),
        '/lesson': (context) => const LessonViewScreen(),
        '/listening_sprint': (context) => const ListeningSprintScreen(),
        '/personalized_review': (context) => const PersonalizedReviewScreen(),
        '/speaking_workshop': (context) => const SpeakingWorkshopScreen(),
        '/vocabulary_flashcards': (context) => const VocabularyFlashcardsScreen(),
        '/challenge_view': (context) => const ChallengeViewScreen(),
        '/team_sprint': (context) => const TeamSprintScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}
