import 'package:flutter/material.dart';

class AnimatedActiveBadge extends StatefulWidget {
  const AnimatedActiveBadge({super.key});

  @override
  State<AnimatedActiveBadge> createState() => _AnimatedActiveBadgeState();
}

class _AnimatedActiveBadgeState extends State<AnimatedActiveBadge> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    
    _animation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          margin: const EdgeInsets.only(right: 16),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFD4AF37).withValues(alpha: 0.5), // Gold
              width: 2,
            ),
          ),
          child: Center(
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: const Color(0xFFD4AF37), // Solid Gold
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.6),
                    blurRadius: 10 * _animation.value,
                    spreadRadius: 2 * _animation.value,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
