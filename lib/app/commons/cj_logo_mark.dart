import 'package:flutter/material.dart';

import 'app_images.dart';

/// CJ Jewellers logo mark (ring + diamond + CJ asset).
class CjLogoMark extends StatelessWidget {
  const CjLogoMark({
    super.key,
    this.size = 160,
    this.showSparkles = true, // kept for call-site compatibility
  });

  final double size;
  final bool showSparkles;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AppImages.splashLogoMark,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => SizedBox(
        width: size,
        height: size,
        child: Icon(
          Icons.diamond_outlined,
          size: size * 0.45,
          color: const Color(0xFF955B4B),
        ),
      ),
    );
  }
}
