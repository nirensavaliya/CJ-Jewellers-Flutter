import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide FormData;
import 'package:cj_jewellers/app/api_common/api_function.dart';
import 'package:cj_jewellers/app/commons/all.dart';
import 'package:cj_jewellers/app/commons/app_toast.dart';
import 'package:cj_jewellers/app/commons/get_storage_data.dart';
import 'package:cj_jewellers/app/routes/app_pages.dart';

import '../model/purchase_recevied_verify_model.dart';

class PendingPurchaseReceivedVerifyController extends GetxController {
  /// TODO: save (POST) API ka endpoint yahan daalein
  static const String saveApiName = '';

  final List<PurchaseReceivedItem> pendingItems = [];
  final List<PurchaseReceivedItem> verifiedItems = [];
  final List<String> categories = [];
  final Set<int> selectedDetailIds = {};

  String? selectedCategory;
  int selectedTab = 0;
  bool isSaving = false;

  bool get canVerify => GetStorageData.readBoolean(GetStorageData.isAdmin);

  List<PurchaseReceivedGroup> get pendingGroups =>
      _groupItems(pendingItems);

  List<PurchaseReceivedGroup> get verifiedGroups =>
      _groupItems(verifiedItems);

  List<PurchaseReceivedGroup> _groupItems(List<PurchaseReceivedItem> items) {
    final map = <String, List<PurchaseReceivedItem>>{};
    for (final item in items) {
      if (selectedCategory != null &&
          item.jobworkCategory != selectedCategory) {
        continue;
      }
      final key = '${item.supplierVoucherNo}|${item.supplierName}|'
          '${item.billDate}|${item.jobworkCategory}';
      map.putIfAbsent(key, () => []).add(item);
    }
    return map.values.map(PurchaseReceivedGroup.new).toList();
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await loadCategoryList();
      await loadPendingList();
    });
  }

  void setTab(int index) {
    selectedTab = index;
    selectedDetailIds.clear();
    update();
    if (index == 0) {
      loadPendingList();
    } else {
      loadVerifiedList();
    }
  }

  void selectCategory(String? category) {
    selectedCategory = category;
    selectedDetailIds.clear();
    update();
    if (selectedTab == 0) {
      loadPendingList();
    } else {
      loadVerifiedList();
    }
  }

  void toggleDetail(int purchaseDetailId) {
    if (!selectedDetailIds.remove(purchaseDetailId)) {
      selectedDetailIds.add(purchaseDetailId);
    }
    update();
  }

  Map<String, dynamic>? _toMap(dynamic data) {
    final decoded = data is String ? jsonDecode(data) : data;
    return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
  }

  /// Dropdown: PurchaseReceivedForJobworkList se unique categories
  Future<void> loadCategoryList() async {
    final ctx = Get.context;
    if (ctx == null) return;
    try {
      final data = await GetAPIFunction().apiCall(
        apiName: Constants.purchaseReceivedForJobworkList,
        context: ctx,
        params: FormData.fromMap({}),
        isLoading: false,
      );
      final map = _toMap(data);
      if (map == null || map['statusCode'] != 200) return;

      final names = (map['data'] as List? ?? [])
          .map((e) => '${e['jobworkCategory'] ?? ''}')
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList();
      categories
        ..clear()
        ..addAll(names);
      // purani selection list mein na ho to hata do
      if (!categories.contains(selectedCategory)) selectedCategory = null;
      update();
    } catch (e) {
      AppToast.error('Category list error: $e');
    }
  }

  Future<void> loadPendingList() async {
    final ctx = Get.context;
    if (ctx == null) return;
    try {
      var apiName = Constants.pendingPurchaseReceivedVerificationList;
      if (selectedCategory != null) {
        // category ka naam supplierId mein string pass ho raha hai
        apiName =
        '$apiName?supplierId=${Uri.encodeQueryComponent(selectedCategory!)}';
      }
      final data = await GetAPIFunction().apiCall(
        apiName: apiName,
        context: ctx,
        params: FormData.fromMap({}),
      );
      final map = _toMap(data);
      if (map == null) return;
      if (map['statusCode'] != null && map['statusCode'] != 200) {
        AppToast.error('${map['responseMsg'] ?? 'Failed to load list'}');
        return;
      }

      pendingItems
        ..clear()
        ..addAll(
          (map['data'] as List? ?? []).map(
                (e) => PurchaseReceivedItem.fromJson(Map<String, dynamic>.from(e)),
          ),
        );
      update();
    } catch (e) {
      AppToast.error('Pending list error: $e');
    }
  }

  /// GET PurchaseReceivedForJobworkList — Verified tab
  Future<void> loadVerifiedList() async {
    final ctx = Get.context;
    if (ctx == null) return;
    try {
      final data = await GetAPIFunction().apiCall(
        apiName: Constants.purchaseReceivedForJobworkList,
        context: ctx,
        params: FormData.fromMap({}),
      );
      final map = _toMap(data);
      if (map == null) return;
      if (map['statusCode'] != null && map['statusCode'] != 200) {
        AppToast.error('${map['responseMsg'] ?? 'Failed to load verified list'}');
        return;
      }

      verifiedItems
        ..clear()
        ..addAll(
          (map['data'] as List? ?? []).map(
            (e) => PurchaseReceivedItem.fromJson(Map<String, dynamic>.from(e)),
          ),
        );
      update();
    } catch (e) {
      AppToast.error('Verified list error: $e');
    }
  }

  Future<void> save(BuildContext context) async {
    if (isSaving) return;
    if (!canVerify) {
      AppToast.error('Only Admin can verify');
      return;
    }
    if (selectedDetailIds.isEmpty) {
      AppToast.warning('Please select Verify');
      return;
    }

    isSaving = true;
    update();
    try {
      final faceResult = await Get.toNamed(
        Routes.FACE_ENROLL,
        arguments: {'mode': 'verify'},
      );
      final faceEmployeeId = faceResult is int ? faceResult : 0;
      if (faceEmployeeId <= 0) {
        AppToast.warning('Face verification required');
        return;
      }

      final saveContext = context.mounted ? context : Get.context;
      if (saveContext == null) return;

      final body = {
        'isReceived': true,
        'faceEmployeeId': faceEmployeeId,
        'purchasedetailids': selectedDetailIds
            .map((id) => {'purchaseDetailId': id})
            .toList(),
      };

      print('\n========== PENDING RECEIVED VERIFY REQUEST ==========');

      final debugBody = Map<String, dynamic>.from(body);

      print(const JsonEncoder.withIndent('  ').convert(debugBody));

      final data = await APIFunction().apiCall(
        apiName: Constants.savePurchaseReceivedVerify,
        context: saveContext,
        rawData: json.encode(body),
      );
      final map = _toMap(data);
      if (map == null) {
        AppToast.error('Invalid response');
        return;
      }
      if (map['statusCode'] != 200) {
        AppToast.error('${map['responseMsg'] ?? 'Failed to verify'}');
        return;
      }

      selectedDetailIds.clear();
      AppToast.success('${map['responseMsg'] ?? 'Purchase received'}');
      await loadCategoryList();
      await loadPendingList();
      await loadVerifiedList();
      // Success ke baad Verified tab pe jaao
      selectedTab = 1;
      update();
    } catch (e) {
      AppToast.error('Verify error: $e');
    } finally {
      isSaving = false;
      update();
    }
  }
}