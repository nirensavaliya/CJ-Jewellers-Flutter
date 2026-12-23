import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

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
  bool scanCompleted = false;
  bool faceInCircle = false; // false = orange ring
  String statusText = 'Look up';
  String bottomMessage = 'Follow the dots around the circle';
  List<double>? lastEmbedding;

  // Ring scan (same idea as Sixtifi Lens): the head pose (yaw/pitch) is turned
  // into an angle, the angle into a sector, and the sectors light up as the
  // user circles their head. No fixed order, any direction works.
  static const int sectorCount = 12;
  static const int totalScanSteps = sectorCount; // kept for the view
  final List<bool> filledSectors = List<bool>.filled(sectorCount, false);
  int lastSector = -1;
  int _phase = 0; // 0 front, 1 ring, 2 straight again
  int _frontFrames = 0;
  int get filledDots => filledSectors.where((e) => e).length;
  int get scanStep => lastSector < 0 ? 0 : lastSector;

  static const double _sectorMinAngle = 3.5; // degrees from centre to count
  static const int _maxJump = 4; // fill sectors in between up to this gap

  final _embedService = FaceEmbeddingService();
  late final FaceDetector _liveDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableLandmarks: false,
      enableClassification: false,
      performanceMode: FaceDetectorMode.fast,
      minFaceSize: 0.1,
    ),
  );

  bool _disposed = false;
  bool _streamBusy = false;
  bool _streaming = false;
  int _stepFrames = 0;

  void _resetScanGuide() {
    for (var i = 0; i < sectorCount; i++) {
      filledSectors[i] = false;
    }
    lastSector = -1;
    _phase = 0;
    _frontFrames = 0;
    _stepFrames = 0;
    scanCompleted = false;
    faceInCircle = false;
    statusText = 'Look straight';
    bottomMessage = 'Keep your face in the circle';
  }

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
    _stepFrames = 0;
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
      _resetScanGuide();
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
          bottomMessage = 'Please wait, camera is starting…';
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
      final wasInside = faceInCircle;
      final guide = _guideFromFaces(
        faces,
        image,
        rotation ?? InputImageRotation.rotation0deg,
      );

      final changed = statusText != guide.tip ||
          bottomMessage != guide.detail ||
          guide.sectorChanged ||
          wasInside != faceInCircle;
      statusText = guide.tip;
      bottomMessage = guide.detail;
      if (changed) update();

      if (guide.done && !scanCompleted) {
        scanCompleted = true;
        statusText = isVerifyMode ? 'Scanning…' : 'Scan complete';
        bottomMessage = isVerifyMode
            ? 'Matching your face…'
            : 'Face scan completed. Capturing photo…';
        update();
        await _autoCapture();
      }
    } catch (e) {
      debugPrint('live detect: $e');
    } finally {
      _streamBusy = false;
    }
  }

  /// Head pose to ring angle (same mapping as Sixtifi Lens).
  static double _poseAngle(double yaw, double pitch) {
    var a = math.atan2(-pitch, -yaw) * 180 / math.pi;
    if (a < 0) a += 360;
    return a;
  }

  int _sectorFor(double yaw, double pitch) {
    final s = (_poseAngle(yaw, pitch) / (360 / sectorCount)).floor();
    return s.clamp(0, sectorCount - 1);
  }

  /// Sectors passed between two poses (a fast sweep must not skip dots).
  List<int> _sectorsAlongPath(int from, int to) {
    final list = <int>[];
    if (from < 0 || from == to) {
      if (!filledSectors[to]) list.add(to);
      return list;
    }
    final cw = (to - from + sectorCount) % sectorCount;
    final ccw = (from - to + sectorCount) % sectorCount;
    final dist = math.min(cw, ccw);
    final step = cw <= ccw ? 1 : -1;
    if (dist > _maxJump) {
      if (!filledSectors[to]) list.add(to);
      return list;
    }
    var sec = from;
    for (var i = 0; i < dist; i++) {
      sec = (sec + step + sectorCount) % sectorCount;
      if (!filledSectors[sec]) list.add(sec);
    }
    return list;
  }

  _FaceGuideResult _guideFromFaces(
      List<Face> faces,
      CameraImage image,
      InputImageRotation rotation,
      ) {
    const step = 0;
    faceInCircle = false; // becomes true only after all checks pass
    if (faces.isEmpty) {
      return _FaceGuideResult(
        tip: 'Position your face',
        detail: 'Keep your face inside the circle',
        step: step,
      );
    }
    if (faces.length > 1) {
      return _FaceGuideResult(
        tip: 'Only one face',
        detail: 'Keep only one face in the frame',
        step: step,
      );
    }

    final face = faces.first;
    final box = face.boundingBox;
    final size = orientedImageSize(image, rotation);
    final imgW = size.width <= 0 ? 1.0 : size.width;
    final imgH = size.height <= 0 ? 1.0 : size.height;
    final faceArea = (box.width * box.height) / (imgW * imgH);
    final turning = _phase == 1;

    if (faceArea < (turning ? 0.05 : 0.08)) {
      return _FaceGuideResult(
        tip: 'Move closer',
        detail: 'Bring your face closer to the camera',
        step: step,
      );
    }
    if (faceArea > 0.70) {
      return _FaceGuideResult(
        tip: 'Move back',
        detail: 'Move a little away from the camera',
        step: step,
      );
    }

    // The preview circle shows the centre square of the image, so compare the
    // face centre's distance from the image centre with the shorter side.
    final dx = box.center.dx - imgW / 2;
    final dy = box.center.dy - imgH / 2;
    final maxOffset = math.min(imgW, imgH) * (turning ? 0.28 : 0.20);
    if (math.sqrt(dx * dx + dy * dy) > maxOffset) {
      return _FaceGuideResult(
        tip: 'Center your face',
        detail: 'Keep your face inside the round frame',
        step: step,
      );
    }
    faceInCircle = true;

    final yaw = face.headEulerAngleY ?? 0;
    final pitch = face.headEulerAngleX ?? 0;

    if (_phase == 0) {
      // 1) look straight for a moment
      if (yaw.abs() <= 12 && pitch.abs() <= 12) {
        _frontFrames++;
        if (isVerifyMode && _frontFrames >= 3) {
          // Verify needs only a straight, steady face: no ring, match straight away.
          return _FaceGuideResult(
            tip: 'Hold still…',
            detail: 'Matching your face',
            step: step,
            done: true,
          );
        }
        if (!isVerifyMode && _frontFrames >= 3) {
          _phase = 1;
          return _FaceGuideResult(
            tip: 'Turn slowly',
            detail: 'Slowly move your head in a circle to light all the dots',
            step: step,
            sectorChanged: true,
          );
        }
      } else {
        _frontFrames = 0;
      }
      return _FaceGuideResult(
        tip: 'Look straight',
        detail: 'Keep your face in the circle',
        step: step,
      );
    }

    if (_phase == 1) {
      // 2) circle the head, sectors fill along the way
      final mag = math.sqrt(yaw * yaw + pitch * pitch);
      if (mag < _sectorMinAngle) {
        return _FaceGuideResult(
          tip: 'Turn slowly',
          detail: 'Slowly move your head in a circle to light all the dots',
          step: step,
        );
      }
      final sector = _sectorFor(yaw, pitch);
      final path = _sectorsAlongPath(lastSector, sector);
      lastSector = sector;
      var changed = false;
      for (final sec in path) {
        filledSectors[sec] = true;
        changed = true;
      }
      if (filledDots >= sectorCount) {
        _phase = 2;
        _stepFrames = 0;
        return _FaceGuideResult(
          tip: 'Look straight',
          detail: 'Great. Look straight and hold still',
          step: step,
          sectorChanged: true,
        );
      }
      return _FaceGuideResult(
        tip: 'Keep turning',
        detail: '${sectorCount - filledDots} dots left',
        step: step,
        sectorChanged: changed,
      );
    }

    // 3) back to centre, hold still, then capture
    if (yaw.abs() <= 10 && pitch.abs() <= 10) {
      _stepFrames++;
      if (_stepFrames >= 4) {
        return _FaceGuideResult(
          tip: 'Hold still…',
          detail: 'Perfect. Hold still to complete scan',
          step: step,
          done: true,
        );
      }
    } else {
      _stepFrames = 0;
    }
    return _FaceGuideResult(
      tip: 'Look straight',
      detail: 'Great. Look straight and hold still',
      step: step,
    );
  }

  Future<void> _autoCapture() async {
    if (isProcessing || _disposed) return;
    isProcessing = true;
    statusText = 'Capturing…';
    bottomMessage = 'Please wait, capturing your face photo…';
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
        bottomMessage = 'Scan failed. Please follow the dots and try again.';
        AppToast.warning(result.message);
        isProcessing = false;
        _resetScanGuide();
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
          bottomMessage = 'Face not matched. Please try again.';
          AppToast.error(matched.message);
          isProcessing = false;
          _resetScanGuide();
          update();
          await _startLiveDetect();
          return;
        }

        statusText = 'Scan completed';
        bottomMessage =
        'Face matched successfully: ${matched.employeeName}';
        AppToast.success('Face matched: ${matched.employeeName}');
        isProcessing = false;
        update();

        await Future<void>.delayed(const Duration(milliseconds: 900));
        if (_disposed) return;
        _popWithResult(matched.employeeId);
        return;
      }

      statusText = 'Registering face…';
      bottomMessage = 'Uploading face photo and embedding…';
      update();

      final registered = await _registerEmployeeFace(
        result.embedding,
        imagePath: shot.path,
      );
      if (_disposed) return;

      if (!registered.ok) {
        statusText = registered.message;
        bottomMessage = 'Registration failed. Please try again.';
        AppToast.error(registered.message);
        isProcessing = false;
        _resetScanGuide();
        update();
        await _startLiveDetect();
        return;
      }

      statusText = 'Scan completed';
      bottomMessage = registered.message.isEmpty
          ? 'Face enrolled successfully for $employeeName'
          : registered.message;
      AppToast.success(
        registered.message.isEmpty
            ? 'Face enrolled for $employeeName'
            : registered.message,
      );
      isProcessing = false;
      update();

      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (_disposed) return;
      // Get.back() open snackbar close kar deta hai, isliye route seedha pop karo
      _popWithResult(true);
    } catch (e, st) {
      debugPrint('Face enroll error: $e\n$st');
      statusText = 'Try again';
      bottomMessage = 'Something went wrong. Please scan again.';
      isProcessing = false;
      _resetScanGuide();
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
      List<double> embedding, {
        required String imagePath,
      }) async {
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
      final bytes = await File(imagePath).readAsBytes();
      if (bytes.isEmpty) {
        return _RegisterFaceResult.fail('Face photo capture failed');
      }
      final body = {
        'employeeId': employeeId,
        'imageBase64': base64Encode(bytes),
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

class _FaceGuideResult {
  final String tip;
  final String detail;
  final int step;
  final bool sectorChanged;
  final bool done;

  const _FaceGuideResult({
    required this.tip,
    required this.detail,
    required this.step,
    this.sectorChanged = false,
    this.done = false,
  });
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