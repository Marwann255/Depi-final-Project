import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';

class SectionTitle extends StatelessWidget {
  final String title;
  final VoidCallback? onTitlePressed;
  final VoidCallback? onViewAllPressed;

  const SectionTitle({
    super.key,
    required this.title,
    this.onTitlePressed,
    this.onViewAllPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = TextButton.styleFrom(
      foregroundColor: colors.primary,
      padding: const EdgeInsets.symmetric(vertical: 4),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: onTitlePressed ?? () {},
            style: style,
            child: Text(title),
          ),
        ],
      ),
    );
  }
}
