import 'package:flutter/material.dart';

class EmptyStateIllustration extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool showPulse;

  const EmptyStateIllustration({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.showPulse = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (showPulse)
          _PulsingIcon(icon: icon)
        else
          Icon(icon, size: 80, color: Theme.of(context).colorScheme.primary.withOpacity(0.5)),
        const SizedBox(height: 24),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _PulsingIcon extends StatefulWidget {
  final IconData icon;
  const _PulsingIcon({required this.icon});

  @override
  State<_PulsingIcon> createState() => _PulsingIconState();
}

class _PulsingIconState extends State<_PulsingIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 100 + (30 * _controller.value),
              height: 100 + (30 * _controller.value),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary.withOpacity(1.0 - _controller.value),
                  width: 2,
                ),
              ),
            ),
            Icon(widget.icon, size: 60, color: Theme.of(context).colorScheme.primary),
          ],
        );
      },
    );
  }
}
