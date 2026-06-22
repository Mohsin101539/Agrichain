import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class StaggerList extends StatelessWidget {
  final Widget child;
  final int index;
  final Duration? delay;

  const StaggerList({
    super.key,
    required this.child,
    required this.index,
    this.delay,
  });

  @override
  Widget build(BuildContext context) {
    final staggerDelay = delay ?? Duration(milliseconds: 60 * index);

    return child
        .animate()
        .fadeIn(
          duration: const Duration(milliseconds: 300),
          delay: staggerDelay,
          curve: Curves.easeOut,
        )
        .slideY(
          begin: 0.15,
          end: 0,
          duration: const Duration(milliseconds: 350),
          delay: staggerDelay,
          curve: Curves.easeOutQuad,
        );
  }
}
