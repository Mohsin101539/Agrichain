import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class AgriButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? textColor;
  final bool isFullWidth;
  final IconData? icon;

  const AgriButton({
    super.key,
    required this.label,
    this.onPressed,
    this.backgroundColor,
    this.textColor,
    this.isFullWidth = true,
    this.icon,
  });

  @override
  State<AgriButton> createState() => _AgriButtonState();
}

class _AgriButtonState extends State<AgriButton> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final Color bg = widget.backgroundColor ?? AppColors.kGreen;
    final Color txt = widget.textColor ?? Colors.white;

    Widget buttonChild = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: 18, color: txt),
          const SizedBox(width: 8),
        ],
        Text(
          widget.label,
          style: AppTextStyles.bodyLarge.copyWith(
            color: txt,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );

    Widget mainWidget = GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: widget.onPressed != null
          ? () {
              HapticFeedback.mediumImpact();
              widget.onPressed!();
            }
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: widget.isFullWidth ? double.infinity : null,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
        decoration: BoxDecoration(
          color: widget.onPressed != null ? bg : AppColors.kBorder,
          borderRadius: BorderRadius.circular(12),
          boxShadow: widget.onPressed != null && !_isPressed
              ? const [
                  BoxShadow(
                    color: Color(0x05000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: buttonChild,
      ),
    );

    // Apply scale animation on press
    return mainWidget
        .animate(target: _isPressed ? 1.0 : 0.0)
        .scale(
          begin: const Offset(1.0, 1.0),
          end: const Offset(0.96, 0.96),
          duration: const Duration(milliseconds: 80),
          curve: Curves.easeInOut,
        );
  }
}
