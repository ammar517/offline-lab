import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class PanelCard extends StatefulWidget {
  final String? title;
  final IconData? titleIcon;
  final Widget child;
  final String? statusText;
  final Color? statusColor;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;

  const PanelCard({
    super.key,
    this.title,
    this.titleIcon,
    required this.child,
    this.statusText,
    this.statusColor,
    this.onTap,
    this.padding,
  });

  @override
  State<PanelCard> createState() => _PanelCardState();
}

class _PanelCardState extends State<PanelCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onTapDown(_) {
    if (widget.onTap == null) return;
    setState(() => _isPressed = true);
    _animController.forward();
  }

  void _onTapUp(_) {
    if (widget.onTap == null) return;
    setState(() => _isPressed = false);
    _animController.reverse();
    widget.onTap!();
  }

  void _onTapCancel(_) {
    if (widget.onTap == null) return;
    setState(() => _isPressed = false);
    _animController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    Widget card = Container(
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isPressed ? AppColors.primaryBlue : AppColors.border,
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.title != null) _buildHeader(),
          Padding(
            padding: widget.padding ?? const EdgeInsets.all(16),
            child: widget.child,
          ),
        ],
      ),
    );

    if (widget.onTap != null) {
      card = GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: card,
        ),
      );
    }

    return card;
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: Row(
        children: [
          if (widget.titleIcon != null) ...[
            Icon(widget.titleIcon, size: 18, color: AppColors.primaryBlue),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              widget.title!,
              style: const TextStyle(
                color: AppColors.textWhite,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (widget.statusText != null) _buildStatusBadge(),
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: widget.statusColor ?? AppColors.successGreen,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          widget.statusText!,
          style: TextStyle(
            color: widget.statusColor ?? AppColors.successGreen,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}