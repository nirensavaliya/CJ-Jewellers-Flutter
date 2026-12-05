import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../commons/app_color.dart';
import '../../../commons/app_images.dart';
import '../../../commons/font_family.dart';
import '../controllers/splash_controller.dart';

/// CJ Jewellers splash — logo mark + brand text.
/// Navigation SplashController karta hai (stored login state ke hisaab se).
class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    controller; // SplashBinding se controller start karne ke liye
    return const _SplashBody();
  }
}

class _SplashBody extends StatefulWidget {
  const _SplashBody();

  @override
  State<_SplashBody> createState() => _SplashBodyState();
}

class _SplashBodyState extends State<_SplashBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColor.primary,
        body: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _BackgroundPainter()),
            SafeArea(
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  FadeTransition(
                    opacity: _controller,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.86, end: 1).animate(
                        CurvedAnimation(
                          parent: _controller,
                          curve: Curves.easeOutCubic,
                        ),
                      ),
                      child: const _Branding(),
                    ),
                  ),
                  const Spacer(flex: 3),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Branding extends StatelessWidget {
  const _Branding();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: [
            Image.asset(
              AppImages.splashLogoMark,
              width: 168,
              height: 168,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
            const SizedBox(height: 18),
            // ShaderMask(
            //   blendMode: BlendMode.srcIn,
            //   shaderCallback: (rect) => const LinearGradient(
            //     begin: Alignment.topCenter,
            //     end: Alignment.bottomCenter,
            //     colors: [
            //       Color(0xFFE8C4B0),
            //       AppColor.secondary,
            //       Color(0xFF7A4638),
            //     ],
            //   ).createShader(rect),
            //   child: Text(
            //     'CJ',
            //     style: TextStyle(
            //       fontFamily: FontFamily.semiBold,
            //       fontSize: 48,
            //       letterSpacing: 10,
            //       color: Colors.white,
            //       height: 1,
            //     ),
            //   ),
            // ),
            // const SizedBox(height: 8),
            // Text(
            //   'JEWELLERS',
            //   style: TextStyle(
            //     fontFamily: FontFamily.medium,
            //     fontSize: 15,
            //     letterSpacing: 7,
            //     color: AppColor.secondary,
            //   ),
            // ),
            // const SizedBox(height: 14),
            const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Line(),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Icon(
                    Icons.auto_awesome,
                    color: Color(0xFFE8C4B0),
                    size: 15,
                  ),
                ),
                _Line(),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'JEWELLERY BUSINESS\nMANAGEMENT',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: FontFamily.medium,
                color: AppColor.surface.withOpacity(0.88),
                fontSize: 13,
                height: 1.8,
                letterSpacing: 4.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      height: 1,
      color: AppColor.secondary.withOpacity(0.75),
    );
  }
}

/// Soft silk ribbons + dust on primary burgundy.
class _BackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    _wave(canvas, size);
    canvas.save();
    canvas.translate(size.width, size.height);
    canvas.rotate(math.pi);
    _wave(canvas, size);
    canvas.restore();
  }

  void _wave(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Rect.fromLTWH(0, 0, w * 0.45, h * 0.22);

    final ribbon = Path()
      ..moveTo(0, h * 0.145)
      ..cubicTo(w * 0.28, h * 0.11, w * 0.24, h * 0.06, w * 0.40, 0)
      ..lineTo(w * 0.36, 0)
      ..cubicTo(w * 0.22, h * 0.07, w * 0.24, h * 0.10, 0, h * 0.19)
      ..close();

    canvas.drawPath(
      ribbon,
      Paint()
        ..shader = LinearGradient(
          colors: [
            AppColor.secondary.withOpacity(0.55),
            const Color(0xFFE8C4B0).withOpacity(0.45),
            AppColor.secondary.withOpacity(0.35),
          ],
        ).createShader(rect),
    );

    final thin = Path()
      ..moveTo(0, h * 0.13)
      ..cubicTo(w * 0.24, h * 0.10, w * 0.18, h * 0.05, w * 0.34, 0);

    canvas.drawPath(
      thin,
      Paint()
        ..color = const Color(0xFFE8C4B0).withOpacity(0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    final random = math.Random(7);
    final dust = Paint();
    for (var i = 0; i < 140; i++) {
      final t = random.nextDouble();
      final x = w * 0.5 * t + random.nextDouble() * 30;
      final y = h * 0.17 * (1 - t) + (random.nextDouble() - 0.5) * 60;
      dust.color =
          const Color(0xFFE8C4B0).withOpacity(random.nextDouble() * 0.45);
      canvas.drawCircle(Offset(x, y), random.nextDouble() * 1.1, dust);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
