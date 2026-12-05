import 'package:cj_jewellers/app/commons/all.dart';
import 'package:flutter/material.dart';

import 'app_images.dart';

/// CJ Jewellers logo mark (ring + diamond + CJ asset).
class CjLogoMark extends StatelessWidget {
  const CjLogoMark({
    super.key,
    this.size = 170,
    this.showSparkles = true, // kept for call-site compatibility
  });

  final double size;
  final bool showSparkles;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/app_icon_big_transparent.png',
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

class CjLogoHome extends StatelessWidget {
  const CjLogoHome({
    super.key,
    this.size = 170,
    this.showSparkles = true, // kept for call-site compatibility
  });

  final double size;
  final bool showSparkles;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/app_icon_big_transparent.png',
      width: size,
      height: size,
      color: AppColor.cream,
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

