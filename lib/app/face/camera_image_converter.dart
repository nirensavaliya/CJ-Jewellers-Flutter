import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Size;

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

/// Camera frame → ML Kit InputImage.
/// Android YUV_420 frames are converted to NV21, same as Trackora.
InputImage? inputImageFromCameraImage({
  required CameraImage image,
  required CameraController controller,
  required int sensorOrientation,
}) {
  final rotation = rotationFromCamera(controller, sensorOrientation);
  if (rotation == null) return null;

  if (Platform.isIOS) {
    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format != InputImageFormat.bgra8888 || image.planes.isEmpty) {
      return null;
    }
    final plane = image.planes.first;
    return InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format!,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
  }

  final bytes = androidNv21Bytes(image);
  if (bytes == null) return null;

  return InputImage.fromBytes(
    bytes: bytes,
    metadata: InputImageMetadata(
      size: Size(image.width.toDouble(), image.height.toDouble()),
      rotation: rotation,
      format: InputImageFormat.nv21,
      bytesPerRow: image.width,
    ),
  );
}

Uint8List? androidNv21Bytes(CameraImage image) {
  final width = image.width;
  final height = image.height;
  final ySize = width * height;
  final expectedSize = ySize + ySize ~/ 2;

  if (image.planes.isEmpty) return null;

  if (image.planes.length == 1) {
    final plane = image.planes.first;
    if (plane.bytes.length >= expectedSize) {
      return Uint8List.fromList(plane.bytes.sublist(0, expectedSize));
    }
    return null;
  }

  final yPlane = image.planes[0];

  if (image.planes.length == 2) {
    final uvPlane = image.planes[1];
    final nv21 = Uint8List(expectedSize);

    var yOut = 0;
    for (var row = 0; row < height; row++) {
      final start = row * yPlane.bytesPerRow;
      nv21.setRange(yOut, yOut + width, yPlane.bytes, start);
      yOut += width;
    }

    final uvHeight = height ~/ 2;
    final uvPixelStride = uvPlane.bytesPerPixel ?? 2;
    var uvOut = ySize;
    for (var row = 0; row < uvHeight; row++) {
      final rowStart = row * uvPlane.bytesPerRow;
      for (var col = 0; col < width; col += uvPixelStride) {
        if (uvOut + 1 >= nv21.length) break;
        nv21[uvOut++] = uvPlane.bytes[rowStart + col];
        nv21[uvOut++] = uvPlane.bytes[rowStart + col + 1];
      }
    }

    return nv21;
  }

  if (image.planes.length < 3) return null;

  final uPlane = image.planes[1];
  final vPlane = image.planes[2];
  final nv21 = Uint8List(expectedSize);

  var out = 0;
  for (var row = 0; row < height; row++) {
    final start = row * yPlane.bytesPerRow;
    nv21.setRange(out, out + width, yPlane.bytes, start);
    out += width;
  }

  final uvHeight = height ~/ 2;
  final uvWidth = width ~/ 2;
  final uRowStride = uPlane.bytesPerRow;
  final vRowStride = vPlane.bytesPerRow;
  final uPixelStride = uPlane.bytesPerPixel ?? 1;
  final vPixelStride = vPlane.bytesPerPixel ?? 1;

  var uvIndex = ySize;
  for (var row = 0; row < uvHeight; row++) {
    for (var col = 0; col < uvWidth; col++) {
      final uIndex = row * uRowStride + col * uPixelStride;
      final vIndex = row * vRowStride + col * vPixelStride;
      if (uvIndex + 1 >= nv21.length) break;
      nv21[uvIndex++] = vPlane.bytes[vIndex];
      nv21[uvIndex++] = uPlane.bytes[uIndex];
    }
  }

  return nv21;
}

InputImageRotation? rotationFromCamera(
  CameraController controller,
  int sensorOrientation,
) {
  if (Platform.isIOS) {
    return InputImageRotationValue.fromRawValue(sensorOrientation);
  }

  var rotationCompensation =
      _orientations[controller.value.deviceOrientation] ?? 0;
  if (controller.description.lensDirection == CameraLensDirection.front) {
    rotationCompensation = (sensorOrientation + rotationCompensation) % 360;
  } else {
    rotationCompensation =
        (sensorOrientation - rotationCompensation + 360) % 360;
  }
  return InputImageRotationValue.fromRawValue(rotationCompensation);
}

Size orientedImageSize(CameraImage image, InputImageRotation rotation) {
  switch (rotation) {
    case InputImageRotation.rotation90deg:
    case InputImageRotation.rotation270deg:
      return Size(image.height.toDouble(), image.width.toDouble());
    case InputImageRotation.rotation0deg:
    case InputImageRotation.rotation180deg:
      return Size(image.width.toDouble(), image.height.toDouble());
  }
}

const _orientations = {
  DeviceOrientation.portraitUp: 0,
  DeviceOrientation.landscapeLeft: 90,
  DeviceOrientation.portraitDown: 180,
  DeviceOrientation.landscapeRight: 270,
};
