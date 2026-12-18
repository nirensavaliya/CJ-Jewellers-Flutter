import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:get/get.dart' hide FormData;
import 'package:cj_jewellers/app/api_common/api_function.dart';
import 'package:cj_jewellers/app/commons/all.dart';
import 'package:cj_jewellers/app/commons/app_toast.dart';
import 'package:cj_jewellers/app/modules/employee/model/employee_model.dart';
import 'package:cj_jewellers/app/routes/app_pages.dart';

class EmployeeListController extends GetxController {
  final List<EmployeeModel> employees = [];
  String searchQuery = '';
  bool hasLoaded = false;

  List<EmployeeModel> get visibleEmployees {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return List.from(employees);
    return employees
        .where(
          (e) =>
              e.name.toLowerCase().contains(q) ||
              e.mobileNumber.toLowerCase().contains(q) ||
              e.id.toString().contains(q),
        )
        .toList();
  }

  @override
  void onReady() {
    super.onReady();
    loadEmployees();
  }

  Future<void> loadEmployees({bool showLoader = true}) async {
    final ctx = Get.context;
    if (ctx == null) return;

    try {
      final data = await GetAPIFunction().apiCall(
        apiName: Constants.getEmployeeFaceBiometricList,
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
        AppToast.error('Invalid employee response');
        employees.clear();
        hasLoaded = true;
        update();
        return;
      }

      final model = EmployeeFaceBiometricListModel.fromJson(map);
      if (model.statusCode == 200) {
        employees
          ..clear()
          ..addAll(model.data ?? []);
      } else {
        employees.clear();
        AppToast.error(model.responseMsg ?? 'Failed to load employees');
      }
    } catch (e) {
      employees.clear();
      AppToast.error('Employee list error: $e');
    }

    hasLoaded = true;
    update();
  }

  void setSearch(String value) {
    searchQuery = value;
    update();
  }

  Future<void> openFaceEnroll(EmployeeModel employee) async {
    if (employee.hasFace) {
      AppToast.success('Face already added for ${employee.name}');
      return;
    }
    final result = await Get.toNamed(
      Routes.FACE_ENROLL,
      arguments: {
        'employeeId': employee.id,
        'employeeName': employee.name,
      },
    );
    if (result == true) {
      final idx = employees.indexWhere((e) => e.id == employee.id);
      if (idx >= 0) {
        employees[idx] = employees[idx].copyWith(embeddingRegistered: true);
        update();
      }
      await loadEmployees();
    }
  }

  void confirmDeleteFace(BuildContext context, EmployeeModel employee) {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(
            'Delete face?',
            style: TextStyle(
              fontFamily: FontFamily.semiBold,
              color: AppColor.navy,
            ),
          ),
          content: Text(
            'Remove enrolled face for ${employee.name}?',
            style: TextStyle(color: AppColor.navy.withValues(alpha: 0.8)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                deleteEmployeeFace(employee);
              },
              child: Text(
                'Delete',
                style: TextStyle(color: Colors.red.shade600),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> deleteEmployeeFace(EmployeeModel employee) async {
    final ctx = Get.context;
    if (ctx == null) return;

    try {
      final data = await PutAPIFunction().apiCall(
        apiName: '${Constants.deleteEmployeeFace}/${employee.id}',
        context: ctx,
      );

      Map<String, dynamic>? map;
      if (data is String) {
        final decoded = jsonDecode(data);
        if (decoded is Map) map = Map<String, dynamic>.from(decoded);
      } else if (data is Map) {
        map = Map<String, dynamic>.from(data);
      }

      final status = int.tryParse(map?['statusCode']?.toString() ?? '') ?? 0;
      final msg = map?['responseMsg']?.toString();
      if (map == null || status == 200 || status == 0) {
        AppToast.success(msg ?? 'Face deleted successfully');
        final idx = employees.indexWhere((e) => e.id == employee.id);
        if (idx >= 0) {
          employees[idx] = employees[idx].copyWith(
            embeddingRegistered: false,
            faceEmbedding: const [],
            imageUrl: '',
          );
          update();
        }
        await loadEmployees();
      } else {
        AppToast.error(msg ?? 'Failed to delete face');
      }
    } catch (e) {
      AppToast.error('Delete face error: $e');
    }
  }
}
