import 'package:get/get.dart';
import 'package:cj_jewellers/app/modules/employee/controllers/employee_list_controller.dart';

class EmployeeListBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<EmployeeListController>()) {
      Get.delete<EmployeeListController>(force: true);
    }
    Get.put(EmployeeListController());
  }
}
