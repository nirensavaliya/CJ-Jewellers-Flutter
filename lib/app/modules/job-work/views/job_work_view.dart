import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:cj_jewellers/app/commons/all.dart';
import 'package:cj_jewellers/app/modules/job-work/controllers/job_work_controller.dart';
import 'package:cj_jewellers/app/modules/job-work/model/job_work_model.dart';

class JobWorkView extends GetView<JobWorkController> {
  const JobWorkView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<JobWorkController>(
      builder: (controller) {
        return CommonScreen(
          title: 'Job Works',
          scaffoldColor: AppColor.cream,
          floatingActionButton: controller.canAddJobWork
              ? FloatingActionButton.extended(
                  onPressed: controller.openAddForm,
                  backgroundColor: AppColor.navy,
                  foregroundColor: AppColor.navy,
                  icon: const Icon(Icons.add, color: AppColor.cream),
                  label: Text(
                    'Add Job Work',
                    style: TextStyle(
                      fontFamily: FontFamily.semiBold,
                      color: AppColor.cream,
                    ),
                  ),
                )
              : null,
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: TextField(
                  onChanged: controller.setSearch,
                  cursorColor: AppColor.goldDark,
                  style: TextStyle(
                    color: AppColor.navy,
                    fontFamily: FontFamily.medium,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search job, master, item...',
                    hintStyle: const TextStyle(color: Colors.black38),
                    prefixIcon:
                        const Icon(Icons.search, color: AppColor.goldDark),
                    filled: true,
                    fillColor: Colors.white,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          BorderSide(color: Colors.black.withOpacity(0.10)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          const BorderSide(color: AppColor.gold, width: 1.4),
                    ),
                  ),
                ),
              ),
              if (controller.canAddJobWork)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      for (final filter in JobWorkController.filters) ...[
                        ChoiceChip(
                          label: Text(filter),
                          selected: controller.selectedFilter == filter,
                          showCheckmark: false,
                          onSelected: (_) => controller.setFilter(filter),
                          selectedColor: AppColor.gold,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            fontFamily: FontFamily.semiBold,
                            fontSize: 12,
                            color: controller.selectedFilter == filter
                                ? AppColor.cream
                                : AppColor.navy,
                          ),
                          side: BorderSide(
                            color: AppColor.goldDark.withOpacity(0.45),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              Expanded(
                child: controller.visibleJobs.isEmpty
                    ? Center(
                        child: Text(
                          'No job works found',
                          style: TextStyle(
                            color: AppColor.navy.withOpacity(0.45),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                        itemCount: controller.visibleJobs.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (_, index) {
                          final job = controller.visibleJobs[index];
                          return _JobCard(
                            job: job,
                            onEdit: controller.canManageJobWork &&
                                    job.status != 'Returned'
                                ? () => controller.openEditForm(job)
                                : null,
                            onDelete: controller.canManageJobWork
                                ? () =>
                                    controller.confirmDeleteJob(context, job)
                                : null,
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({
    required this.job,
    this.onEdit,
    this.onDelete,
  });

  final JobWorkModel job;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final Color statusColor = job.status == 'Pending'
        ? Colors.orange.shade800
        : job.status == 'Verify Pending'
        ? Colors.blue.shade700
        : Colors.green.shade700;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.goldDark.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                job.serialNo.isEmpty ? 'JW' : 'JW-${job.serialNo}',
                style: TextStyle(
                  fontFamily: FontFamily.semiBold,
                  fontSize: 12,
                  color: AppColor.goldDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  job.date,
                  style: const TextStyle(fontSize: 11, color: Colors.black45),
                ),
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  job.status,
                  style: TextStyle(
                    fontFamily: FontFamily.semiBold,
                    fontSize: 10.5,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Job worker
          Text(
            job.jobMaster.isEmpty ? 'Job Worker' : job.jobMaster,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: FontFamily.semiBold,
              fontSize: 14.5,
              color: AppColor.navy,
            ),
          ),
          const SizedBox(height: 2),

          // Issued by / item
          Text(
            job.itemName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),

          if (job.pcs > 0) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: AppColor.navy.withOpacity(0.04),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  _stat('Total', '${job.pcs}', AppColor.navy),
                  _stat(
                    'Returned',
                    '${job.returnedPcs}',
                    Colors.green.shade700,
                  ),
                  _stat(
                    'Remaining',
                    '${job.remainingPcs}',
                    AppColor.goldDark,
                  ),
                ],
              ),
            ),
          ],

          // Signature, Edit, Delete
          if (job.signatureBase64.isNotEmpty ||
              job.hasNetworkSign ||
              onEdit != null ||
              onDelete != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                if (job.hasNetworkSign)
                  Image.network(
                    job.signImageUrl,
                    width: 80,
                    height: 30,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  )
                else if (job.signatureBase64.isNotEmpty)
                  Image.memory(
                    base64Decode(job.signatureBase64),
                    width: 80,
                    height: 30,
                    fit: BoxFit.contain,
                    alignment: Alignment.centerLeft,
                    gaplessPlayback: true,
                  ),
                const Spacer(),
                if (onEdit != null)
                  _actionButton(Icons.edit_outlined, AppColor.navy, onEdit!),
                if (onDelete != null) ...[
                  const SizedBox(width: 8),
                  _actionButton(
                    Icons.delete_outline_rounded,
                    Colors.red,
                    onDelete!,
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _actionButton(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 34,
        height: 30,
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 17, color: color),
      ),
    );
  }

  Widget _stat(String label, String value, Color color) {
    return Expanded(
      child: Text.rich(
        TextSpan(
          text: '$label: ',
          style: const TextStyle(fontSize: 11, color: Colors.black45),
          children: [
            TextSpan(
              text: value,
              style: TextStyle(
                fontFamily: FontFamily.semiBold,
                fontSize: 12.5,
                color: color,
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}