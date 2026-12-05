import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:cj_jewellers/app/commons/all.dart';
import 'package:cj_jewellers/app/modules/bottom_bar/model/get_item_list.dart';
import 'package:cj_jewellers/app/modules/job-work/controllers/job_work_controller.dart';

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
                          child: Text(w.jobworkerName),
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
                _label('Job Work Category'),
                DropdownButtonFormField<int>(
                  value: controller.selectedCategory?.jobworkCategoryId,
                  hint: const Text('Select Category'),
                  items: controller.categories
                      .map(
                        (c) => DropdownMenuItem<int>(
                          value: c.jobworkCategoryId,
                          child: Text(c.jobworkCategoryName),
                        ),
                      )
                      .toList(),
                  onChanged: (id) {
                    final match = controller.categories
                        .where((c) => c.jobworkCategoryId == id)
                        .toList();
                    controller.selectCategory(
                      match.isEmpty ? null : match.first,
                    );
                  },
                  decoration: _decoration(),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _field(
                        label: 'Number',
                        controller: controller.numberController,
                        keyboardType: TextInputType.number,
                        hint: '0',
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _field(
                        label: 'Pcs',
                        controller: controller.pcsController,
                        keyboardType: TextInputType.number,
                        hint: '0',
                        onChanged: controller.onRateOrPcsChanged,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _field(
                        label: 'Rate',
                        controller: controller.rateController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        hint: '0',
                        onChanged: controller.onRateOrPcsChanged,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Amount'),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.black.withOpacity(0.10),
                              ),
                            ),
                            child: Text(
                              controller.formAmount.toStringAsFixed(2),
                              style: TextStyle(
                                fontFamily: FontFamily.semiBold,
                                fontSize: 14.5,
                                color: AppColor.navy,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _field(
                  label: 'Description',
                  controller: controller.descriptionController,
                  hint: 'Item description',
                  maxLines: 1,
                ),
                const SizedBox(height: 16),
                _field(
                  label: 'Remark',
                  controller: controller.remarkController,
                  hint: 'Enter remark',
                  maxLines: 1,
                ),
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