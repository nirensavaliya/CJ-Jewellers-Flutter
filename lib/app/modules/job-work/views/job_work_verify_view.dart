import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cj_jewellers/app/commons/all.dart';
import 'package:cj_jewellers/app/modules/job-work/controllers/job_work_verify_controller.dart';
import 'package:cj_jewellers/app/modules/job-work/model/jobwork_verify_model.dart';

import '../../../commons/app_toast.dart';
import '../../../commons/preview_image.dart';

class JobWorkVerifyView extends StatefulWidget {
  const JobWorkVerifyView({super.key});

  @override
  State<JobWorkVerifyView> createState() => _JobWorkVerifyViewState();
}

class _JobWorkVerifyViewState extends State<JobWorkVerifyView> {
  JobWorkVerifyController get controller => Get.find<JobWorkVerifyController>();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<JobWorkVerifyController>(
      builder: (c) {
        final isPending = c.selectedTab == 0;
        final list = isPending ? c.pendingGroups : c.verifiedGroups;

        return CommonScreen(
          title: 'Job Work Return Verify',
          scaffoldColor: AppColor.cream,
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
                        onTap: () => c.setTab(0),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _tabChip(
                        label: 'Verified',
                        selected: !isPending,
                        onTap: () => c.setTab(1),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: DropdownButtonFormField<int?>(
                  value: c.selectedJobworkerId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Job Worker',
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('All Job Workers'),
                    ),
                    ...c.jobworkers.map(
                      (w) => DropdownMenuItem<int?>(
                        value: w.jobworkerId,
                        child: Text(w.jobworkerName),
                      ),
                    ),
                  ],
                  onChanged: c.selectJobworkerId,
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? Center(
                        child: Text(
                          isPending
                              ? 'No pending returns'
                              : 'No verified returns',
                          style: TextStyle(
                            color: AppColor.navy.withOpacity(0.45),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        itemCount: list.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 8),
                        itemBuilder: (_, i) => _card(list[i], isPending),
                      ),
              ),
              if (isPending)
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child:        ElevatedButton(
                      onPressed: () => c.saveVerify(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.navy,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(46),
                      ),
                      child: const Text('Save'),
                    ),
                        // Expanded(
                        //   child: OutlinedButton.icon(
                        //     onPressed: _openSign,
                        //     icon: Icon(
                        //       c.verifySignBytes == null
                        //           ? Icons.draw_outlined
                        //           : Icons.check_circle,
                        //     ),
                        //     label: Text(
                        //       c.verifySignBytes == null ? 'Sign' : 'Signed',
                        //     ),
                        //     style: OutlinedButton.styleFrom(
                        //       foregroundColor: AppColor.navy,
                        //       minimumSize: const Size.fromHeight(46),
                        //     ),
                        //   ),
                        // ),
                        // const SizedBox(width: 12),


                  ),
                ),
            ],
          ),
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

  Widget _card(PendingVerificationGroup group, bool canSelect) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.goldDark.withOpacity(0.30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Builder(
                  builder: (_) {
                    final img = group.details
                        .map((e) => e.imageUrl.trim())
                        .firstWhere(
                          (u) => u.startsWith('http'),
                      orElse: () => '',
                    );

                    if (img.isEmpty) {
                      return Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: AppColor.classicGoldLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.diamond_outlined,
                          color: AppColor.navy,
                          size: 32,
                        ),
                      );
                    }

                    return GestureDetector(
                      onTap: () => showImagePreview(context, img, group.category),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          img,
                          width: 58,
                          height: 58,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 58,
                            height: 58,
                            color: AppColor.classicGoldLight,
                            child: const Icon(Icons.diamond_outlined, color: AppColor.navy),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.category,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: FontFamily.semiBold,
                          fontSize: 15,
                          color: AppColor.navy,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'RT-${group.serialNo}  •  ${group.jobworkerName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      group.date,
                      style: const TextStyle(fontSize: 11, color: Colors.black45),
                    ),
                    if (group.time.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        group.time,
                        style: const TextStyle(fontSize: 10, color: Colors.black38),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Container(
            color: AppColor.navy.withOpacity(0.07),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: _tableRow(
              _headText('Box'),
              _headText('Per Pcs'),
              _headText('Damage'),
              _headText('Total'),
              _headText(canSelect ? 'Action' : 'Status'),
            ),
          ),
          for (var i = 0; i < group.details.length; i++) ...[
            if (i > 0)
              Divider(height: 1, color: Colors.black.withOpacity(0.08)),
            _entryRow(group.details[i], canSelect),
          ],
        ],
      ),
    );
  }

  Widget _entryRow(PendingVerificationItem item, bool canSelect) {
    final selected =
        controller.isDetailSelected(item.jobworkReturnDetailId);

    return Container(
      color: selected ? Colors.green.withOpacity(0.06) : null,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: _tableRow(
        _valueText('${item.boxCount.round()}', AppColor.navy),
        _valueText('${item.perBoxPcs.round()}', AppColor.navy),
        _valueText(
          '${item.damagePcs.round()}',
          item.damagePcs > 0 ? Colors.red : AppColor.navy,
        ),
        _valueText('${item.totalPCS.round()}', AppColor.goldDark),
        canSelect
            ? _verifyButton(
                selected,
                () => controller
                    .toggleVerifyDetail(item.jobworkReturnDetailId),
              )
            : Text(
                'Verified',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: FontFamily.semiBold,
                  fontSize: 12,
                  color: Colors.green.shade700,
                ),
              ),
      ),
    );
  }

  Widget _verifyButton(bool selected, VoidCallback onTap) {
    return SizedBox(
      width: 78,
      height: 34,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: selected ? Colors.white : AppColor.navy,
          foregroundColor: selected ? Colors.green.shade700 : Colors.white,
          elevation: 0,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        child: Text(
          selected ? 'Verified' : 'Verify',
          style: TextStyle(fontFamily: FontFamily.semiBold, fontSize: 12),
        ),
      ),
    );
  }

  Widget _tableRow(Widget box, Widget pcs,  Widget damage, Widget total, Widget verify) {
    return Row(
      children: [
        Expanded(child: Center(child: box)),
        Expanded(child: Center(child: pcs)),
        Expanded(child: Center(child: damage)),
        Expanded(child: Center(child: total)),
        SizedBox(width: 78, child: Center(child: verify)),
      ],
    );
  }

  Widget _headText(String text) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: FontFamily.semiBold,
        fontSize: 12,
        color: AppColor.navy.withOpacity(0.65),
      ),
    );
  }

  Widget _valueText(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: FontFamily.semiBold,
        fontSize: 15,
        color: color,
      ),
    );
  }

  Future<void> _openSign() async {
    if (controller.selectedDetailIds.isEmpty) {
      AppToast.warning('Please select Verify');
      return;
    }

    final points = <Offset?>[];
    const size = Size(260, 160);

    final bytes = await showDialog<Uint8List>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (_, setDialog) => Dialog(
          backgroundColor: AppColor.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      height: 44,
                      width: 44,
                      decoration: BoxDecoration(
                        color: AppColor.primary.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.draw_rounded,
                        color: AppColor.primary,
                        size: 23,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Add Signature',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColor.heading,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Please sign inside the box below',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColor.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      icon: const Icon(Icons.close_rounded),
                      color: AppColor.secondary,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  height: size.height,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColor.border,
                      width: 1.2,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 10,
                        left: 12,
                        child: Text(
                          'SIGN HERE',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                            color: AppColor.dustyRose,
                          ),
                        ),
                      ),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onPanStart: (d) =>
                            setDialog(() => points.add(d.localPosition)),
                        onPanUpdate: (d) =>
                            setDialog(() => points.add(d.localPosition)),
                        onPanEnd: (_) => setDialog(() => points.add(null)),
                        child: SizedBox(
                          width: double.infinity,
                          height: size.height,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: CustomPaint(
                              painter: _SignPainter(points),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => setDialog(() => points.clear()),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Clear'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColor.primary,
                          side: const BorderSide(color: AppColor.border),
                          minimumSize: const Size(0, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (points.isEmpty) return;
                          final recorder = ui.PictureRecorder();
                          _SignPainter(points).paint(
                            Canvas(recorder),
                            size,
                          );
                          final image = await recorder
                              .endRecording()
                              .toImage(
                                size.width.toInt(),
                                size.height.toInt(),
                              );
                          final data = await image.toByteData(
                            format: ui.ImageByteFormat.png,
                          );
                          image.dispose();
                          if (dialogContext.mounted && data != null) {
                            Navigator.pop(
                              dialogContext,
                              data.buffer.asUint8List(),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primary,
                          foregroundColor: AppColor.iconLight,
                          elevation: 0,
                          minimumSize: const Size(0, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: const Text('Done'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (bytes != null) {
      controller.setVerifySign(bytes);
    }
  }
}

class _SignPainter extends CustomPainter {
  _SignPainter(this.points);

  final List<Offset?> points;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < points.length - 1; i++) {
      final a = points[i], b = points[i + 1];
      if (a != null && b != null) canvas.drawLine(a, b, paint);
    }
  }

  @override
  bool shouldRepaint(_SignPainter oldDelegate) => true;
}
