import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';

class CustomTripButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback onTap;

  const CustomTripButton({
    super.key,
    required this.text,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          width: double.infinity,
          height: 62,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: [colors.goldGradientStart, colors.goldGradientEnd],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: colors.onPrimary, size: 22),
                const SizedBox(width: 8),
              ],
              Text(
                text,
                style: TextStyle(
                  color: colors.onPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
