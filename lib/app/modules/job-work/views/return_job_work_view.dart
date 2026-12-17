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
                      Row(
                        children: [
                          Expanded(
                            child: _InfoRow(
                              label: 'Date',
                              value: controller.dateController.text,
                              compact: true,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _InfoRow(
                              label: 'Original Pcs',
                              value: '${job.pcs}',
                              compact: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: _InfoRow(
                              label: 'Returned',
                              value: '${job.returnedPcs} Pcs',
                              valueColor: Colors.green.shade700,
                              compact: true,
                            ),
                          ),
                          Expanded(
                            child: _InfoRow(
                              label: 'Box Count',
                              value: controller.boxCountController.text
                                      .trim()
                                      .isEmpty
                                  ? '-'
                                  : controller.boxCountController.text.trim(),
                              compact: true,
                            ),
                          ),
                          Expanded(
                            child: _InfoRow(
                              label: 'Remaining Pcs',
                              value: '${job.remainingPcs} Pcs',
                              valueColor: Colors.red.shade600,
                              isLast: true,
                              compact: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _InfoRow(
                        label: 'Category',
                        value: controller.category.isEmpty
                            ? job.itemName
                            : controller.category,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 13),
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
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColor.goldDark.withOpacity(0.35),
                        width: 1.4,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Image.network(
                          controller.imageUrl,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            alignment: Alignment.center,
                            color: Colors.black12,
                            child: const Text('Image load failed'),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],


                const SizedBox(height: 5),

                if (!controller.isViewOnly && !controller.isEditing) ...[
                  _PackInputRow(
                    countLabel: 'Box',
                    countController: controller.boxCountController,
                    pcsController: controller.perBoxPcsController,
                    onCountChanged: controller.onDraftChanged,
                    onPcsChanged: controller.onIssuedPcsChanged,
                    readOnly: true,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Add Returned Pcs',
                    style: TextStyle(
                      fontFamily: FontFamily.semiBold,
                      fontSize: 14,
                      color: AppColor.navy,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _PackInputRow(
                    countLabel: 'Box',
                    countController: controller.returnBoxCountController,
                    pcsController: controller.returnPerBoxPcsController,
                    onCountChanged: controller.onDraftChanged,
                    onPcsChanged: controller.onDraftChanged,
                    onAdd: () => controller.addReturnedBoxEntry(context),
                  ),
                  if (controller.boxEntries.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    for (final item in controller.boxEntries) ...[
                      _PackEntryRow(
                        title: 'Box',
                        entry: item.value,
                        onDelete: () => controller.removeEntry(item.key),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ] else ...[
                  Text(
                    controller.isViewOnly ? 'Entries' : 'Add Return Pcs',
                    style: TextStyle(
                      fontFamily: FontFamily.semiBold,
                      fontSize: 14,
                      color: AppColor.navy,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _CheckboxPackRow(
                    title: 'Box',
                    checked: controller.draftIsBox ||
                        controller.boxEntries.isNotEmpty,
                    onCheck: controller.isViewOnly
                        ? null
                        : controller.setDraftIsBox,
                    countController: controller.boxCountController,
                    pcsController: controller.perBoxPcsController,
                    onChanged: controller.onDraftChanged,
                    showInputs: !controller.isViewOnly && controller.draftIsBox,
                    onAdd: controller.isViewOnly
                        ? null
                        : () => controller.addPackEntry(
                              context,
                              ReturnPackKind.box,
                            ),
                    entries: controller.boxEntries,
                    onDelete: controller.isViewOnly
                        ? null
                        : controller.removeEntry,
                  ),
                ],
                const SizedBox(height: 12),
                // _CheckboxPackRow(
                //   title: 'Panni',
                //   checked: controller.draftIsPanni ||
                //       controller.panniEntries.isNotEmpty,
                //   onCheck: controller.isViewOnly
                //       ? null
                //       : controller.setDraftIsPanni,
                //   countController: controller.panniCountController,
                //   pcsController: controller.perPanniPcsController,
                //   onChanged: controller.onDraftChanged,
                //   showInputs:
                //       !controller.isViewOnly && controller.draftIsPanni,
                //   onAdd: controller.isViewOnly
                //       ? null
                //       : () => controller.addPackEntry(
                //             context,
                //             ReturnPackKind.panni,
                //           ),
                //   entries: controller.panniEntries,
                //   onDelete: controller.isViewOnly
                //       ? null
                //       : controller.removeEntry,
                // ),
                // const SizedBox(height: 12),
                // _CheckboxPackRow(
                //   title: 'Card',
                //   checked: controller.draftIsCard ||
                //       controller.cardEntries.isNotEmpty,
                //   onCheck: controller.isViewOnly
                //       ? null
                //       : controller.setDraftIsCard,
                //   countController: controller.cardCountController,
                //   pcsController: controller.perCardPcsController,
                //   onChanged: controller.onDraftChanged,
                //   showInputs: !controller.isViewOnly && controller.draftIsCard,
                //   onAdd: controller.isViewOnly
                //       ? null
                //       : () => controller.addPackEntry(
                //             context,
                //             ReturnPackKind.card,
                //           ),
                //   entries: controller.cardEntries,
                //   onDelete: controller.isViewOnly
                //       ? null
                //       : controller.removeEntry,
                // ),
                if ((controller.isViewOnly || controller.isEditing) &&
                    controller.entries.isEmpty &&
                    controller.displayTotalPcs <= 0) ...[
                  const SizedBox(height: 12),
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
                  ),
                ],
                if (!controller.isViewOnly) ...[
                  const SizedBox(height: 12),
                  _NumberField(
                    label: 'Damage Pcs',
                    controller: controller.damagePcsController,
                    hint: '0',
                    onChanged: controller.onDraftChanged,
                  ),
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
                        label: 'Total Count',
                        value: '${controller.displayTotalCount}',
                      ),
                      _SummaryRow(
                        label: 'Total Pcs',
                        value: '${controller.displayTotalPcs} Pcs',
                      ),
                      _SummaryRow(
                        label: 'Damage Pcs',
                        value: '${controller.displayDamagePcs}',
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
    this.compact = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isLast;
  final bool compact;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final labelStyle = TextStyle(
      fontSize: 12.5,
      color: valueColor ?? Colors.black45,
    );
    final valueStyle = TextStyle(
      fontFamily: FontFamily.semiBold,
      fontSize: 13.5,
      color: valueColor ?? AppColor.navy,
    );

    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: labelStyle),
          const SizedBox(height: 2),
          Text(value, style: valueStyle),
        ],
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        children: [
          SizedBox(
            width: 132,
            child: Text(label, style: labelStyle),
          ),
          Expanded(
            child: Text(value, style: valueStyle),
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
    this.onChanged,
    this.readOnly = false,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final bool readOnly;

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
          readOnly: readOnly,
          keyboardType: TextInputType.number,
          onChanged: onChanged,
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

class _PackInputRow extends StatelessWidget {
  const _PackInputRow({
    required this.countLabel,
    required this.countController,
    required this.pcsController,
    required this.onCountChanged,
    required this.onPcsChanged,
    this.readOnly = false,
    this.onAdd,
  });

  final String countLabel;
  final TextEditingController countController;
  final TextEditingController pcsController;
  final ValueChanged<String> onCountChanged;
  final ValueChanged<String> onPcsChanged;
  final bool readOnly;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: _NumberField(
            label: countLabel,
            controller: countController,
            hint: '0',
            onChanged: onCountChanged,
            readOnly: readOnly,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _NumberField(
            label: 'Pcs',
            controller: pcsController,
            hint: '0',
            onChanged: onPcsChanged,
            readOnly: readOnly,
          ),
        ),
        if (onAdd != null) ...[
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onAdd,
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
      ],
    );
  }
}

class _CheckboxPackRow extends StatelessWidget {
  const _CheckboxPackRow({
    required this.title,
    required this.checked,
    required this.onCheck,
    required this.countController,
    required this.pcsController,
    required this.onChanged,
    required this.showInputs,
    required this.onAdd,
    required this.entries,
    required this.onDelete,
  });

  final String title;
  final bool checked;
  final ValueChanged<bool?>? onCheck;
  final TextEditingController countController;
  final TextEditingController pcsController;
  final ValueChanged<String> onChanged;
  final bool showInputs;
  final VoidCallback? onAdd;
  final List<MapEntry<int, JobWorkReturnEntry>> entries;
  final ValueChanged<int>? onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onCheck == null ? null : () => onCheck!(!checked),
          child: Row(
            children: [
              // SizedBox(
              //   height: 32,
              //   width: 32,
              //   child: Checkbox(
              //     value: checked,
              //     activeColor: AppColor.navy,
              //     onChanged: onCheck,
              //     visualDensity: VisualDensity.compact,
              //   ),
              // ),
              // const SizedBox(width: 6),
              // Text(
              //   title,
              //   style: TextStyle(
              //     fontFamily: FontFamily.semiBold,
              //     fontSize: 13.5,
              //     color: AppColor.navy,
              //   ),
              // ),
            ],
          ),
        ),
        if (showInputs) ...[
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: _NumberField(
                  label: title,
                  controller: countController,
                  hint: '0',
                  onChanged: onChanged,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _NumberField(
                  label: 'Pcs',
                  controller: pcsController,
                  hint: '0',
                  onChanged: onChanged,
                ),
              ),
              if (onAdd != null) ...[
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: onAdd,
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
            ],
          ),
        ],
        if (entries.isNotEmpty) ...[
          const SizedBox(height: 8),
          for (final item in entries) ...[
            _PackEntryRow(
              title: title,
              entry: item.value,
              onDelete:
                  onDelete == null ? null : () => onDelete!(item.key),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ],
    );
  }
}

class _PackEntryRow extends StatelessWidget {
  const _PackEntryRow({
    required this.title,
    required this.entry,
    this.onDelete,
  });

  final String title;
  final JobWorkReturnEntry entry;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final count = entry.isBox
        ? entry.boxCount
        : entry.isPanni
            ? entry.panniCount
            : entry.cardCount;
    final perPcs = entry.isBox
        ? entry.perBoxPcs
        : entry.isPanni
            ? entry.perPanniPcs
            : entry.perCardPcs;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 7, 4, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.goldDark.withOpacity(0.25)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _value(title, '$count')),
              _symbol('×'),
              Expanded(child: _value('Pcs', '$perPcs')),
              _symbol('='),
              Expanded(
                child: _value('Total', '${count * perPcs}', highlight: true),
              ),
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
          if (entry.damagePcs > 0) ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Damage: ${entry.damagePcs} Pcs',
                style: TextStyle(
                  fontFamily: FontFamily.semiBold,
                  fontSize: 12.5,
                  color: Colors.red.shade700,
                ),
              ),
            ),
          ],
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
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black45,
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