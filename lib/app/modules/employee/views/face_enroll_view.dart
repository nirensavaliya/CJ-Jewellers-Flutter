import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:cj_jewellers/app/commons/app_color.dart';
import 'package:cj_jewellers/app/commons/font_family.dart';
import 'package:cj_jewellers/app/modules/employee/controllers/face_enroll_controller.dart';

import '../../../commons/font_size.dart';

class FaceEnrollView extends GetView<FaceEnrollController> {
  const FaceEnrollView({super.key});

  static const double _sidePad = 20;
  static const double _topPad = 16;
  static const double _bottomPad = 20;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FaceEnrollController>(
      builder: (c) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              elevation: 0,
              scrolledUnderElevation: 0,
              surfaceTintColor: Colors.transparent,
              backgroundColor: AppColor.navy,
              automaticallyImplyLeading: false,
              centerTitle: true,
              titleSpacing: 0,
              toolbarHeight: 60,
              shadowColor: AppColor.navy.withOpacity(0.45),
              leading: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Get.back(),
                child: Container(
                  margin: const EdgeInsets.only(left: 14, top: 10, bottom: 10),
                  decoration: BoxDecoration(
                    color: AppColor.primary,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColor.gold.withOpacity(0.40)),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              title: Text(
                c.employeeName,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: FontFamily.semiBold,
                  fontSize: FontSize.s18,
                  color: Colors.white,
                ),
              ),
            ),
            body: ColoredBox(
              color: Colors.black.withOpacity(0.92),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    _sidePad,
                    _topPad,
                    _sidePad,
                    _bottomPad,
                  ),
                  child: Column(
                    children: [
                      Text(
                        c.isVerifyMode
                            ? 'Face verification'
                            : 'Face enrollment',
                        style: TextStyle(
                          fontFamily: FontFamily.semiBold,
                          fontSize: 20,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        c.isVerifyMode
                            ? 'Look straight at the camera and hold still'
                            : 'Look straight, then slowly circle your head to light all the dots',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.65),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Expanded(
                        child: Center(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final side = math.min(
                                math.min(
                                  constraints.maxWidth,
                                  constraints.maxHeight,
                                ),
                                300.0,
                              );
                              return SizedBox(
                                width: side,
                                height: side,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    FaceScanRing(
                                      size: side,
                                      filled: c.filledSectors,
                                      activeIndex: c.scanCompleted ? -1 : c.lastSector,
                                      completed: c.scanCompleted,
                                      faceInCircle: c.faceInCircle,
                                    ),
                                    // _ScanDotsRing(
                                    //   size: side,
                                    //   filled: c.filledSectors,
                                    //   activeIndex:
                                    //       c.scanCompleted ? -1 : c.lastSector,
                                    //   completed: c.scanCompleted,
                                    // ),
                                    Container(
                                      width: side * 0.78,
                                      height: side * 0.78,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: c.scanCompleted
                                              ? const Color(0xFF2E9E5B)
                                              : AppColor.gold.withOpacity(0.7),
                                          width: 2.5,
                                        ),
                                      ),
                                      child: ClipOval(
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            if (c.cameraReady &&
                                                c.cameraController != null &&
                                                c.cameraController!
                                                    .value.isInitialized)
                                              _CameraPreviewCover(
                                                controller:
                                                    c.cameraController!,
                                              )
                                            else
                                              const ColoredBox(
                                                color: Colors.black,
                                              ),
                                            ColoredBox(
                                              color: Colors.black
                                                  .withOpacity(0.12),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (!c.isVerifyMode) ...[
                        FaceDirectionProgress(filled: c.filledSectors),
                        const SizedBox(height: 14),
                      ],
                      Text(
                        c.statusText,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: FontFamily.semiBold,
                          fontSize: 17,
                          color: c.scanCompleted
                              ? const Color(0xFF2E9E5B)
                              : Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: c.scanCompleted
                                ? const Color(0xFF2E9E5B).withOpacity(0.55)
                                : Colors.white.withOpacity(0.12),
                          ),
                        ),
                        child: Text(
                          c.bottomMessage,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.35,
                            color: Colors.white.withOpacity(0.88),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _CircleBtn(
                              icon: c.torchOn
                                  ? Icons.flash_on_rounded
                                  : Icons.flash_off_rounded,
                              onTap: c.toggleTorch,
                            ),
                            if (c.isProcessing)
                              const SizedBox(
                                width: 28,
                                height: 28,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColor.gold,
                                ),
                              )
                            else
                              const SizedBox(width: 28),
                            _CircleBtn(
                              icon: Icons.cameraswitch_rounded,
                              onTap: c.flipCamera,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}


class FaceScanRing extends StatelessWidget {
  const FaceScanRing({
    super.key,
    required this.size,
    required this.filled,
    required this.activeIndex,
    required this.completed,
    required this.faceInCircle,
  });

  final double size;
  final List<bool> filled;
  final int activeIndex;
  final bool completed;
  final bool faceInCircle;

  @override
  Widget build(BuildContext context) {
    // 0 = orange (no face), 1 = normal. Gives a smooth colour change.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: faceInCircle || completed ? 1 : 0),
      duration: const Duration(milliseconds: 250),
      builder: (context, t, _) => CustomPaint(
        size: Size.square(size),
        painter: _ScanLinesPainter(
          filled: filled,
          activeIndex: faceInCircle ? activeIndex : -1,
          completed: completed,
          insideAmount: t,
        ),
      ),
    );
  }
}

class _ScanLinesPainter extends CustomPainter {
  _ScanLinesPainter({
    required this.filled,
    required this.activeIndex,
    required this.completed,
    required this.insideAmount,
  });

  final List<bool> filled;
  final int activeIndex;
  final bool completed;
  final double insideAmount;

  static const int _lineCount = 100;
  static const Color _green = Color(0xFF22C58B);
  static const Color _orange = Color(0xFFFF8A1F);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final side = size.width;
    final sectors = filled.length;

    final paint = Paint()
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < _lineCount; i++) {
      final fraction = (i + 0.5) / _lineCount;
      final angle = fraction * 2 * math.pi;
      // Same mapping as the controller: math angle, y up.
      final direction = Offset(math.cos(angle), -math.sin(angle));

      final sector = sectors == 0 ? -1 : (fraction * sectors).floor();
      final isFilled = completed || (sector >= 0 && filled[sector]);
      final isActive = !completed && sector == activeIndex;

      final insideColor = isFilled
          ? _green
          : Colors.white.withOpacity(isActive ? 0.85 : 0.30);
      paint.color = Color.lerp(_orange, insideColor, insideAmount)!;

      final inner = side * 0.415;
      final outer = side * (isFilled || isActive ? 0.495 : 0.475);

      canvas.drawLine(
        center + direction * inner,
        center + direction * outer,
        paint,
      );
    }
  }

  // The controller changes the same list in place, so always repaint.
  @override
  bool shouldRepaint(_ScanLinesPainter oldDelegate) => true;
}

class FaceDirectionProgress extends StatelessWidget {
  const FaceDirectionProgress({super.key, required this.filled});

  final List<bool> filled;

  // Sector index -> weight. Diagonal sectors are shared by two directions.
  static const Map<String, Map<int, double>> _directions = {
    'Left': {4: 0.5, 5: 1, 6: 1, 7: 0.5},
    'Right': {10: 0.5, 11: 1, 0: 1, 1: 0.5},
    'Top': {1: 0.5, 2: 1, 3: 1, 4: 0.5},
    'Bottom': {7: 0.5, 8: 1, 9: 1, 10: 0.5},
  };

  double _progress(Map<int, double> weights) {
    var done = 0.0;
    weights.forEach((sector, weight) {
      if (filled[sector]) done += weight;
    });
    return done / 3; // weights of each direction add up to 3
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final entry in _directions.entries)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: _Bar(label: entry.key, value: _progress(entry.value)),
            ),
          ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF22C58B);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value),
      duration: const Duration(milliseconds: 250),
      builder: (context, v, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: value >= 1 ? green : Colors.white.withOpacity(0.75),
            ),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: v,
              minHeight: 6,
              color: green,
              backgroundColor: Colors.white.withOpacity(0.15),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${(v * 100).round()}%',
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanDotsRing extends StatelessWidget {
  const _ScanDotsRing({
    required this.size,
    required this.filled,
    required this.activeIndex,
    required this.completed,
  });

  final double size;
  final List<bool> filled;
  final int activeIndex;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.46;
    final center = Offset(size / 2, size / 2);
    final n = filled.length;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: List.generate(n, (i) {
          // Sector i covers [i, i+1) * 360/n degrees (math angle, y up), the
          // same mapping the controller uses for the head pose.
          final angle = (i + 0.5) * 2 * math.pi / n;
          final dx = math.cos(angle) * radius;
          final dy = -math.sin(angle) * radius;
          final isFilled = completed || filled[i];
          final active = !completed && i == activeIndex;
          const dotSize = 11.0;
          final d = active ? dotSize + 4 : dotSize;
          const green = Color(0xFF2E9E5B);

          return Positioned(
            left: center.dx + dx - d / 2,
            top: center.dy + dy - d / 2,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: d,
              height: d,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isFilled
                    ? (completed ? green : AppColor.gold)
                    : Colors.white.withOpacity(0.22),
                border: Border.all(
                  color: active ? Colors.white : Colors.white.withOpacity(0.35),
                  width: active ? 2 : 1,
                ),
                boxShadow: isFilled
                    ? [
                        BoxShadow(
                          color: (completed ? green : AppColor.gold)
                              .withOpacity(0.45),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _CameraPreviewCover extends StatelessWidget {
  const _CameraPreviewCover({required this.controller});

  final CameraController controller;

  @override
  Widget build(BuildContext context) {
    final preview = controller.value.previewSize;
    if (preview == null) return CameraPreview(controller);

    return LayoutBuilder(
      builder: (context, constraints) {
        final previewW = preview.height;
        final previewH = preview.width;
        final scale = math.max(
          constraints.maxWidth / previewW,
          constraints.maxHeight / previewH,
        );

        return ClipRect(
          child: OverflowBox(
            maxWidth: previewW * scale,
            maxHeight: previewH * scale,
            child: SizedBox(
              width: previewW,
              height: previewH,
              child: CameraPreview(controller),
            ),
          ),
        );
      },
    );
  }
}

class _CircleBtn extends StatelessWidget {
  const _CircleBtn({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(0.12),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 52,
          height: 52,
          child: Icon(icon, color: Colors.white, size: 26),
        ),
      ),
    );
  }
}
