import 'package:get/get.dart';
import 'package:cj_jewellers/app/modules/job-work/controllers/job_work_return_controller.dart';

class JobWorkReturnBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<JobWorkReturnController>()) {
      Get.delete<JobWorkReturnController>(force: true);
    }
    Get.put(JobWorkReturnController());
  }
}
