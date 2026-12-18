import 'package:flutter/material.dart';

/// Purely visual: translucent circle, inner ring, grid icon. Position and
/// gestures are owned by [AssistiveTouchScope].
class AssistiveTouchButton extends StatelessWidget {
  const AssistiveTouchButton({
    super.key,
    required this.isDragging,
    this.size = defaultSize,
  });

  static const double defaultSize = 56;

  final bool isDragging;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Open navigation menu',
      child: AnimatedScale(
        scale: isDragging ? 1.12 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black.withValues(alpha: isDragging ? 0.58 : 0.40),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.35),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDragging ? 0.35 : 0.18),
                blurRadius: isDragging ? 22 : 10,
                offset: Offset(0, isDragging ? 10 : 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Container(
            width: size * 0.64,
            height: size * 0.64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.18),
            ),
            child: const Icon(
              Icons.grid_view_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}
