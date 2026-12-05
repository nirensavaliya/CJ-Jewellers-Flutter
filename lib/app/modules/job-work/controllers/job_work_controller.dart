import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide FormData;
import 'package:intl/intl.dart';
import 'package:cj_jewellers/app/api_common/api_function.dart';
import 'package:cj_jewellers/app/commons/all.dart';
import 'package:cj_jewellers/app/commons/get_storage_data.dart';
import 'package:cj_jewellers/app/modules/bottom_bar/model/get_item_list.dart';
import 'package:cj_jewellers/app/modules/job-work/model/job_work_model.dart';
import 'package:cj_jewellers/app/modules/job-work/model/jobwork_category_model.dart';
import 'package:cj_jewellers/app/modules/job-work/model/jobwork_issue_list_model.dart';
import 'package:cj_jewellers/app/modules/job-work/model/jobworker_list_model.dart';
import 'package:cj_jewellers/app/modules/quotation/model/new_serial_model.dart';

import '../../../commons/app_toast.dart';
import '../views/add_job_work_view.dart';

class JobWorkController extends GetxController {
  static const String _storageKey = 'JobWorkList';

  /// Legacy local dropdown — API list aane ke baad use nahi hota.
  static const List<String> jobMasterList = [];

  List<String> get jobMasterOptions {
    final options = jobworkers.map((e) => e.jobworkerName).toSet();
    if (selectedMaster.isNotEmpty) options.add(selectedMaster);
    return options.toList();
  }

  final List<JobworkerData> jobworkers = [];
  final List<JobworkCategoryData> categories = [];
  JobworkerData? selectedJobworker;
  JobworkCategoryData? selectedCategory;

  static const List<String> filters = [
    'All',
    'Pending',
    'Verify Pending',
    'In Progress',
    'Ready',
    'Delivered',
    'Returned',
  ];

  final List<JobWorkModel> jobs = [];
  String selectedFilter = 'All';
  String searchQuery = '';

  /// Add Job Work sirf Admin/Employee ko milega.
  bool canAddJobWork = false;

  /// Edit aur Delete sirf Admin ko milega.
  bool canManageJobWork = false;

  /// Null = naya Job Work, warna edit ho raha hai.
  JobWorkModel? editingJob;
  bool get isEditing => editingJob != null;

  /// Update ke liye pehli issueDetail line ka id.
  int editingIssueDetId = 0;


  // Add form ke controllers
  final dateController = TextEditingController();
  final serialController = TextEditingController();
  final itemNameController = TextEditingController();
  final numberController = TextEditingController();
  final pcsController = TextEditingController();
  final rateController = TextEditingController();
  final descriptionController = TextEditingController();
  final remarkController = TextEditingController();

  String selectedMaster = '';
  ItemData? selectedItem;
  Uint8List? signatureBytes;

  int get formNumber =>
      double.tryParse(numberController.text.trim())?.round() ?? 0;
  int get formPcs =>
      double.tryParse(pcsController.text.trim())?.round() ?? 0;
  double get formRate => double.tryParse(rateController.text.trim()) ?? 0;
  double get formAmount => formPcs * formRate;
  int get formTotalQty => formPcs;
  double get formTotalAmount => formAmount;

  String _fmtNum(num value) {
    if (value == value.roundToDouble()) return value.round().toString();
    return value.toString();
  }

  List<JobWorkModel> get visibleJobs {
    return jobs.where((job) {
      final matchFilter =
          selectedFilter == 'All' || job.status == selectedFilter;
      final text =
      '${job.serialNo} ${job.jobMaster} ${job.itemName}'.toLowerCase();
      return matchFilter && text.contains(searchQuery.toLowerCase());
    }).toList();
  }

  // Admin verify — local return records only (Customer Return alag controller)
  static const String _returnStorageKey = 'JobWorkReturnList';
  final List<JobWorkReturnRecord> returns = [];

  void _loadLocalReturns() {
    returns.clear();
    try {
      if (GetStorageData.containKey(_returnStorageKey)) {
        final data = GetStorageData.readObject(_returnStorageKey);
        if (data is List) {
          returns.addAll(
            data.map(
              (value) => JobWorkReturnRecord.fromJson(
                Map<String, dynamic>.from(value as Map),
              ),
            ),
          );
        }
      }
    } catch (_) {}
  }

  void _saveLocalReturns() {
    GetStorageData.saveObject(
      _returnStorageKey,
      returns.map((record) => record.toJson()).toList(),
    );
  }

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;
    if (args is Map) {
      final filter = args['initialFilter']?.toString();
      if (filter != null && filters.contains(filter)) {
        selectedFilter = filter;
      }
    }

    final isAdmin = GetStorageData.readBoolean(GetStorageData.isAdmin);
    final isEmployee = GetStorageData.readBoolean(GetStorageData.isEmployee);
    canAddJobWork = isAdmin || isEmployee;
    canManageJobWork = isAdmin;
    _loadLocalReturns();
    loadIssueListApi();
  }

  // ---------- Local save / load ----------
  void loadLocalJobs() {
    jobs.clear();
    try {
      if (GetStorageData.containKey(_storageKey)) {
        final data = GetStorageData.readObject(_storageKey);
        if (data is List) {
          jobs.addAll(
            data.map((e) => JobWorkModel.fromJson(
                Map<String, dynamic>.from(e as Map))),
          );
        }
      }
    } catch (_) {
    }
    update();
  }

  void _saveLocalJobs() {
    GetStorageData.saveObject(
      _storageKey,
      jobs.map((e) => e.toJson()).toList(),
    );
  }

  String _todayDisplay() => DateFormat('dd/MM/yyyy').format(DateTime.now());

  /// Calendar day only — IST me toUtc() se date peeche na chale
  String _apiDateString(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).toIso8601String();

  // ---------- Add form ki taiyari ----------
  void prepareAddForm() {
    editingJob = null;
    editingIssueDetId = 0;
    dateController.text = _todayDisplay();
    serialController.clear();
    itemNameController.clear();
    numberController.clear();
    pcsController.clear();
    rateController.clear();
    descriptionController.clear();
    remarkController.clear();
    selectedMaster = '';
    selectedItem = null;
    selectedJobworker = null;
    selectedCategory = null;
    signatureBytes = null;
    update();

    nextSerialNoApi();
    loadJobworkerListApi();
    loadJobworkCategoryListApi();
  }

  void openAddForm() {
    prepareAddForm();
    if (dateController.text.trim().isEmpty) {
      dateController.text = _todayDisplay();
    }
    Get.to(() => const AddJobWorkView());
  }

  void selectJobworker(JobworkerData? worker) {
    selectedJobworker = worker;
    selectedMaster = worker?.jobworkerName ?? '';
    update();
  }

  void selectCategory(JobworkCategoryData? category) {
    selectedCategory = category;
    itemNameController.text = category?.jobworkCategoryName ?? '';
    update();
  }

  void onRateOrPcsChanged(String _) => update();

  /// ---------- Edit: pehle APIs, phir screen ----------
  Future<void> openEditForm(JobWorkModel job) async {
    if (!canManageJobWork) return;
    if (job.jobworkIssueId <= 0) {
      AppToast.error('Invalid Job Work Id');
      return;
    }

    editingJob = job;
    editingIssueDetId = 0;
    signatureBytes = null;
    selectedJobworker = null;
    selectedCategory = null;
    dateController.clear();
    serialController.clear();
    numberController.clear();
    pcsController.clear();
    rateController.clear();
    descriptionController.clear();
    remarkController.clear();
    update();

    await Future.wait([
      loadJobworkerListApi(),
      loadJobworkCategoryListApi(),
    ]);

    final loaded = await loadIssueDataApi(job.jobworkIssueId);
    if (!loaded) return;

    Get.to(() => const AddJobWorkView());
  }

  Future<bool> loadIssueDataApi(int jobworkIssueId) async {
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

      _applyIssueDataToForm(model.data!.first);
      return true;
    } catch (e) {
      AppToast.error('IssueData error: $e');
      return false;
    }
  }

  void _applyIssueDataToForm(JobworkIssueData detail) {
    serialController.text = detail.serialNo.toString();
    remarkController.text = detail.remarks;

    // date: ISO / datetime → dd/MM/yyyy
    try {
      final parsed = DateTime.parse(detail.date);
      dateController.text = DateFormat('dd/MM/yyyy').format(parsed);
    } catch (_) {
      dateController.text = detail.date;
    }

    final workerMatch = jobworkers
        .where((w) => w.jobworkerId == detail.jobworkerId)
        .toList();
    if (workerMatch.isNotEmpty) {
      selectJobworker(workerMatch.first);
    } else if (detail.jobworkerId > 0) {
      final worker = JobworkerData(
        jobworkerId: detail.jobworkerId,
        jobworkerName: detail.jobworkerName,
      );
      if (!jobworkers.any((w) => w.jobworkerId == detail.jobworkerId)) {
        jobworkers.add(worker);
      }
      selectJobworker(worker);
    }

    if (detail.issueDetail.isNotEmpty) {
      final line = detail.issueDetail.first;
      editingIssueDetId = line.jobworkIssueDetId;
      numberController.text = _fmtNum(line.number);
      pcsController.text = _fmtNum(line.pcs);
      rateController.text = _fmtNum(line.rate);
      descriptionController.text = line.description;

      final catMatch = categories
          .where((c) => c.jobworkCategoryId == line.jobworkCategoryId)
          .toList();
      if (catMatch.isNotEmpty) {
        selectCategory(catMatch.first);
      } else if (line.jobworkCategoryId > 0) {
        final cat = JobworkCategoryData(
          jobworkCategoryId: line.jobworkCategoryId,
          jobworkCategoryName: line.jobworkCategory,
        );
        if (!categories
            .any((c) => c.jobworkCategoryId == cat.jobworkCategoryId)) {
          categories.add(cat);
        }
        selectCategory(cat);
      }
    }

    // Network sign URL edit me re-draw optional; naya sign nahi to empty jayega
    if (detail.signBase64string.startsWith('http')) {
      editingJob?.signImageUrl = detail.signBase64string;
    }
    signatureBytes = null;
    update();
  }

  /// ---------- Delete confirm + PUT API ----------
  void confirmDeleteJob(BuildContext context, JobWorkModel job) {
    if (!canManageJobWork) return;
    if (job.jobworkIssueId <= 0) {
      AppToast.error('Invalid Job Work Id');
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
                'Delete Job Work?',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: AppColor.navy,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Are you sure you want to delete JW-${job.serialNo}'
                '${job.jobMaster.isEmpty ? '' : ' (${job.jobMaster})'}?',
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
                        await deleteJobworkIssueApi(job);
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

  Future<void> deleteJobworkIssueApi(JobWorkModel job) async {
    try {
      final data = await PutAPIFunction().apiCall(
        apiName: '${Constants.deleteJobworkIssue}/${job.jobworkIssueId}',
        context: Get.context!,
      );
      final responseData = data is String ? jsonDecode(data) : data;
      if (responseData is! Map<String, dynamic>) {
        AppToast.success('Job Work deleted');
        await loadIssueListApi();
        return;
      }

      final status = responseData['statusCode'];
      final msg = responseData['responseMsg']?.toString();
      if (status == 200 || status == null) {
        AppToast.success(msg ?? 'Job Work deleted successfully');
        await loadIssueListApi();
      } else {
        AppToast.error(msg ?? 'Failed to delete Job Work');
      }
    } catch (e) {
      AppToast.error('Delete error: $e');
    }
  }

  Future<void> nextSerialNoApi() async {
    try {
      final data = await GetAPIFunction().apiCall(
        apiName: Constants.issueNextSerialNo,
        context: Get.context!,
        params: FormData.fromMap({}),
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
    } catch (_) {
      // API fail ho to Serial khali rahega, baaki form chalega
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
      if (responseData is! Map<String, dynamic>) return;

      final model = JobworkerListModel.fromJson(responseData);
      if (model.statusCode == 200) {
        jobworkers
          ..clear()
          ..addAll(model.data ?? []);
        update();
      }
    } catch (_) {}
  }

  Future<void> loadJobworkCategoryListApi() async {
    try {
      final data = await GetAPIFunction().apiCall(
        apiName: Constants.getJobworkCategoryList,
        context: Get.context!,
        params: FormData.fromMap({}),
        isLoading: false,
      );
      final responseData = data is String ? jsonDecode(data) : data;
      if (responseData is! Map<String, dynamic>) return;

      final model = JobworkCategoryListModel.fromJson(responseData);
      if (model.statusCode == 200) {
        categories
          ..clear()
          ..addAll(model.data ?? []);
        update();
      }
    } catch (_) {}
  }

  /// Admin Issue list — POST IssueList
  Future<void> loadIssueListApi({int jobworkerId = 0}) async {
    try {
      final now = DateTime.now().toUtc();
      final from = DateTime(now.year - 1, 1, 1).toUtc();
      final raw = json.encode({
        'fromDate': from.toIso8601String(),
        'toDate': now.toIso8601String(),
        'jobworkerId': jobworkerId,
      });

      print('loadIssueListApi-----${raw}');

      final data = await APIFunction().apiCall(
        apiName: Constants.issueList,
        context: Get.context!,
        rawData: raw,
      );
      final responseData = data is String ? jsonDecode(data) : data;
      if (responseData is! Map<String, dynamic>) return;

      final model = JobworkIssueListModel.fromJson(responseData);
      if (model.statusCode == 200) {
        jobs
          ..clear()
          ..addAll(
            (model.data ?? []).map(
              (e) => JobWorkModel.fromIssueListItem({
                'jobworkIssueId': e.jobworkIssueId,
                'serialNo': e.serialNo,
                'date': e.date,
                'jobworkerName': e.jobworkerName,
                'issuedBy': e.issuedBy,
                'signImageUrl': e.signImageUrl,
              }),
            ),
          );
        update();
      } else {
        AppToast.error(model.responseMsg ?? 'Failed to load Issue list');
      }
    } catch (e) {
      AppToast.error('Issue list error: $e');
    }
  }

  /// Item list — Master/GetItemList (legacy helper, optional)
  Future<void> loadItemListApi() async {
    if (Constants.itemList.isNotEmpty) return;
    try {
      final data = await GetAPIFunction().apiCall(
        apiName: Constants.getItemList,
        context: Get.context!,
        params: FormData.fromMap({}),
      );
      final responseData = data is String ? jsonDecode(data) : data;
      if (responseData is! Map<String, dynamic>) return;

      final model = GetItemListModel.fromJson(responseData);
      if (model.statusCode == 200) {
        Constants.itemList = model.data ?? [];
        update();
      }
    } catch (_) {}
  }

  DateTime? _parseFormDate() {
    try {
      final parsed =
          DateFormat('dd/MM/yyyy').parse(dateController.text.trim());
      return DateTime(parsed.year, parsed.month, parsed.day);
    } catch (_) {
      return null;
    }
  }

  Future<void> selectDate(BuildContext context) async {
    final today = DateTime.now();
    final initial = _parseFormDate() ?? DateTime(today.year, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2015, 8),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      dateController.text = DateFormat('dd/MM/yyyy').format(picked);
      update();
    }
  }

  void selectItem(ItemData item) {
    selectedItem = item;
    itemNameController.text = item.itemName ?? '';
    update();
  }

  void setSignature(Uint8List bytes) {
    signatureBytes = bytes;
    update();
  }

  void clearSignature() {
    signatureBytes = null;
    update();
  }

  void setFilter(String filter) {
    selectedFilter = filter;
    update();
  }

  void setSearch(String value) {
    searchQuery = value;
    update();
  }

  /// ---------- Save / Update ----------
  Future<void> saveJob(BuildContext context) async {
    if (selectedJobworker == null) {
      AppToast.warning('Please select Job Worker');
      return;
    }
    if (selectedCategory == null) {
      AppToast.warning('Please select Job Work Category');
      return;
    }
    if (formNumber <= 0) {
      AppToast.warning('Please enter Number');
      return;
    }
    if (formPcs <= 0) {
      AppToast.warning('Please enter Pcs');
      return;
    }
    if (formRate <= 0) {
      AppToast.warning('Please enter Rate');
      return;
    }

    final now = DateTime.now();
    final formDate = _parseFormDate() ??
        DateTime(now.year, now.month, now.day);
    if (dateController.text.trim().isEmpty) {
      dateController.text = DateFormat('dd/MM/yyyy').format(formDate);
    }
    final serialNo = int.tryParse(serialController.text.trim()) ?? 0;
    final signBase64 =
        signatureBytes == null ? '' : base64Encode(signatureBytes!);

    final body = {
      'date': _apiDateString(formDate),
      'serialNo': serialNo,
      'jobworkerId': selectedJobworker!.jobworkerId,
      'jobworkerName': selectedJobworker!.jobworkerName,
      'remarks': remarkController.text.trim(),
      'signBase64string': signBase64,
      'totalQty': formTotalQty,
      'totalAmount': formTotalAmount,
      'issueDetail': [
        {
          'jobworkIssueDetId': isEditing ? editingIssueDetId : 0,
          'jobworkCategoryId': selectedCategory!.jobworkCategoryId,
          'jobworkCategory': selectedCategory!.jobworkCategoryName,
          'number': formNumber,
          'pcs': formPcs,
          'rate': formRate,
          'amount': formAmount,
          'description': descriptionController.text.trim().isEmpty
              ? selectedCategory!.jobworkCategoryName
              : descriptionController.text.trim(),
          'imageBase64': '',
        },
      ],
    };

    print('saveJob--------${body}');

    final isUpdate = isEditing && (editingJob?.jobworkIssueId ?? 0) > 0;
    final apiName = isUpdate
        ? '${Constants.updateJobworkIssue}/${editingJob!.jobworkIssueId}'
        : Constants.saveJobworkIssue;

    try {
      final data = await APIFunction().apiCall(
        apiName: apiName,
        context: context,
        rawData: json.encode(body),
      );
      final responseData = data is String ? jsonDecode(data) : data;
      if (responseData is! Map<String, dynamic>) {
        AppToast.error('Invalid ${isUpdate ? 'update' : 'save'} response');
        return;
      }

      final model = JobworkIssueSaveResponse.fromJson(responseData);
      if (model.statusCode == 200) {
        editingJob = null;
        editingIssueDetId = 0;
        if (context.mounted) Navigator.of(context).pop();
        AppToast.success(
          model.responseMsg ??
              (isUpdate ? 'Job Work updated' : 'Job Work saved'),
        );
        await loadIssueListApi();
      } else {
        AppToast.error(
          model.responseMsg ??
              'Failed to ${isUpdate ? 'update' : 'save'} Job Work',
        );
      }
    } catch (e) {
      AppToast.error('${isUpdate ? 'Update' : 'Save'} error: $e');
    }
  }

   /// ---------- Return Verify (Admin) ----------
  bool get canVerifyReturn =>
      GetStorageData.readBoolean(GetStorageData.isAdmin);

  final Set<JobWorkReturnEntry> selectedVerify = {};
  Uint8List? verifySignBytes;

  List<JobWorkReturnRecord> get pendingReturns => returns
      .where((r) => r.entries.any((e) => !e.isVerified))
      .toList();

  void prepareVerify() {
    loadIssueListApi();
    _loadLocalReturns();
    selectedVerify.clear();
    verifySignBytes = null;
    update();
  }

  @override
  void onClose() {
    dateController.dispose();
    serialController.dispose();
    itemNameController.dispose();
    numberController.dispose();
    pcsController.dispose();
    rateController.dispose();
    descriptionController.dispose();
    remarkController.dispose();
    super.onClose();
  }

  void toggleVerify(JobWorkReturnEntry entry) {
    if (!selectedVerify.remove(entry)) selectedVerify.add(entry);
    verifySignBytes = null;
    update();
  }

  void setVerifySign(Uint8List bytes) {
    verifySignBytes = bytes;
    update();
  }

  bool _hasUnverified(String serialNo, int itemId) => returns.any((r) =>
  r.serialNo == serialNo &&
      r.itemId == itemId &&
      r.entries.any((e) => !e.isVerified));

  void saveVerify(BuildContext context) {
    if (!canVerifyReturn) return;
    if (selectedVerify.isEmpty) {
      AppToast.warning('Please select Verify');
      return;
    }
    if (verifySignBytes == null) {
      AppToast.warning('Please add Sign');
      return;
    }

    final sign = base64Encode(verifySignBytes!);
    for (final entry in selectedVerify) {
      entry.isVerified = true;
      entry.verifySignature = sign;
    }

    for (final job in jobs) {
      if (job.returnedPcs >= job.pcs &&
          !_hasUnverified(job.serialNo, job.itemId)) {
        job.status = 'Returned';
      }
    }

    _saveLocalReturns();
    _saveLocalJobs();
    selectedVerify.clear();
    verifySignBytes = null;
    update();
    AppToast.success('Return verified');
  }

}