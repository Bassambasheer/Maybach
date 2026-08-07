import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maybach/core/constants/app_strings.dart';

class ActiveButton extends StatefulWidget {
  final bool isActive;
  final bool isLoading;
  final VoidCallback onPressed;

  const ActiveButton({
    super.key,
    required this.isActive,
    this.isLoading = false,
    required this.onPressed,
  });

  @override
  State<ActiveButton> createState() => _ActiveButtonState();
}

class _ActiveButtonState extends State<ActiveButton> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    if (widget.isActive && !widget.isLoading) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant ActiveButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !widget.isLoading && !oldWidget.isActive) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isActive || widget.isLoading) {
      _pulseController.stop();
      _pulseController.animateTo(0.0, duration: const Duration(milliseconds: 300));
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.isLoading ? null : widget.onPressed,
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          final isSecuredActive = widget.isActive && !widget.isLoading;
          return Stack(
            alignment: Alignment.center,
            children: [
              if (isSecuredActive)
                Container(
                  width: 140 * _pulseAnimation.value,
                  height: 140 * _pulseAnimation.value,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1 * (1.5 - _pulseAnimation.value)),
                  ),
                ),
              if (isSecuredActive)
                Container(
                  width: 110 * _pulseAnimation.value,
                  height: 110 * _pulseAnimation.value,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3 * (1.5 - _pulseAnimation.value)),
                      width: 2,
                    ),
                  ),
                ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.isActive ? Theme.of(context).scaffoldBackgroundColor : Theme.of(context).colorScheme.surface,
                  border: Border.all(
                    color: widget.isLoading
                        ? Colors.transparent
                        : (widget.isActive ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2)),
                    width: 2,
                  ),
                  boxShadow: isSecuredActive
                      ? [
                          BoxShadow(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                            blurRadius: 30,
                            spreadRadius: 10,
                          ),
                        ]
                      : [],
                ),
                child: Center(
                  child: Opacity(
                    opacity: widget.isLoading ? 0.6 : 1.0,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          widget.isActive ? Icons.diamond_rounded : Icons.diamond_outlined,
                          color: widget.isActive ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                          size: 36,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.isActive ? AppStrings.active : AppStrings.goActive,
                          style: GoogleFonts.outfit(
                            color: widget.isActive ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (widget.isLoading)
                SizedBox(
                  width: 120,
                  height: 120,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
