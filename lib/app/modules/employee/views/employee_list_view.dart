import 'package:cj_jewellers/app/commons/all.dart';
import 'package:cj_jewellers/app/commons/preview_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cj_jewellers/app/commons/app_color.dart';
import 'package:cj_jewellers/app/commons/font_family.dart';
import 'package:cj_jewellers/app/modules/employee/controllers/employee_list_controller.dart';
import 'package:cj_jewellers/app/modules/employee/model/employee_model.dart';

class EmployeeListView extends GetView<EmployeeListController> {
  const EmployeeListView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<EmployeeListController>(
      builder: (c) {
        return CommonScreen(
          title: 'Employees',
          scaffoldColor: AppColor.cream,
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: TextField(
                    onChanged: c.setSearch,
                    decoration: InputDecoration(
                      hintText: 'Search employee',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Tap face icon to enroll',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColor.navy.withOpacity(0.55),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: !c.hasLoaded
                      ? const SizedBox.shrink()
                      : c.visibleEmployees.isEmpty
                      ? Center(
                    child: Text(
                      'No employees found',
                      style: TextStyle(
                        color: AppColor.navy.withOpacity(0.5),
                      ),
                    ),
                  )
                      : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: c.visibleEmployees.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final emp = c.visibleEmployees[index];
                      return _EmployeeTile(
                        employee: emp,
                        onFaceTap: () => c.openFaceEnroll(emp),
                        onDeleteTap: () => c.confirmDeleteFace(context, emp),
                      );
                    },
                  ),
                ),
              ],
            )
        );
      },
    );
  }
}

class _EmployeeTile extends StatelessWidget {
  const _EmployeeTile({
    required this.employee,
    required this.onFaceTap,
    required this.onDeleteTap,
  });

  final EmployeeModel employee;
  final VoidCallback onFaceTap;
  final VoidCallback onDeleteTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.goldDark.withOpacity(0.22)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: employee.hasFaceImage
                ? () => showImagePreview(
                      context,
                      employee.imageUrl,
                      employee.name,
                    )
                : null,
            child: CircleAvatar(
              radius: 22,
              backgroundColor: AppColor.navy.withOpacity(0.08),
              backgroundImage: employee.hasFaceImage
                  ? NetworkImage(employee.imageUrl)
                  : null,
              child: employee.hasFaceImage
                  ? null
                  : Text(
                      employee.name.isNotEmpty
                          ? employee.name[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                        fontFamily: FontFamily.semiBold,
                        color: AppColor.navy,
                        fontSize: 18,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  employee.name,
                  style: TextStyle(
                    fontFamily: FontFamily.semiBold,
                    fontSize: 15,
                    color: AppColor.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  employee.mobileNumber.isEmpty
                      ? 'ID ${employee.id}'
                      : employee.mobileNumber,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black.withOpacity(0.5),
                  ),
                ),
                if (employee.hasFace) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Face enrolled',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontFamily: FontFamily.semiBold,
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: employee.hasFace ? 'Face enrolled' : 'Add / scan face',
            onPressed: onFaceTap,
            icon: Icon(
              employee.hasFace
                  ? Icons.face_retouching_natural
                  : Icons.face_outlined,
              color: employee.hasFace
                  ? Colors.green.shade700
                  : AppColor.goldDark,
              size: 28,
            ),
          ),
          if (employee.hasFace)
            IconButton(
              tooltip: 'Delete face',
              onPressed: onDeleteTap,
              icon: Icon(
                Icons.delete_outline_rounded,
                color: Colors.red.shade500,
                size: 26,
              ),
            ),
        ],
      ),
    );
  }
}
