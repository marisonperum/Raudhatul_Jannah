import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class MajelisLogoWidget extends StatelessWidget {
  final double size;
  final double? borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final bool showBorder;
  final EdgeInsetsGeometry padding;

  const MajelisLogoWidget({
    super.key,
    this.size = 48.0,
    this.borderRadius,
    this.backgroundColor = Colors.white,
    this.borderColor = AppColors.goldLuxury,
    this.showBorder = true,
    this.padding = const EdgeInsets.all(10.0),
  });

  @override
  Widget build(BuildContext context) {
    // Wadah kartu putih bersih dengan sudut melengkung dan border emas (kontras sempurna untuk logo hijau-emas)
    final radius = borderRadius ?? (size > 60 ? 24.0 : 16.0);

    return Container(
      width: size,
      height: size,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: showBorder
            ? Border.all(
                color: borderColor ?? AppColors.goldLuxury,
                width: 1.5,
              )
            : null,
        boxShadow: showBorder
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Center(
        child: Image.asset(
          'assets/images/logo_raudhatul_jannah_badge.png',
          fit: BoxFit.contain,
          alignment: Alignment.center,
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              Icons.mosque_rounded,
              size: size * 0.5,
              color: AppColors.emeraldPrimary,
            );
          },
        ),
      ),
    );
  }
}
