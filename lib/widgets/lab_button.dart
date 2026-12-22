import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum LabButtonVariant { primary, secondary, danger, success }

class LabButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final LabButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;

  const LabButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = LabButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
  });

  @override
  State<LabButton> createState() => _LabButtonState();
}

class _LabButtonState extends State<LabButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  bool get _isDisabled => widget.onPressed == null || widget.isLoading;

  Color get _bgColor {
    if (_isDisabled) return AppColors.disabled;
    switch (widget.variant) {
      case LabButtonVariant.primary:
        return AppColors.primaryBlue;
      case LabButtonVariant.secondary:
        return Colors.transparent;
      case LabButtonVariant.danger:
        return AppColors.errorRed;
      case LabButtonVariant.success:
        return AppColors.successGreen;
    }
  }

  Color get _textColor {
    if (_isDisabled) return AppColors.textSecondary;
    switch (widget.variant) {
      case LabButtonVariant.primary:
        return Colors.white;
      case LabButtonVariant.secondary:
        return AppColors.textWhite;
      case LabButtonVariant.danger:
        return Colors.white;
      case LabButtonVariant.success:
        return AppColors.voidBlack;
    }
  }

  Color get _borderColor {
    if (_isDisabled) return AppColors.disabled;
    switch (widget.variant) {
      case LabButtonVariant.secondary:
        return AppColors.border;
      default:
        return Colors.transparent;
    }
  }

  void _onTapDown(_) {
    if (_isDisabled) return;
    setState(() => _isPressed = true);
    _animController.forward();
  }

  void _onTapUp(_) {
    if (_isDisabled) return;
    setState(() => _isPressed = false);
    _animController.reverse();
    widget.onPressed!();
  }

  void _onTapCancel(_) {
    if (_isDisabled) return;
    setState(() => _isPressed = false);
    _animController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    Widget button = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: 48,
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(8),
        border: widget.variant == LabButtonVariant.secondary
            ? Border.all(color: _borderColor, width: 1)
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isDisabled ? null : widget.onPressed,
          onTapDown: _onTapDown,
          onTapUp: _onTapUp,
          onTapCancel: _onTapCancel,
          borderRadius: BorderRadius.circular(8),
          child: Center(
            child: widget.isLoading
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: _textColor,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, size: 18, color: _textColor),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        widget.text,
                        style: TextStyle(
                          color: _textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );

    if (widget.isFullWidth) {
      button = SizedBox(width: double.infinity, child: button);
    }

    return ScaleTransition(scale: _scaleAnimation, child: button);
  }
}