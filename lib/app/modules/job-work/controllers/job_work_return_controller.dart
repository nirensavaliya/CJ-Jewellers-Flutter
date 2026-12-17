import 'dart:convert';
import 'dart:developer' as dev;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide FormData;
import 'package:intl/intl.dart';
import 'dart:math' show max, log;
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

enum ReturnPackKind { box, panni, card }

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
  final remarkController = TextEditingController();

  bool draftIsBox = true;
  bool draftIsPanni = false;
  bool draftIsCard = false;
  final perBoxPcsController = TextEditingController();
  final boxCountController = TextEditingController();
  final returnBoxCountController = TextEditingController();
  final returnPerBoxPcsController = TextEditingController();
  final perPanniPcsController = TextEditingController();
  final panniCountController = TextEditingController();
  final perCardPcsController = TextEditingController();
  final cardCountController = TextEditingController();
  final damagePcsController = TextEditingController();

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
  num issueAmount = 0;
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

  int get totalCount => entries.fold(0, (sum, e) => sum + e.totalCount);
  int get totalBoxes => totalCount;
  int get entryTotalPcs => entries.fold(0, (sum, e) => sum + e.totalPcs);
  int get entryTotalDamage => entries.fold(0, (sum, e) => sum + e.damagePcs);
  int get alreadyReturnedPcs => selectedIssue?.returnedPcs ?? 0;
  int get remainingBefore => selectedIssue?.remainingPcs ?? 0;
  int get remainingAfter {
    final used = (!isViewOnly && !isEditing)
        ? entryTotalPcs +
            addReturnTotalPcs +
            entryTotalDamage +
            addReturnDamagePcs
        : entryTotalPcs;
    final v = remainingBefore - used;
    return v < 0 ? 0 : v;
  }

  int get addReturnBoxCount => _toInt(returnBoxCountController);
  int get addReturnPerBoxPcs => _toInt(returnPerBoxPcsController);
  int get addReturnTotalPcs => addReturnBoxCount * addReturnPerBoxPcs;
  int get addReturnDamagePcs => _toInt(damagePcsController);

  num get remainingAmount {
    final pcs = selectedIssue?.pcs ?? 0;
    if (issueAmount > 0 && pcs > 0) {
      return issueAmount * (remainingBefore / pcs);
    }
    return remainingBefore * rate;
  }

  num _returnAmountForPcs(int returnPcs) => returnPcs * rate;

  bool _exceedsRemainingAmount(int returnPcs) {
    if (returnPcs <= 0) return false;
    if (rate <= 0 && issueAmount <= 0) return false;
    return _returnAmountForPcs(returnPcs) > remainingAmount + 0.001;
  }

  int _toInt(TextEditingController c) =>
      int.tryParse(c.text.trim()) ?? 0;

  int draftPackTotal(ReturnPackKind kind) {
    switch (kind) {
      case ReturnPackKind.box:
        return draftIsBox
            ? _toInt(perBoxPcsController) * _toInt(boxCountController)
            : 0;
      case ReturnPackKind.panni:
        return draftIsPanni
            ? _toInt(perPanniPcsController) * _toInt(panniCountController)
            : 0;
      case ReturnPackKind.card:
        return draftIsCard
            ? _toInt(perCardPcsController) * _toInt(cardCountController)
            : 0;
    }
  }

  int get draftTotalPcs {
    // Panni/Card Add Return me hidden hain, isliye sirf Box count hota hai.
    if (!isViewOnly && !isEditing) return addReturnTotalPcs;
    return draftPackTotal(ReturnPackKind.box);
  }

  /// Add Return: added entries + current lower Box × Pcs.
  int get displayTotalPcs {
    if (!isViewOnly && !isEditing) {
      return entryTotalPcs + addReturnTotalPcs;
    }
    return entryTotalPcs;
  }

  int get displayTotalCount {
    if (!isViewOnly && !isEditing) {
      return totalCount + addReturnBoxCount;
    }
    return totalCount;
  }

  int get displayDamagePcs {
    if (!isViewOnly && !isEditing) {
      return entryTotalDamage + addReturnDamagePcs;
    }
    return entryTotalDamage;
  }

  List<MapEntry<int, JobWorkReturnEntry>> get boxEntries => entries
      .asMap()
      .entries
      .where((e) => e.value.isBox)
      .toList();

  List<MapEntry<int, JobWorkReturnEntry>> get panniEntries => entries
      .asMap()
      .entries
      .where((e) => e.value.isPanni)
      .toList();

  List<MapEntry<int, JobWorkReturnEntry>> get cardEntries => entries
      .asMap()
      .entries
      .where((e) => e.value.isCard)
      .toList();

  void setDraftIsBox(bool? v) {
    draftIsBox = v ?? false;
    if (!draftIsBox) {
      boxCountController.clear();
      perBoxPcsController.clear();
    }
    update();
  }

  void setDraftIsPanni(bool? v) {
    draftIsPanni = v ?? false;
    if (!draftIsPanni) {
      panniCountController.clear();
      perPanniPcsController.clear();
    }
    update();
  }

  void setDraftIsCard(bool? v) {
    draftIsCard = v ?? false;
    if (!draftIsCard) {
      cardCountController.clear();
      perCardPcsController.clear();
    }
    update();
  }

  void onDraftChanged(String _) => update();

  void onIssuedPcsChanged(String value) {
    returnPerBoxPcsController.text = value;
    update();
  }

  void _clearDraftPackFields({bool resetChecks = false}) {
    if (resetChecks) {
      draftIsBox = true;
      draftIsPanni = false;
      draftIsCard = false;
      perBoxPcsController.clear();
      boxCountController.clear();
      returnBoxCountController.clear();
      returnPerBoxPcsController.clear();
      perPanniPcsController.clear();
      panniCountController.clear();
      perCardPcsController.clear();
      cardCountController.clear();
      damagePcsController.clear();
    }
  }

  void _clearDraftForKind(ReturnPackKind kind) {
    switch (kind) {
      case ReturnPackKind.box:
        boxCountController.clear();
        perBoxPcsController.clear();
        break;
      case ReturnPackKind.panni:
        panniCountController.clear();
        perPanniPcsController.clear();
        break;
      case ReturnPackKind.card:
        cardCountController.clear();
        perCardPcsController.clear();
        break;
    }
  }

  @override
  void onClose() {
    dateController.dispose();
    serialController.dispose();
    remarkController.dispose();
    perBoxPcsController.dispose();
    boxCountController.dispose();
    returnBoxCountController.dispose();
    returnPerBoxPcsController.dispose();
    perPanniPcsController.dispose();
    panniCountController.dispose();
    perCardPcsController.dispose();
    cardCountController.dispose();
    damagePcsController.dispose();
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
    remarkController.clear();
    _clearDraftPackFields(resetChecks: true);
    entries.clear();
    jobworkerId = 0;
    jobworkerName = '';
    issueDetId = 0;
    categoryId = 0;
    category = '';
    issueNumber = 0;
    rate = 0;
    issueAmount = 0;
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
    issueAmount = item.pcs * item.rate;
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
    await _prefillPacksFromIssueData(
      item.jobworkIssueId,
      issueDetId: item.jobworkIssueDetId,
    );
    await _returnNextSerialNoApi();
    Get.to(() => const ReturnJobWorkView());
  }

  String _packFieldText(num value) {
    if (value <= 0) return '';
    return value.truncate().toString();
  }

  void _prefillPackFields({
    required bool isBox,
    required num perBoxPcs,
    required num boxCount,
    required bool isPanni,
    required num perPanniPcs,
    required num panniCount,
    required bool isCard,
    required num perCardPcs,
    required num cardCount,
  }) {
    draftIsBox = isBox || perBoxPcs > 0 || boxCount > 0;
    // Panni/Card UI hidden — calculation me include nahi
    draftIsPanni = false;
    draftIsCard = false;

    perBoxPcsController.text = draftIsBox ? _packFieldText(perBoxPcs) : '';
    boxCountController.text = draftIsBox ? _packFieldText(boxCount) : '';
    returnBoxCountController.clear();
    returnPerBoxPcsController.text = perBoxPcsController.text;
    perPanniPcsController.clear();
    panniCountController.clear();
    perCardPcsController.clear();
    cardCountController.clear();
  }

  Future<void> _prefillPacksFromIssueData(
    int jobworkIssueId, {
    required int issueDetId,
  }) async {
    final ctx = Get.context;
    if (ctx == null || jobworkIssueId <= 0) return;

    try {
      final data = await GetAPIFunction().apiCall(
        apiName: '${Constants.issueData}/$jobworkIssueId',
        context: ctx,
        params: FormData.fromMap({}),
      );
      final responseData = data is String ? jsonDecode(data) : data;
      if (responseData is! Map) return;

      final model = JobworkIssueDataModel.fromJson(
        Map<String, dynamic>.from(responseData),
      );
      if (model.statusCode != 200 ||
          model.data == null ||
          model.data!.isEmpty) {
        return;
      }

      final details = model.data!.first.issueDetail;
      if (details.isEmpty) return;

      final line = details.firstWhere(
        (e) => e.jobworkIssueDetId == issueDetId,
        orElse: () => details.first,
      );

      if (line.amount > 0) issueAmount = line.amount;
      if (line.rate > 0) rate = line.rate;

      _prefillPackFields(
        isBox: line.isBox,
        perBoxPcs: line.perBoxPcs,
        boxCount: line.boxCount,
        isPanni: line.isPanni,
        perPanniPcs: line.perPanniPcs,
        panniCount: line.panniCount,
        isCard: line.isCard,
        perCardPcs: line.perCardPcs,
        cardCount: line.cardCount,
      );
      update();
    } catch (e) {
      debugPrint('Prefill pack fields error: $e');
    }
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

    await _prefillPacksFromIssueData(
      job.jobworkIssueId,
      issueDetId: issueDetId,
    );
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
      issueAmount = line.amount > 0 ? line.amount : line.totalPCS * line.rate;
      description = line.description;
      imageUrl = line.imageUrl.startsWith('http') ? line.imageUrl : '';

      for (final d in detail.returnDetail) {
        final parsed = JobWorkReturnEntry.fromJson({
          'isBox': d.isBox,
          'perBoxPcs': d.perBoxPcs,
          'boxCount': d.boxCount,
          'isPanni': d.isPanni,
          'perPanniPcs': d.perPanniPcs,
          'panniCount': d.panniCount,
          'isCard': d.isCard,
          'perCardPcs': d.perCardPcs,
          'cardCount': d.cardCount,
          'damagePcs': d.damagePcs,
          'box': d.box,
          'pcs': d.pcs,
        });
        // Split multi-pack details into one entry per pack type
        var damageAssigned = false;
        if (parsed.isBox) {
          entries.add(
            JobWorkReturnEntry(
              isBox: true,
              boxCount: parsed.boxCount,
              perBoxPcs: parsed.perBoxPcs,
              damagePcs: damageAssigned ? 0 : parsed.damagePcs,
            ),
          );
          damageAssigned = true;
        }
        if (parsed.isPanni) {
          entries.add(
            JobWorkReturnEntry(
              isPanni: true,
              panniCount: parsed.panniCount,
              perPanniPcs: parsed.perPanniPcs,
              damagePcs: damageAssigned ? 0 : parsed.damagePcs,
            ),
          );
          damageAssigned = true;
        }
        if (parsed.isCard) {
          entries.add(
            JobWorkReturnEntry(
              isCard: true,
              cardCount: parsed.cardCount,
              perCardPcs: parsed.perCardPcs,
              damagePcs: damageAssigned ? 0 : parsed.damagePcs,
            ),
          );
        }
      }
      draftIsBox = boxEntries.isNotEmpty || draftIsBox;
      draftIsPanni = panniEntries.isNotEmpty;
      draftIsCard = cardEntries.isNotEmpty;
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
          final image = e['imageUrl']?.toString() ?? '';
          final entry = JobWorkReturnEntry.fromJson(e);

          final existing = byReturn[returnId];
          if (existing == null) {
            byReturn[returnId] = JobWorkReturnRecord(
              serialNo: serial,
              date: _formatListDate(date),
              itemId: returnId,
              itemName: category,
              jobMaster: worker,
              entries: [
                if (entry.totalPcs > 0 || entry.damagePcs > 0) entry,
              ],
              signImageUrl: image.startsWith('http') ? image : '',
            );
          } else {
            final entries = List<JobWorkReturnEntry>.from(existing.entries);
            if (entry.totalPcs > 0 || entry.damagePcs > 0) {
              entries.add(entry);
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
        issueAmount = line.amount > 0 ? line.amount : line.pcs * line.rate;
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

  void addReturnedBoxEntry(BuildContext context) {
    final job = selectedIssue;
    if (job == null) return;

    if (addReturnBoxCount <= 0 || addReturnPerBoxPcs <= 0) {
      AppToast.warning('Please enter Box and Pcs');
      return;
    }
    if (addReturnTotalPcs <= 0) {
      AppToast.warning('Total Pcs must be greater than 0');
      return;
    }

    final damage = _toInt(damagePcsController);
    final damagePcs = damage < 0 ? 0 : damage;
    if (job.pcs > 0 &&
        alreadyReturnedPcs +
                entryTotalPcs +
                addReturnTotalPcs +
                entryTotalDamage +
                damagePcs >
            job.pcs) {
      AppToast.error('Cannot return more than the remaining pieces.');
      return;
    }
    if (_exceedsRemainingAmount(entryTotalPcs + addReturnTotalPcs)) {
      AppToast.error('Cannot return more than the remaining amount.');
      return;
    }

    entries.add(
      JobWorkReturnEntry(
        isBox: true,
        boxCount: addReturnBoxCount,
        perBoxPcs: addReturnPerBoxPcs,
        damagePcs: damagePcs,
      ),
    );
    returnBoxCountController.clear();
    returnPerBoxPcsController.text = perBoxPcsController.text;
    damagePcsController.clear();
    update();
  }

  void addPackEntry(BuildContext context, ReturnPackKind kind) {
    final job = selectedIssue;
    if (job == null) return;

    final damage = _toInt(damagePcsController);
    late final JobWorkReturnEntry entry;

    switch (kind) {
      case ReturnPackKind.box:
        if (!draftIsBox) {
          AppToast.warning('Please enable Box');
          return;
        }
        final count = _toInt(boxCountController);
        final per = _toInt(perBoxPcsController);
        if (count <= 0 || per <= 0) {
          AppToast.warning('Please enter Box and Pcs');
          return;
        }
        entry = JobWorkReturnEntry(
          isBox: true,
          boxCount: count,
          perBoxPcs: per,
          damagePcs: damage < 0 ? 0 : damage,
        );
        break;
      case ReturnPackKind.panni:
        if (!draftIsPanni) {
          AppToast.warning('Please enable Panni');
          return;
        }
        final count = _toInt(panniCountController);
        final per = _toInt(perPanniPcsController);
        if (count <= 0 || per <= 0) {
          AppToast.warning('Please enter Panni and Pcs');
          return;
        }
        entry = JobWorkReturnEntry(
          isPanni: true,
          panniCount: count,
          perPanniPcs: per,
          damagePcs: damage < 0 ? 0 : damage,
        );
        break;
      case ReturnPackKind.card:
        if (!draftIsCard) {
          AppToast.warning('Please enable Card');
          return;
        }
        final count = _toInt(cardCountController);
        final per = _toInt(perCardPcsController);
        if (count <= 0 || per <= 0) {
          AppToast.warning('Please enter Card and Pcs');
          return;
        }
        entry = JobWorkReturnEntry(
          isCard: true,
          cardCount: count,
          perCardPcs: per,
          damagePcs: damage < 0 ? 0 : damage,
        );
        break;
    }

    if (entry.totalPcs <= 0) {
      AppToast.warning('Total Pcs must be greater than 0');
      return;
    }

    if (job.pcs > 0 &&
        alreadyReturnedPcs + entryTotalPcs + entry.totalPcs > job.pcs) {
      AppToast.error('Cannot return more than the remaining pieces.');
      return;
    }
    if (_exceedsRemainingAmount(entryTotalPcs + entry.totalPcs)) {
      AppToast.error('Cannot return more than the remaining amount.');
      return;
    }

    entries.add(entry);
    _clearDraftForKind(kind);
    damagePcsController.clear();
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

    if (!isEditing) {
      if (addReturnBoxCount > 0 || addReturnPerBoxPcs > 0) {
        if (addReturnBoxCount <= 0 || addReturnPerBoxPcs <= 0) {
          AppToast.warning('Please enter Box and Pcs');
          return;
        }
        final draftDamage = addReturnDamagePcs < 0 ? 0 : addReturnDamagePcs;
        if (job.pcs > 0 &&
            alreadyReturnedPcs +
                    entryTotalPcs +
                    addReturnTotalPcs +
                    entryTotalDamage +
                    draftDamage >
                job.pcs) {
          AppToast.error('Cannot return more than the remaining pieces.');
          return;
        }
        if (_exceedsRemainingAmount(entryTotalPcs + addReturnTotalPcs)) {
          AppToast.error('Cannot return more than the remaining amount.');
          return;
        }
        entries.add(
          JobWorkReturnEntry(
            isBox: true,
            boxCount: addReturnBoxCount,
            perBoxPcs: addReturnPerBoxPcs,
          ),
        );
        returnBoxCountController.clear();
      }
      if (entries.isEmpty) {
        AppToast.warning('Please add at least one return entry');
        return;
      }
      final leftoverDamage = addReturnDamagePcs < 0 ? 0 : addReturnDamagePcs;
      if (job.pcs > 0 &&
          alreadyReturnedPcs +
                  entryTotalPcs +
                  entryTotalDamage +
                  leftoverDamage >
              job.pcs) {
        AppToast.error('Cannot return more than the remaining pieces.');
        return;
      }
      if (_exceedsRemainingAmount(entryTotalPcs)) {
        AppToast.error('Cannot return more than the remaining amount.');
        return;
      }
    } else if (entries.isEmpty) {
      AppToast.warning('Please add at least one return entry');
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
    final damageFromField = _toInt(damagePcsController);

    final boxes = entries.where((e) => e.isBox).toList();
    final pannis = entries.where((e) => e.isPanni).toList();
    final cards = entries.where((e) => e.isCard).toList();
    final rowCount = [boxes.length, pannis.length, cards.length].reduce(max);

    final details = List.generate(rowCount, (i) {
      final box = i < boxes.length ? boxes[i] : null;
      final panni = i < pannis.length ? pannis[i] : null;
      final card = i < cards.length ? cards[i] : null;

      final totalPcs = (box?.totalPcs ?? 0) +
          (panni?.totalPcs ?? 0) +
          (card?.totalPcs ?? 0);

      var damagePcs = (box?.damagePcs ?? 0) +
          (panni?.damagePcs ?? 0) +
          (card?.damagePcs ?? 0);
      if (i == 0) damagePcs += damageFromField;

      return {
        'jobworkReturnDetailId': 0,
        'jobworkIssueDetId': issueDetId,
        'jobworkCategoryId': categoryId,
        'jobworkCategory': category,
        'number': issueNumber,
        'rate': rate,
        'amount': totalPcs * rate,
        'description': description.isEmpty ? category : description,
        'imageUrl': imageUrl,
        'isBox': box != null,
        'perBoxPcs': box?.perBoxPcs ?? 0,
        'boxCount': box?.boxCount ?? 0,
        'isPanni': panni != null,
        'perPanniPcs': panni?.perPanniPcs ?? 0,
        'panniCount': panni?.panniCount ?? 0,
        'isCard': card != null,
        'perCardPcs': card?.perCardPcs ?? 0,
        'cardCount': card?.cardCount ?? 0,
        'totalPCS': totalPcs,
        'damagePcs': damagePcs,
      };
    });

    final body = {
      'date': formDate.toUtc().toIso8601String(),
      'serialNo': serialNo,
      'jobworkerId': jobworkerId,
      'jobworkerName': jobworkerName,
      'remarks': remarkController.text.trim(),
      'returnDetail': details,
    };

    dev.log(jsonEncode(body), name: 'RETURN_BODY');

    print(
      const JsonEncoder.withIndent('  ').convert(
        Map<String, dynamic>.from(body)..remove('returnDetail'),
      ),
    );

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
