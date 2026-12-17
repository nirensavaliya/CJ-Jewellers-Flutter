import 'package:get/get.dart';
import 'package:cj_jewellers/app/modules/placeholders/controllers/admin_home_controller.dart';

class AdminHomeBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<AdminHomeController>()) {
      Get.delete<AdminHomeController>(force: true);
    }
    Get.put(AdminHomeController());
  }
}
