import 'package:flutter/material.dart';

/// طبقة شفافة بتخلي الكارت كله قابل للضغط (مع تأثير الـ ripple فوق الصورة).
/// لازم تتحط جوه Stack وتكون آخر عنصر فيه.
class TapOverlay extends StatelessWidget {
  final VoidCallback? onTap;
  const TapOverlay({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Material(
        color: Colors.transparent,
        child: InkWell(onTap: onTap ?? () {}),
      ),
    );
  }
}
