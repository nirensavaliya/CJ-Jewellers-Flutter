int _toInt(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

/// PendingPurchaseReceivedVerificationList ka ek item
class PurchaseReceivedItem {
  PurchaseReceivedItem({
    required this.purchaseDetailId,
    required this.billDate,
    required this.supplierVoucherNo,
    required this.supplierName,
    required this.daysCount,
    required this.jobworkCategory,
    required this.colour,
    required this.qty,
    required this.imageUrl,
  });

  final int purchaseDetailId;
  final String billDate;
  final String supplierVoucherNo;
  final String supplierName;
  final int daysCount;
  final String jobworkCategory;
  final String colour;
  final int qty;
  final String imageUrl;

  factory PurchaseReceivedItem.fromJson(Map<String, dynamic> json) {
    return PurchaseReceivedItem(
      purchaseDetailId: _toInt(json['purchaseDetailId']),
      billDate: '${json['billDate'] ?? ''}',
      supplierVoucherNo: '${json['supplierVoucherNo'] ?? ''}',
      supplierName: '${json['supplierName'] ?? ''}',
      daysCount: _toInt(json['daysCount']),
      jobworkCategory: '${json['jobworkCategory'] ?? ''}',
      colour: '${json['colour'] ?? ''}',
      qty: _toInt(json['qty']),
      imageUrl: '${json['imageUrl'] ?? ''}',
    );
  }
}

/// Ek card = same voucher, supplier, date aur category
class PurchaseReceivedGroup {
  PurchaseReceivedGroup(this.details);

  final List<PurchaseReceivedItem> details;

  PurchaseReceivedItem get first => details.first;
}