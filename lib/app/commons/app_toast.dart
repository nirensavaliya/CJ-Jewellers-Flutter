import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cj_jewellers/app/commons/all.dart';

class AppToast {
  static void success(String message) => _show(
    title: 'Success',
    message: message,
    icon: Icons.check_rounded,
    color: const Color(0xFF2E9E5B),
  );

  static void error(String message) => _show(
    title: 'Error',
    message: message,
    icon: Icons.close_rounded,
    color: const Color(0xFFE5484D),
  );

  static void warning(String message) => _show(
    title: 'Warning',
    message: message,
    icon: Icons.priority_high_rounded,
    color: const Color(0xFFE8A317),
  );

  static void _show({
    required String title,
    required String message,
    required IconData icon,
    required Color color,
  }) {
    // Purana toast turant hatayein, taaki ek ke upar ek na aaye
    if (Get.isSnackbarOpen) Get.closeAllSnackbars();

    Get.rawSnackbar(
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: 16,
      backgroundColor: AppColor.cream,
      borderColor: AppColor.gold.withOpacity(0.45),
      borderWidth: 1,
      duration: const Duration(milliseconds: 2500),
      animationDuration: const Duration(milliseconds: 400),
      boxShadows: [
        BoxShadow(
          color: Colors.black.withOpacity(0.20),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
      messageText: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: FontFamily.semiBold,
                    fontSize: 14,
                    color: AppColor.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: const TextStyle(fontSize: 12.5, color: Colors.black),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}