import 'package:get/get.dart';
import 'package:cj_jewellers/app/modules/job-work/controllers/job_work_verify_controller.dart';

class JobWorkVerifyBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<JobWorkVerifyController>()) {
      Get.delete<JobWorkVerifyController>(force: true);
    }
    Get.put(JobWorkVerifyController());
  }
}
