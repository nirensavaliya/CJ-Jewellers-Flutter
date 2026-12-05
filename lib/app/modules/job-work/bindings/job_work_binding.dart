import 'package:get/get.dart';
import 'package:cj_jewellers/app/modules/job-work/controllers/job_work_controller.dart';

class JobWorkBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<JobWorkController>(() => JobWorkController(), fenix: true);
  }
}