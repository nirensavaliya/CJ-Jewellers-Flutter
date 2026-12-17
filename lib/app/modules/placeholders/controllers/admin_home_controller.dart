import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:get/get.dart' hide FormData;
import 'package:cj_jewellers/app/api_common/api_function.dart';
import 'package:cj_jewellers/app/commons/all.dart';
import 'package:cj_jewellers/app/modules/placeholders/model/dashboard_elements_model.dart';

class AdminHomeController extends GetxController {
  DashboardStats stats = DashboardStats();
  bool isLoading = false;
  String? errorMsg;

  @override
  void onReady() {
    super.onReady();
    loadDashboard();
  }

  Future<void> loadDashboard({bool showLoader = true}) async {
    final ctx = Get.context;
    if (ctx == null) return;

    isLoading = true;
    errorMsg = null;
    update();

    try {
      final data = await GetAPIFunction().apiCall(
        apiName: Constants.dashboardElements,
        context: ctx,
        params: FormData.fromMap({}),
        isLoading: showLoader,
      );

      Map<String, dynamic>? map;
      if (data is String) {
        final decoded = jsonDecode(data);
        if (decoded is Map) map = Map<String, dynamic>.from(decoded);
      } else if (data is Map) {
        map = Map<String, dynamic>.from(data);
      }

      if (map == null) {
        errorMsg = 'Invalid dashboard response';
        isLoading = false;
        update();
        return;
      }

      final model = DashboardElementsModel.fromJson(map);
      if (model.statusCode == 200) {
        stats = DashboardStats.fromElements(model.data ?? []);
        errorMsg = null;
      } else {
        errorMsg = model.responseMsg ?? 'Failed to load dashboard';
      }
    } catch (e) {
      errorMsg = 'Dashboard error: $e';
    }

    isLoading = false;
    update();
  }

  static String formatQty(String raw) {
    final n = num.tryParse(raw.replaceAll(',', ''));
    if (n == null) return raw;
    if (n == n.roundToDouble()) return n.round().toString();
    return n.toStringAsFixed(2);
  }

  static String formatAmount(String raw) {
    final n = num.tryParse(raw.replaceAll(',', ''));
    if (n == null) return '₹$raw';
    final fixed = n.toStringAsFixed(n == n.roundToDouble() ? 0 : 2);
    final parts = fixed.split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    if (parts.length > 1) return '₹$whole.${parts[1]}';
    return '₹$whole';
  }
}
