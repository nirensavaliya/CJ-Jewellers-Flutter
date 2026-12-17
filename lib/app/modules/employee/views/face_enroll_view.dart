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
            backgroundColor: AppColor.surface,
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
              leading:  GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap:() => Get.back(),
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
            body: SafeArea(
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
                      c.isVerifyMode ? 'Face verification' : 'Face enrollment',
                      style: TextStyle(
                        fontFamily: FontFamily.semiBold,
                        fontSize: 20,
                        color: AppColor.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      c.isVerifyMode
                          ? 'Keep one face in frame — we will match the enrolled employee.'
                          : 'Keep one face in frame with good light — it captures automatically.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColor.primary.withOpacity(0.55),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Camera + oval — margins on all sides via parent padding
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (c.cameraReady &&
                                c.cameraController != null &&
                                c.cameraController!.value.isInitialized)
                              _CameraPreviewCover(
                                controller: c.cameraController!,
                              )
                            else
                              const ColoredBox(color: Colors.black),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    Text(
                      c.statusText,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: FontFamily.semiBold,
                        fontSize: 16,
                        color: AppColor.primary,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Torch / flip only — capture is automatic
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
                            filled: true,
                          ),
                          if (c.isProcessing)
                            const SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColor.primary,
                              ),
                            )
                          else
                            const SizedBox(width: 28),
                          _CircleBtn(
                            icon: Icons.cameraswitch_rounded,
                            onTap: c.flipCamera,
                            filled: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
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
    this.filled = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? AppColor.primary.withOpacity(0.12) : Colors.white24,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 52,
          height: 52,
          child: Icon(icon, color: AppColor.primary, size: 26),
        ),
      ),
    );
  }
}
