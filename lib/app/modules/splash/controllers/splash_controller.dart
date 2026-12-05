import 'dart:async';

import 'package:cj_jewellers/app/commons/force_update_dialog.dart';
import 'package:cj_jewellers/app/commons/force_update_service.dart';
import 'package:cj_jewellers/app/commons/get_storage_data.dart';
import 'package:cj_jewellers/app/routes/app_pages.dart';
import 'package:get/get.dart' hide FormData;

class SplashController extends GetxController {
  Timer? _navigationTimer;
  bool _forceUpdateBlocking = false;

  @override
  void onInit() {
    super.onInit();
    _startSplashFlow();
  }

  Future<void> _startSplashFlow() async {
    final startedAt = DateTime.now();

    // final config = await ForceUpdateService.fetchConfig();
    // if (config != null && await ForceUpdateService.shouldForceUpdate(config)) {
    //   _forceUpdateBlocking = true;
    //   await ForceUpdateDialog.show(config);
    //   return;
    // }

    final elapsed = DateTime.now().difference(startedAt);
    const minSplash = Duration(seconds: 3);
    final remaining = minSplash - elapsed;
    if (remaining > Duration.zero) {
      _navigationTimer?.cancel();
      _navigationTimer = Timer(remaining, navigateToNextScreen);
    } else {
      navigateToNextScreen();
    }
  }

  void navigateToNextScreen() {
    if (_forceUpdateBlocking) return;

    _navigationTimer?.cancel();
    final isOtpVerified =
        GetStorageData.readString(GetStorageData.isOtpVerified) == "true";
    final isCustomer =
        GetStorageData.readBoolean(GetStorageData.isCustomer) == true;
    final isAdmin = GetStorageData.readBoolean(GetStorageData.isAdmin) == true;

    if (isOtpVerified) {
      if (isCustomer) {
        Get.offAllNamed(Routes.CUSTOMER_Main_VIEW);
        return;
      }

      if (isAdmin) {
        Get.offAllNamed(Routes.BOTTOM_BAR);
        return;
      }

      Get.offAllNamed(Routes.USER_MAIN_VIEW);
      return;
    }

    GetStorageData.saveBoolean(GetStorageData.isCustomer, false);
    Get.offAllNamed(
      Routes.LOGIN,
      arguments: {
        'isEmployee': true,
      },
    );
  }

  @override
  void onClose() {
    _navigationTimer?.cancel();
    super.onClose();
  }
}
