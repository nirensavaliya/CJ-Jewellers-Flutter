import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide FormData;
import 'package:intl/intl.dart';
import 'package:cj_jewellers/app/api_common/api_function.dart';
import 'package:cj_jewellers/app/commons/all.dart';
import 'package:cj_jewellers/app/commons/get_storage_data.dart';
import 'package:cj_jewellers/app/modules/job-work/model/jobwork_verify_model.dart';
import 'package:cj_jewellers/app/modules/job-work/model/jobworker_list_model.dart';
import 'package:cj_jewellers/app/routes/app_pages.dart';

import '../../../commons/app_toast.dart';

/// Admin — Job Work Return Verify (alag controller).
class JobWorkVerifyController extends GetxController {
  final List<PendingVerificationItem> pendingItems = [];
  final List<PendingVerificationItem> verifiedItems = [];
  final List<JobworkerData> jobworkers = [];

  int? selectedJobworkerId;
  int selectedTab = 0;

  final Set<int> selectedDetailIds = {};
  Uint8List? verifySignBytes;

  bool get canVerify =>
      GetStorageData.readBoolean(GetStorageData.isAdmin);

  int get jobworkerIdFilter => selectedJobworkerId ?? 0;

  List<PendingVerificationGroup> get pendingGroups =>
      _groupItems(pendingItems.where((e) => !e.isVerified).toList());

  List<PendingVerificationGroup> get verifiedGroups =>
      _groupItems(verifiedItems);

  List<PendingVerificationGroup> _groupItems(
    List<PendingVerificationItem> items,
  ) {
    final map = <int, List<PendingVerificationItem>>{};
    for (final item in items) {
      map.putIfAbsent(item.jobworkReturnId, () => []).add(item);
    }
    return map.entries.map((e) {
      final first = e.value.first;
      return PendingVerificationGroup(
        jobworkReturnId: e.key,
        serialNo: first.serialNo,
        date: _formatDate(first.date),
        time: _formatTime(first.date), // NEW
        jobworkerName: first.jobworkerName,
        category: first.jobworkCategory.isEmpty
            ? 'Job Work Return'
            : first.jobworkCategory,
        details: e.value,
      );
    }).toList();
  }

  String _formatDate(String raw) {
    if (raw.isEmpty) return '';
    try {
      return DateFormat('dd/MM/yyyy').format(DateTime.parse(raw));
    } catch (_) {
      return raw;
    }
  }

  String _formatTime(String raw) {
    if (raw.isEmpty) return '';
    try {
      return DateFormat('hh:mm a').format(DateTime.parse(raw).toLocal());
    } catch (_) {
      return '';
    }
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      prepareVerify();
    });
  }

  Future<void> prepareVerify() async {
    selectedDetailIds.clear();
    verifySignBytes = null;
    selectedTab = 0;
    await loadJobworkerListApi();
    await loadPendingVerificationListApi();
    update();
  }

  void setTab(int index) {
    selectedTab = index;
    selectedDetailIds.clear();
    verifySignBytes = null;
    update();
    if (index == 0) {
      loadPendingVerificationListApi();
    } else {
      loadVerifiedReturnListApi();
    }
  }

  void selectJobworkerId(int? id) {
    selectedJobworkerId = id;
    selectedDetailIds.clear();
    verifySignBytes = null;
    update();
    if (selectedTab == 0) {
      loadPendingVerificationListApi();
    } else {
      loadVerifiedReturnListApi();
    }
  }

  Future<void> loadJobworkerListApi() async {
    try {
      final data = await GetAPIFunction().apiCall(
        apiName: Constants.getJobworkerList,
        context: Get.context!,
        params: FormData.fromMap({}),
        isLoading: false,
      );
      final responseData = data is String ? jsonDecode(data) : data;
      if (responseData is! Map) return;
      final model = JobworkerListModel.fromJson(
        Map<String, dynamic>.from(responseData),
      );
      if (model.statusCode == 200) {
        jobworkers
          ..clear()
          ..addAll(model.data ?? []);
        update();
      }
    } catch (_) {}
  }

  /// GET PendingVerificationList/{JobworkerId}
  Future<void> loadPendingVerificationListApi() async {
    final ctx = Get.context;
    if (ctx == null) return;
    try {
      final data = await GetAPIFunction().apiCall(
        apiName: '${Constants.pendingVerificationList}/$jobworkerIdFilter',
        context: ctx,
        params: FormData.fromMap({}),
      );
      Map<String, dynamic>? map;
      if (data is String) {
        final decoded = jsonDecode(data);
        if (decoded is Map) map = Map<String, dynamic>.from(decoded);
      } else if (data is Map) {
        map = Map<String, dynamic>.from(data);
      }
      if (map == null) return;

      final model = JobworkPendingVerificationListModel.fromJson(map);
      if (model.statusCode == 200) {
        pendingItems
          ..clear()
          ..addAll(model.data ?? []);
        update();
      } else {
        AppToast.error(model.responseMsg ?? 'Failed to load pending list');
      }
    } catch (e) {
      AppToast.error('Pending verification error: $e');
    }
  }

  /// GET VerifiedReturnList/{JobworkerId}
  Future<void> loadVerifiedReturnListApi() async {
    final ctx = Get.context;
    if (ctx == null) return;
    try {
      final data = await GetAPIFunction().apiCall(
        apiName: '${Constants.verifiedReturnList}/$jobworkerIdFilter',
        context: ctx,
        params: FormData.fromMap({}),
      );
      Map<String, dynamic>? map;
      if (data is String) {
        final decoded = jsonDecode(data);
        if (decoded is Map) map = Map<String, dynamic>.from(decoded);
      } else if (data is Map) {
        map = Map<String, dynamic>.from(data);
      }
      if (map == null) return;

      final model = JobworkPendingVerificationListModel.fromJson(map);
      if (model.statusCode == 200) {
        verifiedItems
          ..clear()
          ..addAll(
            (model.data ?? []).map(
              (e) => PendingVerificationItem(
                jobworkReturnId: e.jobworkReturnId,
                date: e.date,
                serialNo: e.serialNo,
                jobworkerId: e.jobworkerId,
                jobworkerName: e.jobworkerName,
                jobworkReturnDetailId: e.jobworkReturnDetailId,
                jobworkCategory: e.jobworkCategory,
                number: e.number,
                box: e.box,
                pcs: e.pcs,
                totalPCS: e.totalPCS,
                imageUrl: e.imageUrl,
                isVerified: true,
              ),
            ),
          );
        update();
      } else {
        AppToast.error(model.responseMsg ?? 'Failed to load verified list');
      }
    } catch (e) {
      AppToast.error('Verified list error: $e');
    }
  }

  void toggleVerifyDetail(int jobworkReturnDetailId) {
    if (!selectedDetailIds.remove(jobworkReturnDetailId)) {
      selectedDetailIds.add(jobworkReturnDetailId);
    }
    verifySignBytes = null;
    update();
  }

  bool isDetailSelected(int jobworkReturnDetailId) =>
      selectedDetailIds.contains(jobworkReturnDetailId);

  void setVerifySign(Uint8List bytes) {
    verifySignBytes = bytes;
    update();
  }

  /// POST ChangeVerificationStatus
  Future<void> saveVerify(BuildContext context) async {
    if (!canVerify) {
      AppToast.error('Only Admin can verify');
      return;
    }
    if (selectedDetailIds.isEmpty) {
      AppToast.warning('Please select Verify');
      return;
    }
    // if (verifySignBytes == null) {
    //   AppToast.warning('Please add Sign');
    //   return;
    // }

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
      'isVerified': true,
      'signBase64': base64Encode(verifySignBytes!),
      'faceEmployeeId': faceEmployeeId,
      'returndetailids': selectedDetailIds
          .map((id) => {'jobworkreturndetailid': id})
          .toList(),
    };

    print('\n========== JOBWORK RETURN VERIFY REQUEST ==========');

    final debugBody = Map<String, dynamic>.from(body)
      ..remove('signBase64');

    print(const JsonEncoder.withIndent('  ').convert(debugBody));
    try {
      final data = await APIFunction().apiCall(
        apiName: Constants.changeVerificationStatus,
        context: saveContext,
        rawData: json.encode(body),
      );
      Map<String, dynamic>? map;
      if (data is String) {
        final decoded = jsonDecode(data);
        if (decoded is Map) map = Map<String, dynamic>.from(decoded);
      } else if (data is Map) {
        map = Map<String, dynamic>.from(data);
      }
      if (map == null) {
        AppToast.error('Invalid verify response');
        return;
      }

      final model = JobworkVerifySaveResponse.fromJson(map);
      if (model.statusCode == 200) {
        selectedDetailIds.clear();
        verifySignBytes = null;
        AppToast.success(model.responseMsg ?? 'Return verified');
        await loadPendingVerificationListApi();
        await loadVerifiedReturnListApi();
        // Success ke baad Verified tab pe jaao
        selectedTab = 1;
        update();
      } else {
        AppToast.error(model.responseMsg ?? 'Failed to verify');
      }
    } catch (e) {
      AppToast.error('Verify error: $e');
    }
  }
}
