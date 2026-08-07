import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maybach/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:maybach/features/profile/presentation/bloc/profile_state.dart';
import 'package:maybach/features/profile/presentation/bloc/profile_event.dart';
import 'package:maybach/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:maybach/features/settings/presentation/bloc/settings_state.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();

    // Trigger profile load immediately
    context.read<ProfileBloc>().add(LoadProfile());

    // Navigate based on profile and onboarding status after 3 seconds
    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      final profileState = context.read<ProfileBloc>().state;
      if (profileState is ProfileLoaded) {
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        final settingsState = context.read<SettingsBloc>().state;
        final hasSeenOnboarding = settingsState is SettingsLoaded &&
            settingsState.settings.hasSeenOnboarding;
            
        if (hasSeenOnboarding) {
          Navigator.pushReplacementNamed(context, '/setup');
        } else {
          Navigator.pushReplacementNamed(context, '/onboarding');
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.diamond_outlined, // Luxury icon
                    size: 64,
                    color: Theme.of(context).colorScheme.primary, // Gold
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  'MAYBACH',
                  style: GoogleFonts.outfit(
                    fontSize: 40,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 8,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'LUXURY CONNECTIONS',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 4,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), // Silver
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
