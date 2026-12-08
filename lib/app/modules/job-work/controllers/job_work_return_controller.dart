import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide FormData;
import 'package:intl/intl.dart';
import 'package:cj_jewellers/app/api_common/api_function.dart';
import 'package:cj_jewellers/app/commons/all.dart';
import 'package:cj_jewellers/app/commons/get_storage_data.dart';
import 'package:cj_jewellers/app/modules/job-work/model/job_work_model.dart';
import 'package:cj_jewellers/app/modules/job-work/model/jobwork_issue_list_model.dart';
import 'package:cj_jewellers/app/modules/job-work/model/jobwork_issue_pending_model.dart';
import 'package:cj_jewellers/app/modules/job-work/model/jobwork_return_model.dart';
import 'package:cj_jewellers/app/modules/quotation/model/new_serial_model.dart';

import '../../../commons/app_toast.dart';
import '../views/return_job_work_view.dart';

/// Customer Job Work Return — alag controller (Issue se mix nahi).
class JobWorkReturnController extends GetxController {
  final List<IssuePendingItem> pendingIssues = [];
  final List<JobWorkReturnRecord> verifiedReturns = [];
  final List<JobWorkModel> issueOptions = [];
  String searchQuery = '';
  String returnImageUrl = '';
  /// 0 = Pending (IssuePendingList), 1 = Returned (VerifiedReturnList)
  int selectedTab = 0;
  bool get isPendingTab => selectedTab == 0;
  /// IssuePendingList / VerifiedReturnList path id (JWT UserId when unset)
  int get listJobworkerId {
    if (pendingJobworkerId > 0) return pendingJobworkerId;
    final stored = GetStorageData.readString(GetStorageData.userId);
    final fromStorage = int.tryParse(stored?.toString() ?? '') ?? 0;
    if (fromStorage > 0) return fromStorage;
    return _userIdFromToken();
  }

  int pendingJobworkerId = 0;

  int _userIdFromToken() {
    try {
      final token =
          GetStorageData.readString(GetStorageData.token)?.toString() ?? '';
      final parts = token.split('.');
      if (parts.length < 2) return 0;
      var payload = parts[1].replaceAll('-', '+').replaceAll('_', '/');
      final rem = payload.length % 4;
      if (rem > 0) payload += '=' * (4 - rem);
      final map = jsonDecode(utf8.decode(base64Decode(payload)));
      if (map is Map) {
        return int.tryParse(map['UserId']?.toString() ?? '') ?? 0;
      }
    } catch (e) {
      debugPrint('JWT UserId parse: $e');
    }
    return 0;
  }

  final dateController = TextEditingController();
  final serialController = TextEditingController();
  final boxController = TextEditingController();
  final pcsController = TextEditingController();
  final remarkController = TextEditingController();
  final List<JobWorkReturnEntry> entries = [];
  JobWorkModel? selectedIssue;

  int editingReturnId = 0;
  bool isViewOnly = false;
  bool get isEditing => editingReturnId > 0 && !isViewOnly;

  int jobworkerId = 0;
  String jobworkerName = '';
  int issueDetId = 0;
  int categoryId = 0;
  String category = '';
  num issueNumber = 0;
  num rate = 0;
  String description = '';
  String imageUrl = '';

  List<IssuePendingItem> get visiblePendingIssues {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return List.from(pendingIssues);
    return pendingIssues.where((e) {
      final text =
          '${e.serialNo} ${e.jobworkerName} ${e.jobworkCategory} ${e.date}'
              .toLowerCase();
      return text.contains(q);
    }).toList();
  }

  List<JobWorkReturnRecord> get visibleVerifiedReturns {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return List.from(verifiedReturns);
    return verifiedReturns.where((r) {
      final text = '${r.serialNo} ${r.jobMaster} ${r.date} ${r.itemName}'
          .toLowerCase();
      return text.contains(q);
    }).toList();
  }

  void setTab(int index) {
    selectedTab = index;
    searchQuery = '';
    update();
    if (index == 0) {
      loadIssuePendingListApi();
    } else {
      loadVerifiedReturnListApi();
    }
  }

  int get totalBoxes => entries.fold(0, (sum, e) => sum + e.box);
  int get entryTotalPcs => entries.fold(0, (sum, e) => sum + e.totalPcs);
  int get alreadyReturnedPcs => selectedIssue?.returnedPcs ?? 0;
  int get remainingBefore => selectedIssue?.remainingPcs ?? 0;
  int get remainingAfter {
    final v = remainingBefore - entryTotalPcs;
    return v < 0 ? 0 : v;
  }

  @override
  void onClose() {
    dateController.dispose();
    serialController.dispose();
    boxController.dispose();
    pcsController.dispose();
    remarkController.dispose();
    super.onClose();
  }

  void setSearch(String value) {
    searchQuery = value;
    update();
  }

  void _resetForm() {
    editingReturnId = 0;
    isViewOnly = false;
    dateController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
    serialController.clear();
    boxController.clear();
    pcsController.clear();
    remarkController.clear();
    entries.clear();
    jobworkerId = 0;
    jobworkerName = '';
    issueDetId = 0;
    categoryId = 0;
    category = '';
    issueNumber = 0;
    rate = 0;
    description = '';
    imageUrl = '';
  }

  /// Pending tab: GET IssuePendingList/{JobworkerId}
  Future<void> loadIssuePendingListApi({
    int? jobworkerIdFilter,
    BuildContext? context,
  }) async {
    final ctx = context ?? Get.context;
    if (ctx == null) {
      debugPrint('IssuePendingList skipped: context null');
      return;
    }

    final id = jobworkerIdFilter ?? listJobworkerId;
    try {
      final data = await GetAPIFunction().apiCall(
        apiName: '${Constants.issuePendingList}/$id',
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
      if (map == null) {
        AppToast.error('Invalid IssuePendingList response');
        return;
      }

      final model = JobworkIssuePendingListModel.fromJson(map);
      debugPrint(
        'IssuePendingList: status=${model.statusCode}, '
        'count=${model.data?.length ?? 0}',
      );

      if (model.statusCode == 200) {
        pendingIssues
          ..clear()
          ..addAll(model.data ?? []);
        update();
      } else {
        AppToast.error(
          model.responseMsg ?? 'Failed to load pending issues',
        );
      }
    } catch (e, st) {
      debugPrint('IssuePendingList error: $e\n$st');
      AppToast.error('Pending list error: $e');
    }
  }

  /// Pending item → Add Return form (prefilled)
  Future<void> openReturnFromPending(IssuePendingItem item) async {
    if (item.jobworkIssueId <= 0 || item.jobworkIssueDetId <= 0) {
      AppToast.error('Invalid pending issue');
      return;
    }

    _resetForm();
    jobworkerId = item.jobworkerId;
    jobworkerName = item.jobworkerName;
    issueDetId = item.jobworkIssueDetId;
    categoryId = item.jobworkCategoryId;
    category = item.jobworkCategory;
    issueNumber = item.number;
    rate = item.rate;
    description = item.description;
    final img = item.imageUrl.trim();
    imageUrl = img.startsWith('http') ? img : '';

    selectedIssue = JobWorkModel(
      jobworkIssueId: item.jobworkIssueId,
      serialNo: item.serialNo.toString(),
      date: _formatListDate(item.date),
      jobMaster: item.jobworkerName,
      itemName: item.jobworkCategory,
      pcs: item.pcs.round(),
      returnedPcs: item.returnedPcs,
      status: 'Pending',
    );

    update();
    await _returnNextSerialNoApi();
    Get.to(() => const ReturnJobWorkView());
  }

  /// Add pe Issue select ke liye — tabhi IssueList
  Future<void> _loadIssueOptionsApi() async {
    try {
      final now = DateTime.now().toUtc();
      final from = DateTime(now.year - 1, 1, 1).toUtc();
      final raw = json.encode({
        'fromDate': from.toIso8601String(),
        'toDate': now.toIso8601String(),
        'jobworkerId': 0,
      });

      final data = await APIFunction().apiCall(
        apiName: Constants.issueList,
        context: Get.context!,
        rawData: raw,
      );
      final responseData = data is String ? jsonDecode(data) : data;
      if (responseData is! Map<String, dynamic>) return;

      final model = JobworkIssueListModel.fromJson(responseData);
      if (model.statusCode == 200) {
        issueOptions
          ..clear()
          ..addAll(
            (model.data ?? []).map(
              (e) => JobWorkModel(
                jobworkIssueId: e.jobworkIssueId,
                serialNo: e.serialNo,
                date: e.date,
                jobMaster: e.jobworkerName,
                itemName: e.jobworkerName,
                issuedBy: e.issuedBy,
                signImageUrl: e.signImageUrl,
                status: 'Pending',
              ),
            ),
          );
        update();
        // Card pe Total/category ke liye IssueData (background)
        _enrichIssueCards();
      }
    } catch (e) {
      AppToast.error('Issue list error: $e');
    }
  }

  Future<void> _enrichIssueCards() async {
    for (final job in List<JobWorkModel>.from(issueOptions)) {
      if (job.jobworkIssueId <= 0) continue;
      try {
        final data = await GetAPIFunction().apiCall(
          apiName: '${Constants.issueData}/${job.jobworkIssueId}',
          context: Get.context!,
          params: FormData.fromMap({}),
          isLoading: false,
        );
        final responseData = data is String ? jsonDecode(data) : data;
        if (responseData is! Map<String, dynamic>) continue;

        final model = JobworkIssueDataModel.fromJson(responseData);
        if (model.statusCode != 200 ||
            model.data == null ||
            model.data!.isEmpty) {
          continue;
        }

        final detail = model.data!.first;
        job.pcs = detail.totalQty.round();
        job.jobMaster = detail.jobworkerName.isNotEmpty
            ? detail.jobworkerName
            : job.jobMaster;
        if (detail.issueDetail.isNotEmpty) {
          job.itemName = detail.issueDetail.first.jobworkCategory;
        }
        final sign = detail.signBase64string.trim();
        if (sign.isNotEmpty && !sign.startsWith('http')) {
          job.signatureBase64 = sign;
        }
        update();
      } catch (_) {}
    }
  }

  Future<void> openAddReturnPicker(BuildContext context) async {
    await _loadIssueOptionsApi();
    if (issueOptions.isEmpty) {
      AppToast.warning('No Job Work Issue found to return');
      return;
    }

    final selected = await Get.bottomSheet<JobWorkModel>(
      Container(
        constraints: BoxConstraints(maxHeight: Get.height * 0.65),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Select Job Work Issue',
                  style: TextStyle(
                    fontFamily: FontFamily.semiBold,
                    fontSize: 15,
                    color: AppColor.navy,
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                itemCount: issueOptions.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final job = issueOptions[i];
                  return ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.black.withOpacity(0.08)),
                    ),
                    title: Text(
                      job.serialNo.isEmpty ? 'JW' : 'JW-${job.serialNo}',
                      style: TextStyle(
                        fontFamily: FontFamily.semiBold,
                        color: AppColor.navy,
                      ),
                    ),
                    subtitle: Text(
                      job.jobMaster.isEmpty ? job.itemName : job.jobMaster,
                    ),
                    onTap: () => Get.back(result: job),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );

    if (selected != null) {
      await openAddForm(selected);
    }
  }

  Future<void> openAddForm(JobWorkModel job) async {
    if (job.jobworkIssueId <= 0) {
      AppToast.error('Invalid Job Work Id');
      return;
    }

    selectedIssue = job;
    _resetForm();
    update();

    final ok = await _loadIssueData(job.jobworkIssueId);
    if (!ok) return;

    await _returnNextSerialNoApi();
    Get.to(() => const ReturnJobWorkView());
  }

  Future<void> openEditForm(int jobworkReturnId) async {
    await _openReturnDetailForm(jobworkReturnId, viewOnly: false);
  }

  /// Returned tab — details only (no edit/delete/save)
  Future<void> openViewReturnForm(int jobworkReturnId) async {
    await _openReturnDetailForm(jobworkReturnId, viewOnly: true);
  }

  Future<void> _openReturnDetailForm(
    int jobworkReturnId, {
    required bool viewOnly,
  }) async {
    if (jobworkReturnId <= 0) {
      AppToast.error('Invalid Return Id');
      return;
    }

    _resetForm();
    isViewOnly = viewOnly;
    selectedIssue = JobWorkModel(serialNo: '', status: 'Pending');
    update();

    final detail = await _loadReturnData(jobworkReturnId);
    if (detail == null) return;

    editingReturnId = jobworkReturnId;
    jobworkerId = detail.jobworkerId;
    jobworkerName = detail.jobworkerName;
    remarkController.text = detail.remarks;
    serialController.text = detail.serialNo.toString();

    try {
      final parsed = DateTime.parse(detail.date);
      dateController.text = DateFormat('dd/MM/yyyy').format(parsed);
    } catch (_) {
      dateController.text = detail.date;
    }

    selectedIssue = JobWorkModel(
      serialNo: detail.serialNo.toString(),
      jobMaster: detail.jobworkerName,
      itemName: detail.returnDetail.isNotEmpty
          ? detail.returnDetail.first.jobworkCategory
          : 'Return',
      pcs: detail.returnDetail.fold<int>(
        0,
        (sum, e) => sum + e.totalPCS.round(),
      ),
      returnedPcs: 0,
      status: viewOnly ? 'Returned' : 'Pending',
      
    );

    entries.clear();
    if (detail.returnDetail.isNotEmpty) {
      final line = detail.returnDetail.first;
      issueDetId = line.jobworkIssueDetId;
      categoryId = line.jobworkCategoryId;
      category = line.jobworkCategory;
      issueNumber = line.number;
      rate = line.rate;
      description = line.description;
      imageUrl = line.imageUrl.startsWith('http') ? line.imageUrl : '';

      for (final d in detail.returnDetail) {
        entries.add(
          JobWorkReturnEntry(box: d.box.round(), pcs: d.pcs.round()),
        );
      }
    }


    update();
    Get.to(() => const ReturnJobWorkView());
  }

  /// GET VerifiedReturnList/{JobworkerId} — Returned tab
  Future<void> loadVerifiedReturnListApi({int? jobworkerIdFilter}) async {
    final ctx = Get.context;
    if (ctx == null) return;
    final id = jobworkerIdFilter ?? listJobworkerId;
    try {
      final data = await GetAPIFunction().apiCall(
        apiName: '${Constants.verifiedReturnList}/$id',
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

      final list = map['data'];
      final status = map['statusCode'];
      if (status != 200) {
        AppToast.error(map['responseMsg']?.toString() ?? 'Failed to load');
        return;
      }

      verifiedReturns.clear();
      if (list is List) {
        // Group by jobworkReturnId (detail-level API)
        final byReturn = <int, JobWorkReturnRecord>{};
        for (final raw in list) {
          if (raw is! Map) continue;
          final e = Map<String, dynamic>.from(raw);
          final returnId = (e['jobworkReturnId'] as num?)?.toInt() ?? 0;
          if (returnId <= 0) continue;
          final serial = e['serialNo']?.toString() ?? '';
          final date = e['date']?.toString() ?? '';
          final worker = e['jobworkerName']?.toString() ?? '';
          final category = e['jobworkCategory']?.toString() ?? 'Job Work Return';
          final box = (e['box'] as num?)?.round() ?? 0;
          final pcs = (e['pcs'] as num?)?.round() ?? 0;
          final image = e['imageUrl']?.toString() ?? '';

          final existing = byReturn[returnId];
          if (existing == null) {
            byReturn[returnId] = JobWorkReturnRecord(
              serialNo: serial,
              date: _formatListDate(date),
              itemId: returnId,
              itemName: category,
              jobMaster: worker,
              entries: [
                if (box > 0 || pcs > 0) JobWorkReturnEntry(box: box, pcs: pcs),
              ],
              signImageUrl: image.startsWith('http') ? image : '',
            );
          } else {
            final entries = List<JobWorkReturnEntry>.from(existing.entries);
            if (box > 0 || pcs > 0) {
              entries.add(JobWorkReturnEntry(box: box, pcs: pcs));
            }
            byReturn[returnId] = JobWorkReturnRecord(
              serialNo: existing.serialNo,
              date: existing.date,
              itemId: existing.itemId,
              itemName: existing.itemName,
              jobMaster: existing.jobMaster,
              entries: entries,
              signImageUrl: existing.signImageUrl.isNotEmpty
                  ? existing.signImageUrl
                  : (image.startsWith('http') ? image : ''),
            );
          }
        }
        verifiedReturns.addAll(byReturn.values);
      }
      update();
    } catch (e) {
      AppToast.error('Verified returns error: $e');
    }
  }

  String _formatListDate(String raw) {
    if (raw.isEmpty) return '';
    try {
      return DateFormat('dd/MM/yyyy').format(DateTime.parse(raw));
    } catch (_) {
      return raw;
    }
  }

  Future<bool> _loadIssueData(int jobworkIssueId) async {
    try {
      final data = await GetAPIFunction().apiCall(
        apiName: '${Constants.issueData}/$jobworkIssueId',
        context: Get.context!,
        params: FormData.fromMap({}),
      );
      final responseData = data is String ? jsonDecode(data) : data;
      if (responseData is! Map<String, dynamic>) {
        AppToast.error('Invalid IssueData response');
        return false;
      }

      final model = JobworkIssueDataModel.fromJson(responseData);
      if (model.statusCode != 200 ||
          model.data == null ||
          model.data!.isEmpty) {
        AppToast.error(model.responseMsg ?? 'Failed to load Issue details');
        return false;
      }

      final detail = model.data!.first;
      jobworkerId = detail.jobworkerId;
      jobworkerName = detail.jobworkerName;
      remarkController.text = '';

      final job = selectedIssue;
      if (job != null) {
        job.jobMaster = detail.jobworkerName;
        job.pcs = detail.totalQty.round();
        job.itemName = detail.issueDetail.isNotEmpty
            ? detail.issueDetail.first.jobworkCategory
            : job.itemName;
      }

      if (detail.issueDetail.isNotEmpty) {
        final line = detail.issueDetail.first;
        issueDetId = line.jobworkIssueDetId;
        categoryId = line.jobworkCategoryId;
        category = line.jobworkCategory;
        issueNumber = line.number;
        rate = line.rate;
        description = line.description;
        final img = line.imageBase64.trim();
        imageUrl = img.startsWith('http') ? img : '';
      }

      update();
      return true;
    } catch (e) {
      AppToast.error('IssueData error: $e');
      return false;
    }
  }

  Future<void> _returnNextSerialNoApi() async {
    try {
      final data = await GetAPIFunction().apiCall(
        apiName: Constants.returnNextSerialNo,
        context: Get.context!,
        params: FormData.fromMap({}),
        isLoading: false,
      );
      final responseData = data is String ? jsonDecode(data) : data;
      if (responseData is! Map<String, dynamic>) return;

      final model = NextSerialNoModel.fromJson(responseData);
      final number = model.data?.serialNo ??
          model.data?.serialNumber ??
          model.data?.orderNumber;
      if (model.statusCode == 200 && number != null) {
        serialController.text = number.toString();
        update();
      }
    } catch (_) {}
  }

  Future<JobworkReturnData?> _loadReturnData(
    int jobworkReturnId, {
    bool silent = false,
  }) async {
    try {
      final data = await GetAPIFunction().apiCall(
        apiName: '${Constants.returnData}/$jobworkReturnId',
        context: Get.context!,
        params: FormData.fromMap({}),
        isLoading: !silent,
      );
      final responseData = data is String ? jsonDecode(data) : data;
      if (responseData is! Map<String, dynamic>) {
        if (!silent) AppToast.error('Invalid ReturnData response');
        return null;
      }

      final model = JobworkReturnDataModel.fromJson(responseData);
      if (model.statusCode != 200 ||
          model.data == null ||
          model.data!.isEmpty) {
        if (!silent) {
          AppToast.error(model.responseMsg ?? 'Failed to load Return details');
        }
        return null;
      }
      return model.data!.first;
    } catch (e) {
      if (!silent) AppToast.error('ReturnData error: $e');
      return null;
    }
  }

  void addEntry(BuildContext context) {
    final job = selectedIssue;
    if (job == null) return;
    final box = double.tryParse(boxController.text.trim())?.round() ?? 0;
    final pcs = double.tryParse(pcsController.text.trim())?.round() ?? 0;
    if (box <= 0) {
      AppToast.warning('Please enter Box');
      return;
    }
    if (pcs <= 0) {
      AppToast.warning('Please enter Pcs');
      return;
    }
    final entry = JobWorkReturnEntry(box: box, pcs: pcs);
    if (job.pcs > 0 &&
        alreadyReturnedPcs + entryTotalPcs + entry.totalPcs > job.pcs) {
      AppToast.error('Cannot return more than the remaining pieces.');
      return;
    }
    entries.add(entry);
    boxController.clear();
    pcsController.clear();
    update();
  }

  void removeEntry(int index) {
    entries.removeAt(index);
    update();
  }

  Future<void> saveOrUpdate(BuildContext context) async {
    if (isViewOnly) return;
    final job = selectedIssue;
    if (job == null) return;
    if (entries.isEmpty) {
      AppToast.warning('Please add at least one Box-Pcs entry');
      return;
    }
    if (issueDetId <= 0 || jobworkerId <= 0) {
      AppToast.error('Issue details missing. Open return again.');
      return;
    }

    final now = DateTime.now();
    DateTime formDate;
    try {
      final parsed =
      DateFormat('dd/MM/yyyy').parse(dateController.text.trim());
      formDate = DateTime(
        parsed.year,
        parsed.month,
        parsed.day,
        now.hour,
        now.minute,
        now.second,
        now.millisecond,
      );
    } catch (_) {
      formDate = now;
      dateController.text = DateFormat('dd/MM/yyyy').format(formDate);
    }
    final serialNo = int.tryParse(serialController.text.trim()) ?? 0;
    final updating = isEditing;

    final details = entries.map((entry) {
      final totalPcs = entry.totalPcs;
      return {
        'jobworkReturnDetailId': 0,
        'jobworkIssueDetId': issueDetId,
        'jobworkCategoryId': categoryId,
        'jobworkCategory': category,
        'number': issueNumber,
        'box': entry.box,
        'pcs': entry.pcs,
        'totalPCS': totalPcs,
        'rate': rate,
        'amount': totalPcs * rate,
        'description': description.isEmpty ? category : description,
        'imageUrl': imageUrl,
      };
    }).toList();

    final body = {
      'date': formDate.toUtc().toIso8601String(),
      'serialNo': serialNo,
      'jobworkerId': jobworkerId,
      'jobworkerName': jobworkerName,
      'remarks': remarkController.text.trim(),
      'returnDetail': details,
    };

    final apiName = updating
        ? '${Constants.updateJobworkReturn}/$editingReturnId'
        : Constants.saveJobworkReturn;

    try {
      final data = await APIFunction().apiCall(
        apiName: apiName,
        context: context,
        rawData: json.encode(body),
      );
      final responseData = data is String ? jsonDecode(data) : data;
      if (responseData is! Map<String, dynamic>) {
        AppToast.error(
          'Invalid ${updating ? 'update' : 'save'} return response',
        );
        return;
      }

      final model = JobworkReturnSaveResponse.fromJson(responseData);
      if (model.statusCode == 200) {
        entries.clear();
        selectedIssue = null;
        editingReturnId = 0;
        if (context.mounted) Navigator.of(context).pop();
        AppToast.success(
          model.responseMsg ??
              (updating ? 'Job Work Return updated' : 'Job Work Return saved'),
        );
        await loadIssuePendingListApi();
        await loadVerifiedReturnListApi();
      } else {
        AppToast.error(
          model.responseMsg ??
              'Failed to ${updating ? 'update' : 'save'} Return',
        );
      }
    } catch (e) {
      AppToast.error('${updating ? 'Update' : 'Save'} return error: $e');
    }
  }

  void confirmDeleteReturn(
    BuildContext context,
    JobWorkReturnRecord record,
  ) {
    if (record.itemId <= 0) {
      AppToast.error('Invalid Return Id');
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 55,
                width: 55,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.red,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Delete Return?',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: AppColor.navy,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Are you sure you want to delete RT-${record.serialNo}'
                '${record.jobMaster.isEmpty ? '' : ' (${record.jobMaster})'}?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: AppColor.navy.withOpacity(0.65),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColor.navy,
                        side: BorderSide(
                          color: AppColor.navy.withOpacity(0.15),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(dialogContext);
                        await deleteJobworkReturnApi(record.itemId);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Delete',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// PUT DeleteJobworkReturn/{JobworkReturnId}
  Future<void> deleteJobworkReturnApi(int jobworkReturnId) async {
    if (jobworkReturnId <= 0) {
      AppToast.error('Invalid Return Id');
      return;
    }
    try {
      final data = await PutAPIFunction().apiCall(
        apiName: '${Constants.deleteJobworkReturn}/$jobworkReturnId',
        context: Get.context!,
      );
      final responseData = data is String ? jsonDecode(data) : data;
      if (responseData is! Map) {
        AppToast.success('Return deleted');
        await loadIssuePendingListApi();
        return;
      }

      final map = Map<String, dynamic>.from(responseData);
      final status = map['statusCode'];
      final msg = map['responseMsg']?.toString();
      if (status == 200 || status == null) {
        AppToast.success(msg ?? 'Return deleted successfully');
        await loadIssuePendingListApi();
      } else {
        AppToast.error(msg ?? 'Failed to delete Return');
      }
    } catch (e) {
      AppToast.error('Delete return error: $e');
    }
  }
}
