import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

/// Face detect + 512-d embedding (ArcFace / face_512.tflite).
/// RegisterEmployeeFace API exactly 512 values expect karti hai.
class FaceEmbeddingService {
  FaceEmbeddingService()
      : _detector = FaceDetector(
          options: FaceDetectorOptions(
            enableLandmarks: true,
            enableContours: false,
            performanceMode: FaceDetectorMode.accurate,
            minFaceSize: 0.1,
          ),
        );

  static const int embeddingSize = 512;
  static const int modelInputSize = 112;
  static const String modelAsset = 'assets/models/face_512.tflite';

  static const _ref = [
    [38.2946, 51.6963],
    [73.5318, 51.5014],
    [56.0252, 71.7366],
    [41.5493, 92.3655],
    [70.7299, 92.2041],
  ];

  final FaceDetector _detector;
  Interpreter? _interpreter;

  Future<void> init() async {
    if (_interpreter != null) return;
    _interpreter = await Interpreter.fromAsset(
      modelAsset,
      options: InterpreterOptions()..threads = 2,
    );
    final out = _interpreter!.getOutputTensor(0).shape;
    debugPrint('FACE MODEL input=${_interpreter!.getInputTensor(0).shape} output=$out');
    if (out.last != embeddingSize) {
      _interpreter!.close();
      _interpreter = null;
      throw StateError(
        'Model output ${out.last} hai, expected $embeddingSize.',
      );
    }
  }

  Future<FaceEmbedResult> enrollFromFile(File imageFile) async {
    try {
      await init();
    } catch (e) {
      debugPrint('Face model init failed: $e');
      return FaceEmbedResult.failure('Face model failed to load. Please try again.');
    }

    final bytes = await imageFile.readAsBytes();
    var decoded = img.decodeImage(bytes);
    if (decoded == null) {
      return FaceEmbedResult.failure('Unable to read the photo. Please try again.');
    }
    decoded = img.bakeOrientation(decoded);

    const maxSide = 1024;
    if (decoded.width > maxSide || decoded.height > maxSide) {
      decoded = decoded.width >= decoded.height
          ? img.copyResize(decoded, width: maxSide)
          : img.copyResize(decoded, height: maxSide);
    }

    final tmpDir = await getTemporaryDirectory();
    final tmpFile = File(
      p.join(
        tmpDir.path,
        'face_${DateTime.now().millisecondsSinceEpoch}.jpg',
      ),
    )..writeAsBytesSync(img.encodeJpg(decoded, quality: 95));

    List<Face> faces;
    try {
      faces = await _detector.processImage(InputImage.fromFilePath(tmpFile.path));
    } finally {
      try {
        await tmpFile.delete();
      } catch (_) {}
    }

    if (faces.isEmpty) {
      return FaceEmbedResult.failure('No face detected. Try again.');
    }
    if (faces.length > 1) {
      return FaceEmbedResult.failure(
        'Multiple faces detected. Keep only one face in frame.',
      );
    }

    final face = faces.first;
    final pts = _landmarks(face);
    if (pts == null) {
      return FaceEmbedResult.failure(
        'Clear face landmarks could not be detected. Please look straight and try again.',
      );
    }

    final embedding = _embed(_align(decoded, pts));
    debugPrint('faceEmbedding---- employee scan length=${embedding.length}');

    if (embedding.length != embeddingSize) {
      return FaceEmbedResult.failure(
        'Embedding contains ${embedding.length} values, but 512 values are required.',
      );
    }

    return FaceEmbedResult.success(
      embedding: embedding,
      faceCount: faces.length,
    );
  }

  List<List<double>>? _landmarks(Face face) {
    final le = face.landmarks[FaceLandmarkType.leftEye]?.position;
    final re = face.landmarks[FaceLandmarkType.rightEye]?.position;
    final nose = face.landmarks[FaceLandmarkType.noseBase]?.position;
    final lm = face.landmarks[FaceLandmarkType.leftMouth]?.position;
    final rm = face.landmarks[FaceLandmarkType.rightMouth]?.position;
    if (le == null || re == null || nose == null || lm == null || rm == null) {
      return null;
    }

    final eyes = [le, re]..sort((a, b) => a.x.compareTo(b.x));
    final mouth = [lm, rm]..sort((a, b) => a.x.compareTo(b.x));
    return [
      [eyes[0].x.toDouble(), eyes[0].y.toDouble()],
      [eyes[1].x.toDouble(), eyes[1].y.toDouble()],
      [nose.x.toDouble(), nose.y.toDouble()],
      [mouth[0].x.toDouble(), mouth[0].y.toDouble()],
      [mouth[1].x.toDouble(), mouth[1].y.toDouble()],
    ];
  }

  img.Image _align(img.Image src, List<List<double>> pts) {
    double msx = 0, msy = 0, mdx = 0, mdy = 0;
    for (var i = 0; i < 5; i++) {
      msx += pts[i][0];
      msy += pts[i][1];
      mdx += _ref[i][0];
      mdy += _ref[i][1];
    }
    msx /= 5;
    msy /= 5;
    mdx /= 5;
    mdy /= 5;

    double n1 = 0, n2 = 0, den = 0;
    for (var i = 0; i < 5; i++) {
      final sx = pts[i][0] - msx, sy = pts[i][1] - msy;
      final dx = _ref[i][0] - mdx, dy = _ref[i][1] - mdy;
      n1 += sx * dx + sy * dy;
      n2 += sx * dy - sy * dx;
      den += sx * sx + sy * sy;
    }
    if (den == 0) den = 1;
    final a = n1 / den, b = n2 / den;
    final tx = mdx - a * msx + b * msy;
    final ty = mdy - b * msx - a * msy;
    final det = a * a + b * b;
    final safeDet = det == 0 ? 1.0 : det;

    final out = img.Image(width: modelInputSize, height: modelInputSize);
    for (var v = 0; v < modelInputSize; v++) {
      for (var u = 0; u < modelInputSize; u++) {
        final x = (a * (u - tx) + b * (v - ty)) / safeDet;
        final y = (-b * (u - tx) + a * (v - ty)) / safeDet;
        out.setPixel(u, v, src.getPixelInterpolate(x, y));
      }
    }
    return out;
  }

  List<double> _embed(img.Image aligned) {
    final interpreter = _interpreter;
    if (interpreter == null) {
      throw StateError('Embedding model not initialized');
    }

    const size = modelInputSize;
    final input = Float32List(size * size * 3);
    var i = 0;
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final pixel = aligned.getPixel(x, y);
        input[i++] = (pixel.r - 127.5) / 127.5;
        input[i++] = (pixel.g - 127.5) / 127.5;
        input[i++] = (pixel.b - 127.5) / 127.5;
      }
    }

    final output = List.generate(
      1,
      (_) => List<double>.filled(embeddingSize, 0.0),
    );
    interpreter.run((input as List).reshape([1, size, size, 3]), output);

    final embedding = List<double>.from(output[0]);
    final norm = sqrt(embedding.fold<double>(0, (s, v) => s + v * v));
    if (norm == 0) return embedding;
    return embedding.map((v) => v / norm).toList();
  }

  Future<void> dispose() async {
    await _detector.close();
    _interpreter?.close();
    _interpreter = null;
  }
}

class FaceEmbedResult {
  final bool ok;
  final String message;
  final List<double> embedding;
  final int faceCount;

  const FaceEmbedResult._({
    required this.ok,
    required this.message,
    this.embedding = const [],
    this.faceCount = 0,
  });

  factory FaceEmbedResult.success({
    required List<double> embedding,
    required int faceCount,
  }) =>
      FaceEmbedResult._(
        ok: true,
        message: 'Face enrolled',
        embedding: embedding,
        faceCount: faceCount,
      );

  factory FaceEmbedResult.failure(String message) => FaceEmbedResult._(
        ok: false,
        message: message,
      );
}
