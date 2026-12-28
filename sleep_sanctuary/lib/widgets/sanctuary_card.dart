import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class SanctuaryCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? color;
  final Color? borderColor;
  final double borderRadius;

  const SanctuaryCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.gradient,
    this.color,
    this.borderColor,
    this.borderRadius = 20,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final decoration = BoxDecoration(
      gradient: gradient,
      color: gradient == null
          ? (color ?? AppColors.cardSurface.withValues(alpha: 0.90))
          : null,
      borderRadius: radius,
      border: Border.all(
        color: borderColor ?? AppColors.borderSubtle,
      ),
    );

    if (onTap == null) {
      return Container(
        decoration: decoration,
        padding: padding,
        child: child,
      );
    }

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: Ink(
        decoration: decoration,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          splashColor: AppColors.lavender.withValues(alpha: 0.14),
          highlightColor: AppColors.lavender.withValues(alpha: 0.06),
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}
