import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cj_jewellers/app/commons/all.dart';
import 'package:cj_jewellers/app/modules/job-work/controllers/job_work_return_controller.dart';
import 'package:cj_jewellers/app/modules/job-work/model/job_work_model.dart';
import 'package:cj_jewellers/app/modules/job-work/model/jobwork_issue_pending_model.dart';
import 'package:shimmer/shimmer.dart';

import '../../../commons/preview_image.dart';

/// Customer Return list — Pending (IssuePendingList) / Returned tabs.
class ReturnJobWorkListView extends GetView<JobWorkReturnController> {
  const ReturnJobWorkListView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<JobWorkReturnController>(
      initState: (_) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final c = Get.find<JobWorkReturnController>();
          c.loadIssuePendingListApi(context: context);
        });
      },
      builder: (controller) {
        final isPending = controller.isPendingTab;

        return CommonScreen(
          title: 'Job Work Return',
          scaffoldColor: AppColor.cream,
          // Add Return — abhi band
          // floatingActionButton: FloatingActionButton.extended(...),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: _tabChip(
                        label: 'Pending',
                        selected: isPending,
                        onTap: () => controller.setTab(0),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _tabChip(
                        label: 'Returned',
                        selected: !isPending,
                        onTap: () => controller.setTab(1),
                      ),
                    ),
                  ],
                ),
              ),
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
              const SizedBox(height: 4),
              Expanded(
                child: isPending
                    ? _pendingList(controller)
                    : _returnedList(controller),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _pendingList(JobWorkReturnController controller) {
    final list = controller.visiblePendingIssues;
    if (list.isEmpty) {
      return Center(
        child: Text(
          'No pending issues',
          style: TextStyle(color: AppColor.navy.withOpacity(0.45)),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, index) {
        final item = list[index];
        return _PendingIssueCard(
          item: item,
          onReturn: () => controller.openReturnFromPending(item),
        );
      },
    );
  }

  Widget _returnedList(JobWorkReturnController controller) {
    final list = controller.visibleVerifiedReturns;
    if (list.isEmpty) {
      return Center(
        child: Text(
          'No returned items',
          style: TextStyle(color: AppColor.navy.withOpacity(0.45)),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, index) {
        final record = list[index];
        return _ReturnedCard(
          record: record,
          onView: () => controller.openViewReturnForm(record.itemId),
        );
      },
    );
  }

  Widget _tabChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColor.navy : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? AppColor.navy
                : AppColor.goldDark.withOpacity(0.35),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: FontFamily.semiBold,
            fontSize: 13,
            color: selected ? Colors.white : AppColor.navy,
          ),
        ),
      ),
    );
  }
}

class _PendingIssueCard extends StatelessWidget {
  const _PendingIssueCard({
    required this.item,
    required this.onReturn,
  });

  final IssuePendingItem item;
  final VoidCallback onReturn;

  String get _date {
    final raw = item.date.trim();
    if (raw.isEmpty) return '';
    try {
      return DateFormat('dd/MM/yyyy').format(DateTime.parse(raw));
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final desc = item.description.trim();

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
                'JW-${item.serialNo}',
                style: TextStyle(
                  fontFamily: FontFamily.semiBold,
                  fontSize: 12,
                  color: AppColor.goldDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _date,
                  style: const TextStyle(fontSize: 11, color: Colors.black45),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            item.jobworkCategory.isEmpty
                ? 'Job Work'
                : item.jobworkCategory,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: FontFamily.semiBold,
              fontSize: 14.5,
              color: AppColor.navy,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.jobworkerName.isEmpty ? 'Job Worker' : item.jobworkerName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
          if (desc.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              desc,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: AppColor.navy.withOpacity(0.04),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                _stat('Total', '${item.pcs.round()}', AppColor.navy),
                _stat(
                  'Returned',
                  '${item.returnedPcs}',
                  Colors.green.shade700,
                ),
                _stat(
                  'Pending',
                  '${item.pendingPCS.round()}',
                  AppColor.goldDark,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (item.imageUrl.startsWith('http'))
                GestureDetector(
                  onTap: () => showImagePreview(context, item.imageUrl,  item.jobworkCategory,),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      item.imageUrl,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: onReturn,
                icon: const Icon(Icons.keyboard_return_rounded, size: 15),
                label: const Text('Return'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.navy,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ],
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


class _ReturnedCard extends StatelessWidget {
  const _ReturnedCard({
    required this.record,
    required this.onView,
  });

  final JobWorkReturnRecord record;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final statusColor = Colors.green.shade700;

    return InkWell(
      onTap: onView,
      borderRadius: BorderRadius.circular(12),
      child: Container(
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
                  record.serialNo.isEmpty ? 'RT' : 'RT-${record.serialNo}',
                  style: TextStyle(
                    fontFamily: FontFamily.semiBold,
                    fontSize: 12,
                    color: AppColor.goldDark,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    record.date,
                    style:
                        const TextStyle(fontSize: 11, color: Colors.black45),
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
                    'Returned',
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
            Text(
              record.itemName.isEmpty ? 'Job Work Return' : record.itemName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: FontFamily.semiBold,
                fontSize: 14.5,
                color: AppColor.navy,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              record.jobMaster.isEmpty ? 'Job Worker' : record.jobMaster,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (record.hasNetworkSign)
                  GestureDetector(
                    onTap: () => showImagePreview(
                      context,
                      record.signImageUrl,
                      record.itemName,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        record.signImageUrl,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                const Spacer(),
                _actionButton(
                  Icons.visibility_outlined,
                  AppColor.navy,
                  onView,
                ),
              ],
            ),
          ],
        ),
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
}
