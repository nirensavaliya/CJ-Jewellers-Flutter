import 'package:get/get.dart';
import 'package:cj_jewellers/app/modules/employee/controllers/face_enroll_controller.dart';

class FaceEnrollBinding extends Bindings {
  @override
  void dependencies() {
    // lazyPut avoids force-delete dispose race with CameraX pigeon channel
    Get.lazyPut<FaceEnrollController>(FaceEnrollController.new);
  }
}
