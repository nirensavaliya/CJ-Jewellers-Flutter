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
                        'Move face: Top → Right → Bottom → Left → Center',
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
                                    _ScanDotsRing(
                                      size: side,
                                      filledCount: c.filledDots,
                                      activeIndex: c.scanCompleted
                                          ? -1
                                          : c.scanStep.clamp(
                                              0,
                                              FaceEnrollController
                                                      .totalScanSteps -
                                                  1,
                                            ),
                                      completed: c.scanCompleted,
                                    ),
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

class _ScanDotsRing extends StatelessWidget {
  const _ScanDotsRing({
    required this.size,
    required this.filledCount,
    required this.activeIndex,
    required this.completed,
  });

  final double size;
  final int filledCount;
  final int activeIndex;
  final bool completed;

  // Top → Right → Bottom → Left → Center (near top-right)
  static const _angles = <double>[
    -math.pi / 2,
    0,
    math.pi / 2,
    math.pi,
    -math.pi / 4,
  ];

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.46;
    final center = Offset(size / 2, size / 2);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: List.generate(FaceEnrollController.totalScanSteps, (i) {
          final angle = _angles[i];
          final dx = math.cos(angle) * radius;
          final dy = math.sin(angle) * radius;
          final filled = completed || i < filledCount;
          final active = !completed && i == activeIndex;
          const dotSize = 12.0;

          return Positioned(
            left: center.dx + dx - (dotSize / 2) - (active ? 2 : 0),
            top: center.dy + dy - (dotSize / 2) - (active ? 2 : 0),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: active ? dotSize + 4 : dotSize,
              height: active ? dotSize + 4 : dotSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled || active
                    ? (completed
                        ? const Color(0xFF2E9E5B)
                        : AppColor.gold)
                    : Colors.white.withOpacity(0.22),
                border: Border.all(
                  color: active
                      ? Colors.white
                      : Colors.white.withOpacity(0.35),
                  width: active ? 2 : 1,
                ),
                boxShadow: active || filled
                    ? [
                        BoxShadow(
                          color: (completed
                                  ? const Color(0xFF2E9E5B)
                                  : AppColor.gold)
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
