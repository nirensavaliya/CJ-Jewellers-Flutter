import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import '../commons/all.dart';
import '../commons/cj_logo_mark.dart';

class Loading {
  static void init() {
    EasyLoading.instance
      ..displayDuration = const Duration(milliseconds: 2000)
      ..loadingStyle = EasyLoadingStyle.custom
      ..indicatorWidget = const ZLogoLoader()
      ..indicatorSize = 92.0
      ..backgroundColor = Colors.transparent
      ..indicatorColor = AppColor.gold
      ..progressColor = AppColor.gold
      ..textColor = AppColor.navy
      ..maskColor = AppColor.navy.withOpacity(0.15)
      ..boxShadow = []
      ..userInteractions = false
      ..dismissOnTap = false;
  }

  static void show() {
    EasyLoading.show(
      maskType: EasyLoadingMaskType.custom,
      dismissOnTap: false,
    );
  }

  static void dismiss() {
    EasyLoading.dismiss();
  }
}

class ZLogoLoader extends StatefulWidget {
  const ZLogoLoader({super.key});

  @override
  State<ZLogoLoader> createState() => _ZLogoLoaderState();
}

class _ZLogoLoaderState extends State<ZLogoLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 92,
      height: 92,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final pulse = 1 + 0.04 * math.sin(_controller.value * 2 * math.pi);

          return Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _LoaderRingPainter(progress: _controller.value),
                ),
              ),
              Transform.scale(
                scale: pulse,
                child: Container(
                  width: 62,
                  height: 62,
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColor.cream,
                    border: Border.all(color: AppColor.gold, width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColor.gold.withOpacity(0.35),
                        blurRadius: 14,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: const CjLogoMark(size: 40, showSparkles: false),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LoaderRingPainter extends CustomPainter {
  _LoaderRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColor.gold.withOpacity(0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    canvas.drawArc(
      rect,
      progress * 2 * math.pi,
      1.9,
      false,
      Paint()
        ..shader = AppColor.goldGradient.createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _LoaderRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
