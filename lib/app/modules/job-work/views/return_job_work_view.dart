import 'package:flutter/material.dart';
import 'package:cj_jewellers/app/commons/all.dart';
import 'package:cj_jewellers/app/modules/job-work/controllers/job_work_return_controller.dart';
import 'package:cj_jewellers/app/modules/job-work/model/job_work_model.dart';

class ReturnJobWorkView extends GetView<JobWorkReturnController> {
  const ReturnJobWorkView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<JobWorkReturnController>(
      builder: (controller) {
        final job = controller.selectedIssue;

        if (job == null) {
          return CommonScreen(
            title: 'Return Job Work',
            scaffoldColor: AppColor.cream,
            body: Center(
              child: Text(
                'No job work selected',
                style: TextStyle(
                  color: AppColor.navy.withOpacity(0.5),
                ),
              ),
            ),
          );
        }

        return CommonScreen(
          title: controller.isViewOnly
              ? 'Return Details'
              : (controller.isEditing ? 'Edit Return' : 'Add Return'),
          scaffoldColor: AppColor.cream,
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColor.goldDark.withOpacity(0.25),
                    ),
                  ),
                  child: Column(
                    children: [
                      _InfoRow(
                        label: 'Date',
                        value: controller.dateController.text,
                      ),
                      _InfoRow(
                        label: 'Return Serial',
                        value: controller.serialController.text.isEmpty
                            ? 'Auto'
                            : controller.serialController.text,
                      ),
                      _InfoRow(
                        label: 'Issue Serial',
                        value: job.serialNo.isEmpty
                            ? 'JW'
                            : 'JW-${job.serialNo}',
                      ),
                      _InfoRow(
                        label: 'Category',
                        value: controller.category.isEmpty
                            ? job.itemName
                            : controller.category,
                      ),
                      _InfoRow(
                        label: 'Job Worker',
                        value: controller.jobworkerName.isEmpty
                            ? job.jobMaster
                            : controller.jobworkerName,
                      ),
                      _InfoRow(
                        label: 'Original Pcs',
                        value: '${job.pcs}',
                      ),
                      _InfoRow(
                        label: 'Already Returned',
                        value: '${job.returnedPcs} Pcs',
                      ),
                      _InfoRow(
                        label: 'Remaining Pcs',
                        value: '${job.remainingPcs} Pcs',
                        isLast: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),
                if (controller.imageUrl.startsWith('http')) ...[
                  Text(
                    'Photo',
                    style: TextStyle(
                      fontFamily: FontFamily.semiBold,
                      fontSize: 14,
                      color: AppColor.navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.network(
                      controller.imageUrl, // ← yeh field controller me hai
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 160,
                        alignment: Alignment.center,
                        color: Colors.black12,
                        child: const Text('Image load failed'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                Text(
                  'Remark',
                  style: TextStyle(
                    fontFamily: FontFamily.semiBold,
                    fontSize: 14,
                    color: AppColor.navy,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: controller.remarkController,
                  readOnly: controller.isViewOnly,
                  cursorColor: AppColor.goldDark,
                  style: TextStyle(
                    fontFamily: FontFamily.medium,
                    color: AppColor.navy,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter remark',
                    hintStyle: const TextStyle(color: Colors.black38),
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
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                if (!controller.isViewOnly) ...[
                  Text(
                    'Add Return Pcs',
                    style: TextStyle(
                      fontFamily: FontFamily.semiBold,
                      fontSize: 14,
                      color: AppColor.navy,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: _NumberField(
                          label: 'Box',
                          controller: controller.boxController,
                          hint: '0',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _NumberField(
                          label: 'Pcs',
                          controller: controller.pcsController,
                          hint: '0',
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () => controller.addEntry(context),
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: AppColor.goldGradient,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: AppColor.gold.withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.add,
                            color: AppColor.cream,
                            size: 26,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],

                Text(
                  controller.isViewOnly ? 'Entries' : 'Added Entries',
                  style: TextStyle(
                    fontFamily: FontFamily.semiBold,
                    fontSize: 14,
                    color: AppColor.navy,
                  ),
                ),
                const SizedBox(height: 10),

                if (controller.entries.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.black.withOpacity(0.08),
                      ),
                    ),
                    child: Text(
                      'No entry added yet',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColor.navy.withOpacity(0.45),
                      ),
                    ),
                  )
                else
                  for (var index = 0;
                      index < controller.entries.length;
                      index++) ...[
                    _EntryRow(
                      entry: controller.entries[index],
                      onDelete: controller.isViewOnly
                          ? null
                          : () => controller.removeEntry(index),
                    ),
                    const SizedBox(height: 10),
                  ],

                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColor.navy,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      _SummaryRow(
                        label: 'Total Boxes',
                        value: '${controller.totalBoxes}',
                      ),
                      _SummaryRow(
                        label: 'This Return',
                        value: '${controller.entryTotalPcs} Pcs',
                      ),
                      _SummaryRow(
                        label: 'Remaining After Return',
                        value: '${controller.remainingAfter} Pcs',
                        isLast: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
              child: controller.isViewOnly
                  ? SizedBox(
                      height: 52,
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColor.navy,
                          side: BorderSide(
                            color: AppColor.navy.withOpacity(0.35),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          'Close',
                          style: TextStyle(
                            fontFamily: FontFamily.semiBold,
                          ),
                        ),
                      ),
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 52,
                            child: OutlinedButton(
                              onPressed: () => Get.back(),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColor.navy,
                                side: BorderSide(
                                  color: AppColor.navy.withOpacity(0.35),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontFamily: FontFamily.semiBold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => controller.saveOrUpdate(context),
                            child: Container(
                              height: 52,
                              decoration: BoxDecoration(
                                gradient: AppColor.goldGradient,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                controller.isEditing ? 'Update' : 'Save',
                                style: TextStyle(
                                  fontFamily: FontFamily.bold,
                                  fontSize: 15,
                                  color: AppColor.cream,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        children: [
          SizedBox(
            width: 132,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: Colors.black45,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontFamily: FontFamily.semiBold,
                fontSize: 13.5,
                color: AppColor.navy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.label,
    required this.controller,
    required this.hint,
  });

  final String label;
  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: FontFamily.semiBold,
              fontSize: 13,
              color: AppColor.navy,
            ),
          ),
        ),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          cursorColor: AppColor.goldDark,
          style: TextStyle(
            fontFamily: FontFamily.medium,
            fontSize: 14.5,
            color: AppColor.navy,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.black38),
            filled: true,
            fillColor: Colors.white,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: Colors.black.withOpacity(0.10),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppColor.gold,
                width: 1.4,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({
    required this.entry,
    this.onDelete,
    this.showTotal = true,
  });

  final JobWorkReturnEntry entry;
  final VoidCallback? onDelete;
  final bool showTotal;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 7, 4, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.goldDark.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Expanded(child: _value('Box', '${entry.box}')),
          _symbol(showTotal ? '×' : '|'),
          Expanded(child: _value('Pcs', '${entry.pcs}')),
          if (showTotal) ...[
            _symbol('='),
            Expanded(
              child: _value('Total', '${entry.totalPcs}', highlight: true),
            ),
          ],
          if (onDelete != null)
            IconButton(
              tooltip: 'Delete entry',
              onPressed: onDelete,
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: Colors.red,
                size: 21,
              ),
            ),
        ],
      ),
    );
  }

  Widget _value(String label, String value, {bool highlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(
          color: highlight ? AppColor.navy : AppColor.cream,
        ),
        // color: highlight ? AppColor.navy : AppColor.cream,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: highlight ? Colors.black45 : Colors.black45,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontFamily: FontFamily.bold,
              fontSize: 16,
              color: highlight ? AppColor.black : AppColor.navy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _symbol(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: FontFamily.semiBold,
          fontSize: 17,
          color: AppColor.goldDark,
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                color: Colors.white.withOpacity(0.65),
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: FontFamily.semiBold,
              fontSize: 14,
              color: AppColor.goldLight,
            ),
          ),
        ],
      ),
    );
  }
}