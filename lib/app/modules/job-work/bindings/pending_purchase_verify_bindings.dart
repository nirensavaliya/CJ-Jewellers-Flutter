import 'package:get/get.dart';

import '../controllers/pending_purchase_verify_controller.dart';

class PendingPurchaseVerifyBindings extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<PendingPurchaseReceivedVerifyController>()) {
      Get.delete<PendingPurchaseReceivedVerifyController>(force: true);
    }
    Get.put(PendingPurchaseReceivedVerifyController());
  }
}
