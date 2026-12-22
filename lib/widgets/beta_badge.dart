import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum BetaType { beta, comingSoon }

class BetaBadge extends StatelessWidget {
  final BetaType type;

  const BetaBadge({
    super.key,
    this.type = BetaType.beta,
  });

  @override
  Widget build(BuildContext context) {
    final isBeta = type == BetaType.beta;
    final color = isBeta ? AppColors.warningOrange : AppColors.textSecondary;
    final label = isBeta ? 'BETA' : 'YAKINDA';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: color.withOpacity(0.35),
          width: 0.5,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}