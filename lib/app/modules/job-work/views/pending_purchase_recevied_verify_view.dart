import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cj_jewellers/app/commons/all.dart';
import 'package:cj_jewellers/app/commons/preview_image.dart';

import '../controllers/pending_purchase_verify_controller.dart';
import '../model/purchase_recevied_verify_model.dart';

class PendingPurchaseReceviedVerifyView
    extends GetView<PendingPurchaseReceivedVerifyController> {
  const PendingPurchaseReceviedVerifyView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PendingPurchaseReceivedVerifyController>(
      builder: (c) {
        final isPending = c.selectedTab == 0;
        final list = isPending ? c.pendingGroups : c.verifiedGroups;

        return CommonScreen(
          title: 'Purchase Received Verify',
          scaffoldColor: AppColor.cream,
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: _tabChip('Pending', isPending, () => c.setTab(0)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child:
                      _tabChip('Received', !isPending, () => c.setTab(1)),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
                child: DropdownButtonFormField<String?>(
                  value: c.selectedCategory,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Job Work Category',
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
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('All Categories'),
                    ),
                    ...c.categories.map(
                          (name) => DropdownMenuItem<String?>(
                        value: name,
                        child: Text(name),
                      ),
                    ),
                  ],
                  onChanged: c.selectCategory,
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? Center(
                  child: Text(
                    isPending
                        ? 'No pending purchases'
                        : 'No verified purchases',
                    style: TextStyle(
                      color: AppColor.navy.withOpacity(0.45),
                    ),
                  ),
                )
                    : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) =>
                      _card(context, list[i], isPending),
                ),
              ),
              if (isPending)
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: ElevatedButton(
                      onPressed: c.isSaving ? null : () => c.save(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.navy,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(46),
                      ),
                      child: Text(c.isSaving ? 'Please wait...' : 'Save'),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _tabChip(String label, bool selected, VoidCallback onTap) {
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

  Widget _card(
      BuildContext context,
      PurchaseReceivedGroup group,
      bool canSelect,
      ) {
    final first = group.first;
    final img = group.details.map((e) => e.imageUrl.trim()).firstWhere(
          (u) => u.startsWith('http'),
      orElse: () => '',
    );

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
                if (img.isEmpty)
                  _placeholder()
                else
                  GestureDetector(
                    onTap: () => showImagePreview(
                      context,
                      img,
                      first.jobworkCategory,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        img,
                        width: 58,
                        height: 58,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _placeholder(),
                      ),
                    ),
                  ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        first.jobworkCategory,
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
                        '${first.supplierVoucherNo}  •  ${first.supplierName}',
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
                Text(
                  first.billDate.replaceAll('-', '/'),
                  style: const TextStyle(fontSize: 11, color: Colors.black45),
                ),
              ],
            ),
          ),
          Container(
            color: AppColor.navy.withOpacity(0.07),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: _tableRow(
              _headText('Colour'),
              _headText('Qty'),
              _headText('Days'),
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

  Widget _placeholder() {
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

  Widget _entryRow(PurchaseReceivedItem item, bool canSelect) {
    final selected =
    controller.selectedDetailIds.contains(item.purchaseDetailId);

    return Container(
      color: selected ? Colors.green.withOpacity(0.06) : null,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: _tableRow(
        _valueText(item.colour.isEmpty ? '-' : item.colour, AppColor.navy),
        _valueText('${item.qty}', AppColor.goldDark),
        _valueText('${item.daysCount}', AppColor.navy),
        canSelect
            ? _verifyButton(
          selected,
              () => controller.toggleDetail(item.purchaseDetailId),
        )
            : Text(
          'Verified',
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

  Widget _tableRow(Widget colour, Widget qty, Widget days, Widget action) {
    return Row(
      children: [
        Expanded(child: Center(child: colour)),
        Expanded(child: Center(child: qty)),
        Expanded(child: Center(child: days)),
        SizedBox(width: 78, child: Center(child: action)),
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
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: FontFamily.semiBold,
        fontSize: 15,
        color: color,
      ),
    );
  }
}