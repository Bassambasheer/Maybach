import 'package:flutter/material.dart';
import 'package:maybach/features/shared/pages/splash_page.dart';
import 'package:maybach/features/profile/presentation/pages/profile_setup_page.dart';
import 'package:maybach/features/nearby/presentation/pages/home_page.dart';
import 'package:maybach/features/profile/presentation/pages/profile_page.dart';
import 'package:maybach/features/nearby/presentation/pages/requests_page.dart';
import 'package:maybach/features/shared/pages/onboarding_page.dart';
import 'package:maybach/features/profile/data/models/user_model.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return _fadeRoute(const SplashPage());
      case '/onboarding':
        return _fadeRoute(const OnboardingPage());
      case '/setup':
        final user = settings.arguments as UserModel?;
        return _fadeRoute(ProfileSetupPage(existingUser: user));
      case '/home':
        return _fadeRoute(const HomePage());
      case '/profile':
        return _fadeRoute(const ProfilePage());
      case '/settings':
        // Placeholder for Settings
        return _fadeRoute(const Scaffold(body: Center(child: Text('Settings'))));
      case '/requests':
        return _fadeRoute(const RequestsPage());
      default:
        return _fadeRoute(const SplashPage());
    }
  }

  static PageRouteBuilder _fadeRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }
}
