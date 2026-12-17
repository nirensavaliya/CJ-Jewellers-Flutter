import 'dart:convert';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:cj_jewellers/app/api_common/api_function.dart';
import 'package:cj_jewellers/app/commons/all.dart';
import 'package:cj_jewellers/app/commons/app_toast.dart';
import 'package:cj_jewellers/app/face/camera_image_converter.dart';
import 'package:cj_jewellers/app/face/face_embedding_service.dart';
import 'package:cj_jewellers/app/face/face_matcher.dart';
import 'package:cj_jewellers/app/modules/employee/model/employee_model.dart';

class FaceEnrollController extends GetxController {
  late final int employeeId;
  late final String employeeName;
  late final bool isVerifyMode;

  CameraController? cameraController;
  List<CameraDescription> _cameras = [];
  int _cameraIndex = 0;

  bool cameraReady = false;
  bool isProcessing = false;
  bool torchOn = false;
  String statusText = 'Position your face';
  List<double>? lastEmbedding;

  final _embedService = FaceEmbeddingService();
  late final FaceDetector _liveDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableLandmarks: false,
      enableClassification: false,
      performanceMode: FaceDetectorMode.accurate,
      minFaceSize: 0.1,
    ),
  );

  bool _disposed = false;
  bool _streamBusy = false;
  bool _streaming = false;
  int _goodFrames = 0;
  static const int _goodFramesNeeded = 6;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    final verifyMode =
        args is Map && args['mode']?.toString() == 'verify';
    isVerifyMode = verifyMode;

    if (args is Map) {
      employeeId = int.tryParse(args['employeeId']?.toString() ?? '') ?? 0;
      employeeName = verifyMode
          ? 'Face verification'
          : (args['employeeName']?.toString() ?? 'Employee');
    } else {
      employeeId = 0;
      employeeName = verifyMode ? 'Face verification' : 'Employee';
    }
  }

  @override
  void onReady() {
    super.onReady();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!_disposed) _initCamera();
    });
  }

  Future<void> _initCamera() async {
    try {
      await _embedService.init();
    } catch (e) {
      debugPrint('Face model init failed: $e');
      statusText = 'Face model error';
      update();
      AppToast.error('Face model not load');
      return;
    }

    final cam = await Permission.camera.request();
    if (!cam.isGranted) {
      statusText = 'Camera permission denied';
      update();
      AppToast.error('Please allow camera permission');
      return;
    }

    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        statusText = 'No camera found';
        update();
        return;
      }

      _cameraIndex = _cameras.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
      );
      if (_cameraIndex < 0) _cameraIndex = 0;

      await _openCamera(_cameras[_cameraIndex]);
    } catch (e, st) {
      debugPrint('Camera init failed: $e\n$st');
      statusText = 'Camera error';
      update();
      AppToast.error('Camera init failed');
    }
  }

  Future<void> _openCamera(CameraDescription description) async {
    await _stopStream();

    final previous = cameraController;
    cameraController = null;
    cameraReady = false;
    _goodFrames = 0;
    update();

    if (previous != null) {
      try {
        await previous.dispose();
      } catch (e) {
        debugPrint('Camera dispose (swap): $e');
      }
    }

    if (_disposed) return;

    final controller = CameraController(
      description,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid
          ? ImageFormatGroup.yuv420
          : ImageFormatGroup.bgra8888,
    );

    try {
      await controller.initialize();
      if (_disposed) {
        await controller.dispose();
        return;
      }
      cameraController = controller;
      cameraReady = true;
      torchOn = false;
      statusText = 'Position your face';
      update();
      await _startLiveDetect();
    } catch (e, st) {
      debugPrint('Camera open failed: $e\n$st');
      try {
        await controller.dispose();
      } catch (_) {}
      if (!_disposed) {
        statusText = 'Camera error';
        update();
      }
    }
  }

  Future<void> _startLiveDetect() async {
    final cam = cameraController;
    if (cam == null || !cam.value.isInitialized || _disposed) return;
    if (_streaming || isProcessing) return;

    try {
      _streaming = true;
      await cam.startImageStream(_onCameraImage);
    } catch (e) {
      _streaming = false;
      debugPrint('startImageStream failed: $e');
      statusText = 'Align face in oval';
      update();
    }
  }

  Future<void> _stopStream() async {
    final cam = cameraController;
    if (cam == null || !_streaming) {
      _streaming = false;
      return;
    }
    try {
      if (cam.value.isStreamingImages) {
        await cam.stopImageStream();
      }
    } catch (e) {
      debugPrint('stopImageStream: $e');
    }
    _streaming = false;
  }

  Future<void> _onCameraImage(CameraImage image) async {
    if (_disposed || isProcessing || _streamBusy) return;
    _streamBusy = true;

    try {
      final cam = cameraController;
      if (cam == null) return;

      final input = inputImageFromCameraImage(
        image: image,
        controller: cam,
        sensorOrientation: cam.description.sensorOrientation,
      );
      if (input == null) {
        if (statusText != 'Camera scan not ready') {
          statusText = 'Camera scan not ready';
          update();
        }
        return;
      }

      final faces = await _liveDetector.processImage(input);
      if (_disposed || isProcessing) return;

      final rotation = rotationFromCamera(
        cam,
        cam.description.sensorOrientation,
      );
      final tip = _guideFromFaces(
        faces,
        image,
        rotation ?? InputImageRotation.rotation0deg,
      );
      if (statusText != tip) {
        statusText = tip;
        update();
      }

      if (tip == 'Hold still…') {
        _goodFrames++;
        if (_goodFrames >= _goodFramesNeeded) {
          _goodFrames = 0;
          await _autoCapture();
        }
      } else {
        _goodFrames = 0;
      }
    } catch (e) {
      debugPrint('live detect: $e');
    } finally {
      _streamBusy = false;
    }
  }

  String _guideFromFaces(
    List<Face> faces,
    CameraImage image,
    InputImageRotation rotation,
  ) {
    if (faces.isEmpty) return 'Position your face';
    if (faces.length > 1) return 'Only one face';

    final face = faces.first;
    final box = face.boundingBox;
    final size = orientedImageSize(image, rotation);
    final imgW = size.width <= 0 ? 1.0 : size.width;
    final imgH = size.height <= 0 ? 1.0 : size.height;
    final faceArea = (box.width * box.height) / (imgW * imgH);

    if (faceArea < 0.08) return 'Move closer';
    if (faceArea > 0.70) return 'Move back';

    final cx = box.center.dx / imgW;
    final cy = box.center.dy / imgH;
    if (cx < 0.18 || cx > 0.82 || cy < 0.16 || cy > 0.84) {
      return 'Center your face';
    }

    final yaw = (face.headEulerAngleY ?? 0).abs();
    final pitch = (face.headEulerAngleX ?? 0).abs();
    if (yaw > 28 || pitch > 28) return 'Look straight';

    return 'Hold still…';
  }

  Future<void> _autoCapture() async {
    if (isProcessing || _disposed) return;
    isProcessing = true;
    statusText = 'Capturing…';
    update();

    await _stopStream();
    // Brief settle so CameraX releases the stream before takePicture
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (_disposed) return;

    await captureAndEnroll(fromAuto: true);
  }

  Future<void> flipCamera() async {
    if (_cameras.length < 2 || isProcessing) return;
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    await _openCamera(_cameras[_cameraIndex]);
  }

  Future<void> toggleTorch() async {
    final cam = cameraController;
    if (cam == null || !cam.value.isInitialized) return;
    try {
      torchOn = !torchOn;
      await cam.setFlashMode(torchOn ? FlashMode.torch : FlashMode.off);
      update();
    } catch (_) {
      torchOn = false;
      AppToast.warning('Flash not available on this camera');
      update();
    }
  }

  Future<void> captureAndEnroll({bool fromAuto = false}) async {
    final cam = cameraController;
    if (cam == null || !cam.value.isInitialized) return;
    if (!fromAuto && isProcessing) return;

    if (!fromAuto) {
      isProcessing = true;
      await _stopStream();
    }

    statusText = 'Hold still…';
    update();

    try {
      if (torchOn) {
        try {
          await cam.setFlashMode(FlashMode.off);
          torchOn = false;
        } catch (_) {}
      }

      final shot = await cam.takePicture();
      if (_disposed) return;

      statusText = 'Detecting face…';
      update();

      final result = await _embedService.enrollFromFile(File(shot.path));
      if (!result.ok) {
        statusText = result.message;
        AppToast.warning(result.message);
        isProcessing = false;
        update();
        await _startLiveDetect();
        return;
      }

      lastEmbedding = result.embedding;
      debugPrint(
        'faceEmbedding employeeId=$employeeId '
        'len=${result.embedding.length} verify=$isVerifyMode',
      );

      if (isVerifyMode) {
        statusText = 'Matching face…';
        update();

        final matched = await _matchEmployeeFace(result.embedding);
        if (_disposed) return;

        if (!matched.ok) {
          statusText = matched.message;
          AppToast.error(matched.message);
          isProcessing = false;
          update();
          await _startLiveDetect();
          return;
        }

        statusText = 'Matched: ${matched.employeeName}';
        AppToast.success('Face matched: ${matched.employeeName}');
        isProcessing = false;
        update();

        await Future<void>.delayed(const Duration(milliseconds: 400));
        if (_disposed) return;
        _popWithResult(matched.employeeId);
        return;
      }

      statusText = 'Registering face…';
      update();

      final registered = await _registerEmployeeFace(result.embedding);
      if (_disposed) return;

      if (!registered.ok) {
        statusText = registered.message;
        AppToast.error(registered.message);
        isProcessing = false;
        update();
        await _startLiveDetect();
        return;
      }

      statusText = 'Face added successfully';
      AppToast.success(
        registered.message.isEmpty
            ? 'Face enrolled for $employeeName'
            : registered.message,
      );
      isProcessing = false;
      update();

      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (_disposed) return;
      // Get.back() open snackbar close kar deta hai, isliye route seedha pop karo
      _popWithResult(true);
    } catch (e, st) {
      debugPrint('Face enroll error: $e\n$st');
      statusText = 'Try again';
      isProcessing = false;
      update();
      AppToast.error('Face enroll error: $e');
      await _startLiveDetect();
    }
  }

  void _popWithResult(dynamic result) {
    final nav = Get.key.currentState;
    if (nav != null && nav.canPop()) {
      nav.pop(result);
    } else {
      Get.back(result: result);
    }
  }

  Future<FaceMatchResult> _matchEmployeeFace(List<double> embedding) async {
    final ctx = Get.context;
    if (ctx == null) {
      return FaceMatchResult.failure('Unable to match face');
    }

    try {
      final data = await GetAPIFunction().apiCall(
        apiName: Constants.getEmployeeFaceBiometricList,
        context: ctx,
        isLoading: true,
      );

      Map<String, dynamic>? map;
      if (data is String) {
        final decoded = jsonDecode(data);
        if (decoded is Map) map = Map<String, dynamic>.from(decoded);
      } else if (data is Map) {
        map = Map<String, dynamic>.from(data);
      }

      if (map == null) {
        return FaceMatchResult.failure('Invalid employee face list');
      }

      final model = EmployeeFaceBiometricListModel.fromJson(map);
      if (model.statusCode != 200) {
        return FaceMatchResult.failure(
          model.responseMsg ?? 'Failed to load employee faces',
        );
      }

      final match = FaceMatcher().match(
        liveEmbedding: embedding,
        employees: model.data ?? [],
      );
      debugPrint(
        'faceMatch ok=${match.ok} employeeId=${match.employeeId} '
        'name=${match.employeeName} sim=${match.similarity.toStringAsFixed(3)}',
      );
      return match;
    } catch (e) {
      debugPrint('Face match error: $e');
      return FaceMatchResult.failure('Face match error: $e');
    }
  }

  Future<_RegisterFaceResult> _registerEmployeeFace(
    List<double> embedding,
  ) async {
    if (employeeId <= 0) {
      return _RegisterFaceResult.fail('Invalid employee');
    }
    if (embedding.length != FaceEmbeddingService.embeddingSize) {
      return _RegisterFaceResult.fail(
        'Embedding ${embedding.length} values ki hai, 512 chahiye.',
      );
    }

    final ctx = Get.context;
    if (ctx == null) {
      return _RegisterFaceResult.fail('Unable to register face');
    }

    try {
      final body = {
        'employeeId': employeeId,
        'embedding': embedding,
      };
      final data = await APIFunction().apiCall(
        apiName: Constants.registerEmployeeFace,
        context: ctx,
        rawData: jsonEncode(body),
      );

      Map<String, dynamic>? map;
      if (data is String) {
        final decoded = jsonDecode(data);
        if (decoded is Map) map = Map<String, dynamic>.from(decoded);
      } else if (data is Map) {
        map = Map<String, dynamic>.from(data);
      }

      if (map == null) {
        return _RegisterFaceResult.fail('Invalid register face response');
      }

      final status = int.tryParse(map['statusCode']?.toString() ?? '') ?? 0;
      final msg = map['responseMsg']?.toString() ?? '';
      if (status == 200) {
        return _RegisterFaceResult.ok(msg.isEmpty ? 'Face registered' : msg);
      }
      return _RegisterFaceResult.fail(
        msg.isEmpty ? 'Failed to register face' : msg,
      );
    } catch (e) {
      debugPrint('RegisterEmployeeFace error: $e');
      return _RegisterFaceResult.fail('Face register error: $e');
    }
  }

  @override
  void onClose() {
    _disposed = true;
    final cam = cameraController;
    cameraController = null;
    cameraReady = false;
    if (cam != null) {
      () async {
        try {
          if (cam.value.isStreamingImages) {
            await cam.stopImageStream();
          }
        } catch (_) {}
        try {
          await cam.dispose();
        } catch (e) {
          debugPrint('Camera dispose ignored: $e');
        }
      }();
    }
    _liveDetector.close();
    _embedService.dispose();
    super.onClose();
  }
}

class _RegisterFaceResult {
  final bool ok;
  final String message;

  const _RegisterFaceResult._(this.ok, this.message);

  factory _RegisterFaceResult.ok(String message) =>
      _RegisterFaceResult._(true, message);

  factory _RegisterFaceResult.fail(String message) =>
      _RegisterFaceResult._(false, message);
}
