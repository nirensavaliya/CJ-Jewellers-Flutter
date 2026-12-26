import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cj_jewellers/app/commons/all.dart';
import 'package:cj_jewellers/app/modules/bottom_bar/model/get_item_list.dart';
import 'package:cj_jewellers/app/modules/job-work/controllers/job_work_controller.dart';
import 'package:cj_jewellers/app/modules/job-work/model/jobwork_issue_line.dart';
import 'package:cj_jewellers/app/modules/job-work/model/purchase_received_jobwork_model.dart';

import '../../../commons/preview_image.dart';

class AddJobWorkView extends GetView<JobWorkController> {
  const AddJobWorkView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<JobWorkController>(
      builder: (controller) {
        return CommonScreen(
          title: controller.isEditing ? 'Edit Job Work' : 'Add Job Work',
          subtitle: 'CJ JEWELLERS',
          scaffoldColor: AppColor.cream,
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _field(
                        label: 'Date',
                        controller: controller.dateController,
                        readOnly: true,
                        icon: Icons.calendar_today_rounded,
                        onTap: () => controller.selectDate(context),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _field(
                        label: 'Serial No',
                        controller: controller.serialController,
                        readOnly: true,
                        icon: Icons.confirmation_number_outlined,
                        hint: 'Auto',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _label('Job Worker'),
                DropdownButtonFormField<int>(
                  value: controller.selectedJobworker?.jobworkerId,
                  hint: const Text('Select Job Worker'),
                  items: controller.jobworkers
                      .map(
                        (w) => DropdownMenuItem<int>(
                      value: w.jobworkerId,
                      child: Text('${w.jobworkerName} ${w.mobileNumber}'),
                    ),
                  )
                      .toList(),
                  onChanged: (id) {
                    final match = controller.jobworkers
                        .where((w) => w.jobworkerId == id)
                        .toList();
                    controller.selectJobworker(
                      match.isEmpty ? null : match.first,
                    );
                  },
                  decoration: _decoration(),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _label('Job Work Category')),
                    if (controller.issueLines.isEmpty)
                      TextButton.icon(
                        onPressed: () => _openCategoryMultiSelect(context),
                        icon: const Icon(Icons.checklist_rounded, size: 18),
                        label: Text(
                          'Select Item',
                          style: TextStyle(fontFamily: FontFamily.semiBold),
                        ),
                        style: TextButton.styleFrom(
                          elevation: 2,
                          foregroundColor: AppColor.goldDark,
                        ),
                      ),
                  ],
                ),
                if (controller.issueLines.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.black.withOpacity(0.10),
                      ),
                    ),
                    child: Text(
                      'Select one or more items',
                      style: TextStyle(
                        color: AppColor.navy.withOpacity(0.45),
                        fontFamily: FontFamily.medium,
                      ),
                    ),
                  )
                else
                  ...List.generate(controller.issueLines.length, (index) {
                    final line = controller.issueLines[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _IssueLineCard(
                        line: line,
                        decoration: _decoration(),
                        onChanged: controller.onRateOrPcsChanged,
                        onRemove: () => controller.removeIssueLine(index),
                        onHeaderTap: () =>
                            controller.toggleIssueLineExpanded(index),
                        onPickImage: (source) =>
                            controller.pickIssueImage(line, source),
                        onRemoveImage: () =>
                            controller.clearIssueImage(line),
                        onToggle: () => controller.onPackToggle(line),
                        onPackChanged: (v) =>
                            controller.onPackFieldChanged(line, v),
                      ),
                    );
                  }),
                if (controller.issueLines.isNotEmpty)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => _openCategoryMultiSelect(
                        context,
                        append: true,
                      ),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(
                        'Add Item',
                        style: TextStyle(fontFamily: FontFamily.semiBold),
                      ),
                      style: TextButton.styleFrom(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        side: BorderSide(
                          style: BorderStyle.solid,
                          color: AppColor.heading,
                          width: 1.2,
                        ),
                        foregroundColor: AppColor.goldDark,
                      ),
                    ),
                  ),
                if (controller.issueLines.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.navy.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Total Qty: ${controller.formTotalQty}',
                          style: TextStyle(
                            fontFamily: FontFamily.semiBold,
                            color: AppColor.navy,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Amount: ${controller.formTotalAmount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontFamily: FontFamily.semiBold,
                            color: AppColor.goldDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                _field(
                  label: 'Remark',
                  controller: controller.remarkController,
                  hint: 'Enter remark',
                  maxLines: 1,
                ),
                // const SizedBox(height: 22),
                //
                // // ---------- Photo (signature ke neeche) ----------
                // _label('Photo'),
                // const SizedBox(height: 8),
                // if (controller.hasIssueLocalImage ||
                //     controller.hasIssueNetworkImage)
                //   Stack(
                //     children: [
                //       ClipRRect(
                //         borderRadius: BorderRadius.circular(14),
                //         child: controller.hasIssueLocalImage
                //             ? Image.memory(
                //           controller.issueImageBytes!,
                //           height: 175,
                //           width: double.infinity,
                //           fit: BoxFit.cover,
                //         )
                //             : Image.network(
                //           controller.issueImageUrl,
                //           height: 175,
                //           width: double.infinity,
                //           fit: BoxFit.cover,
                //           errorBuilder: (_, error, __) {
                //             debugPrint('Issue image error: $error');
                //             return Container(
                //               height: 175,
                //               alignment: Alignment.center,
                //               color: Colors.black12,
                //               child: const Text('Image load failed'),
                //             );
                //           },
                //         ),
                //       ),
                //       Positioned(
                //         top: 8,
                //         right: 8,
                //         child: Material(
                //           color: Colors.black54,
                //           borderRadius: BorderRadius.circular(20),
                //           child: InkWell(
                //             onTap: controller.clearIssueImage,
                //             borderRadius: BorderRadius.circular(20),
                //             child: const Padding(
                //               padding: EdgeInsets.all(6),
                //               child: Icon(
                //                 Icons.close,
                //                 size: 16,
                //                 color: Colors.white,
                //               ),
                //             ),
                //           ),
                //         ),
                //       ),
                //     ],
                //   )
                // else
                //   Row(
                //     children: [
                //       Expanded(
                //         child: OutlinedButton.icon(
                //           onPressed: () => controller.pickIssueImage(
                //             ImageSource.camera,
                //           ),
                //           icon: const Icon(Icons.photo_camera_outlined),
                //           label: const Text('Camera'),
                //           style: OutlinedButton.styleFrom(
                //             foregroundColor: AppColor.goldDark,
                //             side: BorderSide(
                //               color: AppColor.goldDark.withOpacity(0.55),
                //             ),
                //             padding: const EdgeInsets.symmetric(vertical: 14),
                //             shape: RoundedRectangleBorder(
                //               borderRadius: BorderRadius.circular(14),
                //             ),
                //           ),
                //         ),
                //       ),
                //       const SizedBox(width: 12),
                //       Expanded(
                //         child: OutlinedButton.icon(
                //           onPressed: () => controller.pickIssueImage(
                //             ImageSource.gallery,
                //           ),
                //           icon: const Icon(Icons.photo_library_outlined),
                //           label: const Text('Gallery'),
                //           style: OutlinedButton.styleFrom(
                //             foregroundColor: AppColor.goldDark,
                //             side: BorderSide(
                //               color: AppColor.goldDark.withOpacity(0.55),
                //             ),
                //             padding: const EdgeInsets.symmetric(vertical: 14),
                //             shape: RoundedRectangleBorder(
                //               borderRadius: BorderRadius.circular(14),
                //             ),
                //           ),
                //         ),
                //       ),
                //     ],
                //   ),
                // if (controller.hasIssueLocalImage ||
                //     controller.hasIssueNetworkImage) ...[
                //   const SizedBox(height: 8),
                //   Row(
                //     children: [
                //       TextButton.icon(
                //         onPressed: () =>
                //             controller.pickIssueImage(ImageSource.camera),
                //         icon: const Icon(Icons.photo_camera_outlined, size: 16),
                //         label: const Text('Camera'),
                //         style: TextButton.styleFrom(
                //           foregroundColor: AppColor.goldDark,
                //         ),
                //       ),
                //       TextButton.icon(
                //         onPressed: () =>
                //             controller.pickIssueImage(ImageSource.gallery),
                //         icon:
                //         const Icon(Icons.photo_library_outlined, size: 16),
                //         label: const Text('Gallery'),
                //         style: TextButton.styleFrom(
                //           foregroundColor: AppColor.goldDark,
                //         ),
                //       ),
                //     ],
                //   ),
                // ],

                const SizedBox(height: 22),

                // ---------- Signature ----------
                _label('Signature'),
                const SizedBox(height: 8),
                if (controller.signatureBytes == null &&
                    !(controller.editingJob?.hasNetworkSign ?? false))
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final bytes = await showDialog<Uint8List>(
                          context: context,
                          barrierDismissible: false,
                          builder: (_) => const _SignatureDialog(),
                        );
                        if (bytes != null) controller.setSignature(bytes);
                      },
                      icon: const Icon(Icons.draw_outlined),
                      label: const Text('Add Signature'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColor.goldDark,
                        side: BorderSide(
                          color: AppColor.goldDark.withOpacity(0.6),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColor.goldDark.withOpacity(0.35),
                      ),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: controller.signatureBytes != null
                              ? Image.memory(
                            controller.signatureBytes!,
                            height: 84,
                            fit: BoxFit.contain,
                          )
                              : Image.network(
                            controller.editingJob!.signImageUrl,
                            height: 84,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => Text(
                              'Signature',
                              style: TextStyle(
                                color: AppColor.navy.withOpacity(0.45),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: IconButton(
                            tooltip: 'Delete signature',
                            onPressed: () {
                              controller.clearSignature();
                              controller.editingJob?.signImageUrl = '';
                              controller.update();
                            },
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                if (controller.signatureBytes != null ||
                    (controller.editingJob?.hasNetworkSign ?? false))
                  Text(
                    'Please delete the existing signature before adding another one.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColor.navy.withOpacity(0.5),
                    ),
                  ),
                if (controller.issueLines.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  _label('Summary'),
                  const SizedBox(height: 8),
                  _PackSummarySection(controller: controller),
                ],

              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
              child: Row(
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
                          style: TextStyle(fontFamily: FontFamily.semiBold),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => controller.saveJob(context),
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

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: FontFamily.semiBold,
          fontSize: 13,
          color: AppColor.navy,
        ),
      ),
    );
  }

  InputDecoration _decoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.black.withOpacity(0.10)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColor.gold, width: 1.4),
      ),
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    IconData? icon,
    String? hint,
    bool readOnly = false,
    TextInputType? keyboardType,
    int maxLines = 1,
    VoidCallback? onTap,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          onTap: onTap,
          onChanged: onChanged,
          keyboardType: keyboardType,
          maxLines: maxLines,
          cursorColor: AppColor.goldDark,
          style: TextStyle(
            fontFamily: FontFamily.medium,
            fontSize: 14.5,
            color: AppColor.navy,
          ),
          decoration: _decoration().copyWith(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.black38),
            prefixIcon: icon == null
                ? null
                : Icon(icon, color: AppColor.goldDark, size: 20),
          ),
        ),
      ],
    );
  }

  void _openItemSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _ItemSelectSheet(),
    );
  }

  void _openCategoryMultiSelect(
    BuildContext context, {
    bool append = false,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CategoryMultiSelectSheet(append: append),
    );
  }

}

class _PackSummarySection extends StatelessWidget {
  const _PackSummarySection({required this.controller});

  final JobWorkController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ...List.generate(controller.issueLines.length, (index) {
          final line = controller.issueLines[index];
          return Padding(
            padding: EdgeInsets.only(
              bottom: index == controller.issueLines.length - 1 ? 0 : 10,
            ),
            child: _PackSummaryLine(index: index, line: line),
          );
        }),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColor.navy,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              if (controller.formTotalBoxCount > 0 ||
                  controller.issueLines.any((l) => l.isBox))
                _PackTotalRow(
                  label: 'Total Box',
                  value:
                      '${controller.formTotalBoxCount}  ·  ${controller.formTotalBoxPcs} Pcs',
                ),
              if (controller.formTotalPanniCount > 0 ||
                  controller.issueLines.any((l) => l.isPanni))
                _PackTotalRow(
                  label: 'Total Panni',
                  value:
                      '${controller.formTotalPanniCount}  ·  ${controller.formTotalPanniPcs} Pcs',
                ),
              if (controller.formTotalCardCount > 0 ||
                  controller.issueLines.any((l) => l.isCard))
                _PackTotalRow(
                  label: 'Total Card',
                  value:
                      '${controller.formTotalCardCount}  ·  ${controller.formTotalCardPcs} Pcs',
                ),
              if (!controller.hasAnyPack)
                const _PackTotalRow(
                  label: 'Pack',
                  value: 'None added',
                ),
              _PackTotalRow(
                label: 'Total Qty',
                value: '${controller.formTotalQty} Pcs',
              ),
              _PackTotalRow(
                label: 'Amount',
                value: controller.formTotalAmount.toStringAsFixed(2),
                isLast: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PackSummaryLine extends StatelessWidget {
  const _PackSummaryLine({
    required this.index,
    required this.line,
  });

  final int index;
  final JobWorkIssueLine line;

  @override
  Widget build(BuildContext context) {
    final packs = <Widget>[];
    if (line.isBox) {
      packs.add(
        _PackSummaryRow(
          title: 'Box',
          perLabel: 'Per Box',
          perPcs: line.perBoxPcs,
          countLabel: 'Box Count',
          count: line.boxCount,
        ),
      );
    }
    if (line.isPanni) {
      packs.add(
        _PackSummaryRow(
          title: 'Panni',
          perLabel: 'Per Panni',
          perPcs: line.perPanniPcs,
          countLabel: 'Panni Count',
          count: line.panniCount,
        ),
      );
    }
    if (line.isCard) {
      packs.add(
        _PackSummaryRow(
          title: 'Card',
          perLabel: 'Per Card',
          perPcs: line.perCardPcs,
          countLabel: 'Card Count',
          count: line.cardCount,
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.goldDark.withOpacity(0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${index + 1}. ${line.category.jobworkCategoryName}',
                  style: TextStyle(
                    fontFamily: FontFamily.semiBold,
                    fontSize: 14,
                    color: AppColor.navy,
                  ),
                ),
              ),
              Text(
                '${line.pcs} Pcs',
                style: TextStyle(
                  fontFamily: FontFamily.semiBold,
                  fontSize: 13,
                  color: AppColor.goldDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Number ${line.number}  ·  Rate ${line.rate.toStringAsFixed(2)}  ·  Amount ${line.amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 11.5,
              color: AppColor.navy.withOpacity(0.55),
            ),
          ),
          const SizedBox(height: 10),
          if (packs.isEmpty)
            Text(
              'No Box, Panni or Card added',
              style: TextStyle(
                fontSize: 12.5,
                color: AppColor.navy.withOpacity(0.45),
              ),
            )
          else
            ...packs,
        ],
      ),
    );
  }
}

class _PackSummaryRow extends StatelessWidget {
  const _PackSummaryRow({
    required this.title,
    required this.perLabel,
    required this.perPcs,
    required this.countLabel,
    required this.count,
  });

  final String title;
  final String perLabel;
  final int perPcs;
  final String countLabel;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: AppColor.navy.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: FontFamily.semiBold,
              fontSize: 12.5,
              color: AppColor.navy,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: _metric(perLabel, '$perPcs')),
              _symbol('×'),
              Expanded(child: _metric(countLabel, '$count')),
              _symbol('='),
              Expanded(
                child: _metric('Total', '${perPcs * count}', highlight: true),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _symbol(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: FontFamily.semiBold,
          color: AppColor.navy.withOpacity(0.45),
        ),
      ),
    );
  }

  Widget _metric(String label, String value, {bool highlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: highlight ? AppColor.navy : AppColor.goldDark.withOpacity(0.18),
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              color: AppColor.navy.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontFamily: FontFamily.semiBold,
              fontSize: 13,
              color: highlight ? AppColor.goldDark : AppColor.navy,
            ),
          ),
        ],
      ),
    );
  }
}

class _PackTotalRow extends StatelessWidget {
  const _PackTotalRow({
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
                color: Colors.white.withOpacity(0.7),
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

class _IssueLineCard extends StatelessWidget {
  const _IssueLineCard({
    required this.line,
    required this.decoration,
    required this.onChanged,
    required this.onRemove,
    required this.onHeaderTap,
    required this.onPickImage,
    required this.onRemoveImage,
    required this.onToggle,
    required this.onPackChanged,
  });

  final JobWorkIssueLine line;
  final InputDecoration decoration;
  final ValueChanged<String> onChanged;
  final VoidCallback onRemove;
  final VoidCallback onHeaderTap;
  final ValueChanged<ImageSource> onPickImage;
  final VoidCallback onRemoveImage;
  final VoidCallback onToggle;
  final ValueChanged<String> onPackChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.goldDark.withOpacity(0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: onHeaderTap,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            line.category.jobworkCategoryName,
                            style: TextStyle(
                              fontFamily: FontFamily.semiBold,
                              fontSize: 14.5,
                              color: AppColor.navy,
                            ),
                          ),
                        ),
                        Icon(
                          line.isExpanded
                              ? Icons.expand_less_rounded
                              : Icons.expand_more_rounded,
                          color: AppColor.navy,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Remove',
                onPressed: onRemove,
                icon: const Icon(Icons.close_rounded, size: 20),
                color: Colors.red.shade400,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          if (line.isExpanded) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _miniField(
                    label: 'Number',
                    controller: line.numberController,
                    keyboardType: TextInputType.number,
                    onChanged: onChanged,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _miniField(
                    label: 'Pcs',
                    controller: line.pcsController,
                    keyboardType: TextInputType.number,
                    onChanged: onChanged,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _miniField(
                    label: 'Rate',
                    controller: line.rateController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: onChanged,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Amount',
                        style: TextStyle(
                          fontFamily: FontFamily.semiBold,
                          fontSize: 12,
                          color: AppColor.navy,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.cream,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.black.withOpacity(0.08),
                          ),
                        ),
                        child: Text(
                          line.amount.toStringAsFixed(2),
                          style: TextStyle(
                            fontFamily: FontFamily.semiBold,
                            color: AppColor.navy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // _miniField(
            //   label: 'Description',
            //   controller: line.descriptionController,
            //   hint: 'Item description',
            // ),
            // const SizedBox(height: 10),
            const SizedBox(height: 10),
            _packSection(
              title: 'Box',
              value: line.isBox,
              onCheck: (v) {
                line.isBox = v ?? false;
                onToggle();
              },
              perLabel: 'Per Box Pcs',
              perController: line.perBoxPcsController,
              countLabel: 'Box Count',
              countController: line.boxCountController,
              onPackChanged: onPackChanged,
            ),
            _packSection(
              title: 'Panni',
              value: line.isPanni,
              onCheck: (v) {
                line.isPanni = v ?? false;
                onToggle();
              },
              perLabel: 'Per Panni Pcs',
              perController: line.perPanniPcsController,
              countLabel: 'Panni Count',
              countController: line.panniCountController,
              onPackChanged: onPackChanged,
            ),
            _packSection(
              title: 'Card',
              value: line.isCard,
              onCheck: (v) {
                line.isCard = v ?? false;
                onToggle();
              },
              perLabel: 'Per Card Pcs',
              perController: line.perCardPcsController,
              countLabel: 'Card Count',
              countController: line.cardCountController,
              onPackChanged: onPackChanged,
            ),
            const SizedBox(height: 10),
            _photoSection(),
          ],
        ],
      ),
    );
  }

  Widget _packSection({
    required String title,
    required bool value,
    required ValueChanged<bool?> onCheck,
    required String perLabel,
    required TextEditingController perController,
    required String countLabel,
    required TextEditingController countController,
    required ValueChanged<String> onPackChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => onCheck(!value),
          child: Row(
            children: [
              SizedBox(
                height: 32,
                width: 32,
                child: Checkbox(
                  value: value,
                  activeColor: AppColor.navy,
                  onChanged: onCheck,
                  visualDensity: VisualDensity.compact,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontFamily: FontFamily.semiBold,
                  fontSize: 13.5,
                  color: AppColor.navy,
                ),
              ),
            ],
          ),
        ),
        if (value) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _miniField(
                  label: perLabel,
                  controller: perController,
                  keyboardType: TextInputType.number,
                  onChanged: onPackChanged,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _miniField(
                  label: countLabel,
                  controller: countController,
                  keyboardType: TextInputType.number,
                  onChanged: onPackChanged,
                  readOnly: true
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
        ],
      ],
    );
  }

  Widget _photoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Photo',
          style: TextStyle(
            fontFamily: FontFamily.semiBold,
            fontSize: 12,
            color: AppColor.navy,
          ),
        ),
        const SizedBox(height: 7),
        if (line.hasImage) ...[
          GestureDetector(
            onTap: () => showImagePreview(Get.context!,line.imageUrl,line.category.jobworkCategoryName ),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: line.hasLocalImage
                      ? Image.memory(
                    line.imageBytes!,
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                      : Image.network(
                    line.imageUrl,
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 150,
                      alignment: Alignment.center,
                      color: Colors.black12,
                      child: const Text('Image load failed'),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 44,
                  child: GestureDetector(
                    onTap: () => showImagePreview(Get.context!,line.imageUrl,line.category.jobworkCategoryName ),
                    child: const CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.black54,
                      child: Icon(
                        Icons.remove_red_eye_outlined,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: onRemoveImage,
                    child: const CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.black54,
                      child: Icon(Icons.close, size: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            Expanded(
              child: _photoButton(
                'Camera',
                Icons.photo_camera_outlined,
                ImageSource.camera,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _photoButton(
                'Gallery',
                Icons.photo_library_outlined,
                ImageSource.gallery,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _photoButton(String label, IconData icon, ImageSource source) {
    return OutlinedButton.icon(
      onPressed: () => onPickImage(source),
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColor.goldDark,
        side: BorderSide(color: AppColor.goldDark.withOpacity(0.55)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _showFullImage(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Center(
                  child: line.hasLocalImage
                      ? Image.memory(
                    line.imageBytes!,
                    fit: BoxFit.contain,
                  )
                      : Image.network(
                    line.imageUrl,
                    fit: BoxFit.contain,
                    loadingBuilder: (_, child, progress) {
                      if (progress == null) return child;
                      return const SizedBox(
                        height: 200,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (_, __, ___) => const Padding(
                      padding: EdgeInsets.all(40),
                      child: Text(
                        'Image load failed',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () => Navigator.pop(dialogContext),
                child: const CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.black54,
                  child: Icon(Icons.close, size: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniField({
    required String label,
    required TextEditingController controller,
    String? hint,
    TextInputType? keyboardType,
    ValueChanged<String>? onChanged,
    bool readOnly = false, // NEW
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: FontFamily.semiBold,
            fontSize: 12,
            color: AppColor.navy,
          ),
        ),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          readOnly: readOnly, // NEW
          keyboardType: keyboardType,
          onChanged: onChanged,
          cursorColor: AppColor.goldDark,
          style: TextStyle(
            fontFamily: FontFamily.medium,
            fontSize: 14,
            color: AppColor.navy,
          ),
          decoration: decoration.copyWith(
            hintText: hint ?? '0',
            hintStyle: const TextStyle(color: Colors.black38),
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      ],
    );
  }
}

class _CategoryMultiSelectSheet extends StatefulWidget {
  const _CategoryMultiSelectSheet({this.append = false});

  final bool append;

  @override
  State<_CategoryMultiSelectSheet> createState() =>
      _CategoryMultiSelectSheetState();
}

class _CategoryMultiSelectSheetState extends State<_CategoryMultiSelectSheet> {
  late Set<int> _selected;
  String _query = '';

  @override
  void initState() {
    super.initState();
    final c = Get.find<JobWorkController>();
    // Add Item: selection blank, taaki already added purchase item hide ho sake
    _selected = widget.append
        ? <int>{}
        : Set<int>.from(c.selectedPurchaseDetailIds);
  }

  String _fmtQty(num value) {
    if (value == value.roundToDouble()) return value.round().toString();
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<JobWorkController>();
    final q = _query.trim().toLowerCase();
    final alreadyAdded = controller.selectedPurchaseDetailIds;
    final list = controller.purchaseItems.where((item) {
      if (widget.append && alreadyAdded.contains(item.purchaseDetailId)) {
        return false;
      }
      if (q.isEmpty) return true;
      return item.jobworkCategory.toLowerCase().contains(q) ||
          item.supplierName.toLowerCase().contains(q) ||
          item.supplierVoucherNo.toLowerCase().contains(q) ||
          _fmtQty(item.qty).contains(q);
    }).toList();

    return Container(
      decoration: BoxDecoration(
        color: AppColor.cream
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 12,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.append ? 'Add Item' : 'Select Item',
                  style: TextStyle(
                    fontFamily: FontFamily.semiBold,
                    fontSize: 16,
                    color: AppColor.navy,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Search item...',
                    prefixIcon: const Icon(Icons.search, color: AppColor.goldDark),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.45,
                  ),
                  child: list.isEmpty
                      ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No items found'),
                  )
                      : ListView.separated(
                    shrinkWrap: true,
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final item = list[i];
                      final checked =
                          _selected.contains(item.purchaseDetailId);
                      return _PurchaseItemTile(
                        item: item,
                        checked: checked,
                        qtyText: _fmtQty(item.qty),
                        onChanged: (v) {
                          setState(() {
                            if (v == true) {
                              _selected.add(item.purchaseDetailId);
                            } else {
                              _selected.remove(item.purchaseDetailId);
                            }
                          });
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      if (widget.append) {
                        controller.addIssueLines(_selected);
                      } else {
                        controller.setSelectedCategories(_selected);
                      }
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.navy,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Done (${_selected.length})',
                      style: TextStyle(fontFamily: FontFamily.semiBold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PurchaseItemTile extends StatelessWidget {
  const _PurchaseItemTile({
    required this.item,
    required this.checked,
    required this.qtyText,
    required this.onChanged,
  });

  final PurchaseReceivedJobworkData item;
  final bool checked;
  final String qtyText;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: checked ? AppColor.gold.withOpacity(0.12) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: checked ? AppColor.gold : AppColor.goldDark.withOpacity(0.20),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onChanged(!checked),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 12, 10),
          child: Row(
            children: [
              Checkbox(
                value: checked,
                activeColor: AppColor.navy,
                visualDensity: VisualDensity.compact,
                onChanged: (v) => onChanged(v == true),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: item.hasImage
                    ? Image.network(
                        item.imageUrl,
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _thumbPlaceholder(),
                      )
                    : _thumbPlaceholder(),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.jobworkCategory,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: FontFamily.semiBold,
                        fontSize: 14,
                        color: AppColor.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.supplierName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Qty: $qtyText',
                      style: TextStyle(
                        fontFamily: FontFamily.medium,
                        fontSize: 12,
                        color: AppColor.goldDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _thumbPlaceholder() {
    return Container(
      width: 52,
      height: 52,
      color: Colors.black12,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_outlined,
        color: AppColor.navy.withOpacity(0.35),
        size: 22,
      ),
    );
  }
}

/// ---------- Item select sheet ----------
class _ItemSelectSheet extends StatefulWidget {
  const _ItemSelectSheet();

  @override
  State<_ItemSelectSheet> createState() => _ItemSelectSheetState();
}

class _ItemSelectSheetState extends State<_ItemSelectSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<JobWorkController>();
    final media = MediaQuery.of(context);
    final items = Constants.itemList.where((item) {
      return (item.itemName ?? '')
          .toLowerCase()
          .contains(_query.trim().toLowerCase());
    }).toList();

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Container(
        height: (media.size.height - media.viewInsets.bottom) * 0.7,
        decoration: BoxDecoration(
          color: AppColor.cream,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Select Item',
                        style: TextStyle(
                          fontFamily: FontFamily.semiBold,
                          fontSize: 16,
                          color: AppColor.navy,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: Icon(Icons.close_rounded, color: AppColor.navy),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: TextField(
                  onChanged: (value) => setState(() => _query = value),
                  cursorColor: AppColor.goldDark,
                  style: TextStyle(
                    fontFamily: FontFamily.medium,
                    fontSize: 13.5,
                    color: AppColor.navy,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search item...',
                    hintStyle: const TextStyle(color: Colors.black38),
                    prefixIcon:
                    const Icon(Icons.search, color: AppColor.goldDark),
                    filled: true,
                    fillColor: Colors.white,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                      BorderSide(color: Colors.black.withOpacity(0.10)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                      const BorderSide(color: AppColor.gold, width: 1.4),
                    ),
                  ),
                ),
              ),

              Expanded(
                child: items.isEmpty
                    ? Center(
                  child: Text(
                    'No items found',
                    style: TextStyle(
                      color: AppColor.navy.withOpacity(0.45),
                    ),
                  ),
                )
                    : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, index) {
                    final ItemData item = items[index];
                    return _itemTile(
                      item,
                      isSelected: controller.selectedItem?.itemid ==
                          item.itemid,
                      onTap: () {
                        controller.selectItem(item);
                        Get.back();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _itemTile(
      ItemData item, {
        required bool isSelected,
        required VoidCallback onTap,
      }) {
    final subtitle = [item.category, item.unitCode]
        .map((e) => (e ?? '').toString().trim())
        .where((e) => e.isNotEmpty)
        .join(' · ');

    return Material(
      color: isSelected ? AppColor.gold.withOpacity(0.12) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected
              ? AppColor.gold
              : AppColor.goldDark.withOpacity(0.20),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.itemName ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: FontFamily.semiBold,
                        fontSize: 13.5,
                        color: AppColor.navy,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Colors.black45,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.chevron_right_rounded,
                size: 20,
                color: AppColor.goldDark,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignatureDialog extends StatefulWidget {
  const _SignatureDialog();

  @override
  State<_SignatureDialog> createState() => _SignatureDialogState();
}

class _SignatureDialogState extends State<_SignatureDialog> {
  final GlobalKey _signatureKey = GlobalKey();
  final List<Offset?> _points = [];

  Future<void> _save() async {
    final boundary = _signatureKey.currentContext!.findRenderObject()
    as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    final byteData =
    await image.toByteData(format: ui.ImageByteFormat.png);
    if (!mounted || byteData == null) return;
    Navigator.pop(context, byteData.buffer.asUint8List());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColor.cream,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Draw Signature',
        style: TextStyle(fontFamily: FontFamily.semiBold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Use your finger to sign inside the box.',
            style: TextStyle(fontSize: 11.5, color: Colors.black54),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            height: 160,
            decoration: BoxDecoration(
              color: AppColor.cream,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColor.goldDark.withOpacity(0.5)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: RepaintBoundary(
                key: _signatureKey,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (d) =>
                      setState(() => _points.add(d.localPosition)),
                  onPanUpdate: (d) =>
                      setState(() => _points.add(d.localPosition)),
                  onPanEnd: (_) => setState(() => _points.add(null)),
                  child: CustomPaint(
                    painter: _SignaturePainter(_points),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            side: const BorderSide(
              color: Color(0xFF343D4D),
              width: 1,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 12,
            ),
          ),
          child: const Text('Cancel',style: TextStyle(
              color: Colors.black
          ),),
        ),

        TextButton(
          onPressed: _points.isEmpty
              ? null
              : () => setState(_points.clear),
          style: TextButton.styleFrom(
            foregroundColor: AppColor.secondary,
            disabledForegroundColor: Colors.grey,
            side: const BorderSide(
              color: AppColor.secondary,
              width: 1,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 12,
            ),
          ),
          child: const Text('Clear',style: TextStyle(
              fontWeight: FontWeight.w500
          ),),
        ),

        ElevatedButton(
          onPressed: _points.isEmpty ? null : _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColor.navy,
            foregroundColor: AppColor.surface,
            disabledBackgroundColor: AppColor.navy,
            disabledForegroundColor: Colors.grey,
            elevation: 0,
            side: const BorderSide(
              color: AppColor.secondary,
              width: 1,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 22,
              vertical: 12,
            ),
          ),
          child: const Text(
            'Save',
            style: TextStyle(
              color: AppColor.cream,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _SignaturePainter extends CustomPainter {
  _SignaturePainter(this.points);

  final List<Offset?> points;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColor.navy
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < points.length - 1; i++) {
      final a = points[i];
      final b = points[i + 1];
      if (a != null && b != null) canvas.drawLine(a, b, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}