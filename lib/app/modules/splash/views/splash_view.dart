import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../commons/app_color.dart';
import '../../../commons/app_images.dart';
import '../../../commons/font_family.dart';
import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    controller;
    return const _SplashBody();
  }
}

class _SplashBody extends StatefulWidget {
  const _SplashBody();

  @override
  State<_SplashBody> createState() => _SplashBodyState();
}

class _SplashBodyState extends State<_SplashBody>
    with TickerProviderStateMixin {
  late final AnimationController _intro;
  late final AnimationController _loop;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..forward();
    _loop = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _intro.dispose();
    _loop.dispose();
    super.dispose();
  }

  Animation<double> _step(double a, double b, [Curve c = Curves.easeOut]) =>
      CurvedAnimation(parent: _intro, curve: Interval(a, b, curve: c));

  Widget _reveal(Animation<double> anim, Widget child) => FadeTransition(
    opacity: anim,
    child: SlideTransition(
      position: Tween(begin: const Offset(0, 0.5), end: Offset.zero)
          .animate(anim),
      child: child,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.2),
                  radius: 1.1,
                  colors: [AppColor.surface, AppColor.card, AppColor.dustyRose],
                  stops: [0.35, 0.75, 1.0],
                ),
              ),
            ),
            IgnorePointer(
              child: CustomPaint(painter: _SparklePainter(_loop)),
            ),
            SafeArea(
              child: Column(
                children: [
                  const Spacer(flex: 4),
                  _buildLogo(),
                  const SizedBox(height: 34),
                  _reveal(
                    _step(0.40, 0.75),
                    Text(
                      'CJ JEWELLERS',
                      style: TextStyle(
                        fontFamily: FontFamily.semiBold,
                        fontSize: 22,
                        letterSpacing: 6,
                        color: AppColor.heading,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _reveal(_step(0.55, 0.85), _divider()),
                  const SizedBox(height: 14),
                  _reveal(
                    _step(0.65, 1.0),
                    Text(
                      'Jewellery Business Management',
                      style: TextStyle(
                        fontFamily: FontFamily.medium,
                        fontSize: 13,
                        letterSpacing: 0.8,
                        color: AppColor.primary,
                      ),
                    ),
                  ),
                  const Spacer(flex: 4),
                  // Padding(
                  //   padding: const EdgeInsets.only(bottom: 32),
                  //   child: SizedBox(
                  //     width: 120,
                  //     child: LinearProgressIndicator(
                  //       minHeight: 2.5,
                  //       borderRadius: BorderRadius.circular(4),
                  //       color: AppColor.secondary,
                  //       backgroundColor: AppColor.dustyRose.withOpacity(0.5),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return FadeTransition(
      opacity: _step(0.0, 0.45),
      child: ScaleTransition(
        scale: Tween(begin: 0.7, end: 1.0)
            .animate(_step(0.0, 0.6, Curves.easeOutBack)),
        child: SizedBox(
          width: 270,
          height: 270,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // ghoomti ring + diamond
              RotationTransition(
                turns: _loop,
                child: CustomPaint(
                  size: const Size(260, 260),
                  painter: _RingPainter(),
                ),
              ),
              // logo par shine
              AnimatedBuilder(
                animation: _loop,
                child: Image.asset(
                  AppImages.splashLogoMark,
                  width: 200,
                  height: 200,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
                builder: (_, child) {
                  final x = -2.0 + _loop.value * 4.0;
                  return ShaderMask(
                    blendMode: BlendMode.srcATop,
                    shaderCallback: (rect) => LinearGradient(
                      begin: Alignment(x - 0.4, -0.4),
                      end: Alignment(x + 0.4, 0.4),
                      colors: [
                        Colors.white.withOpacity(0),
                        Colors.white.withOpacity(0.85),
                        Colors.white.withOpacity(0),
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ).createShader(rect),
                    child: child,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _divider() {
    Widget line() => Container(
      width: 44,
      height: 1,
      color: AppColor.secondary.withOpacity(0.6),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        line(),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Icon(Icons.diamond_outlined,
              size: 16, color: AppColor.secondary),
        ),
        line(),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 6;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..shader = SweepGradient(
          colors: [
            AppColor.secondary.withOpacity(0),
            AppColor.secondary,
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    final d = Offset(c.dx + r, c.dy);
    final diamond = Path()
      ..moveTo(d.dx, d.dy - 6)
      ..lineTo(d.dx + 5, d.dy)
      ..lineTo(d.dx, d.dy + 6)
      ..lineTo(d.dx - 5, d.dy)
      ..close();
    canvas.drawPath(diamond, Paint()..color = AppColor.primary);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.t) : super(repaint: t);

  final Animation<double> t;

  // x, y (screen ka fraction), size, delay
  static const _stars = [
    [0.14, 0.12, 9.0, 0.0],
    [0.82, 0.16, 13.0, 0.35],
    [0.90, 0.46, 7.0, 0.7],
    [0.08, 0.52, 11.0, 0.55],
    [0.22, 0.78, 8.0, 0.2],
    [0.76, 0.74, 10.0, 0.85],
    [0.52, 0.08, 6.0, 0.5],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in _stars) {
      final glow = math.sin(((t.value * 2 + s[3]) % 1.0) * math.pi);
      final o = Offset(size.width * s[0], size.height * s[1]);
      final r = s[2] * (0.4 + 0.6 * glow);
      final path = Path()
        ..moveTo(o.dx, o.dy - r)
        ..quadraticBezierTo(o.dx, o.dy, o.dx + r, o.dy)
        ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy + r)
        ..quadraticBezierTo(o.dx, o.dy, o.dx - r, o.dy)
        ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy - r);
      canvas.drawPath(
        path,
        Paint()..color = AppColor.secondary.withOpacity(0.15 + 0.6 * glow),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) => false;
}