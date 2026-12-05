import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app_version_config.dart';
import 'font_family.dart';
import 'force_update_service.dart';

class ForceUpdateDialog extends StatelessWidget {
  const ForceUpdateDialog({
    super.key,
    required this.config,
  });

  final AppVersionConfig config;

  // static Future<void> show(AppVersionConfig config) {
  //   return Get.dialog(
  //     ForceUpdateDialog(config: config),
  //     barrierDismissible: false,
  //     barrierColor: Colors.black.withValues(alpha: 0.55),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFF1D6FD7).withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.system_update_alt_rounded,
                  size: 34,
                  color: Color(0xFF1D6FD7),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Update Required',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: FontFamily.semiBold,
                  fontSize: 20,
                  color: const Color(0xFF143A63),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                config.message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: FontFamily.regular,
                  fontSize: 14,
                  height: 1.45,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => ForceUpdateService.openStore(config),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1D6FD7),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Update',
                    style: TextStyle(
                      fontFamily: FontFamily.semiBold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
