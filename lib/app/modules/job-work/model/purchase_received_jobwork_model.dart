class PurchaseReceivedJobworkListModel {
  List<PurchaseReceivedJobworkData>? data;
  int? statusCode;
  String? responseMsg;

  PurchaseReceivedJobworkListModel({
    this.data,
    this.statusCode,
    this.responseMsg,
  });

  factory PurchaseReceivedJobworkListModel.fromJson(Map<String, dynamic> json) {
    return PurchaseReceivedJobworkListModel(
      data: (json['data'] as List<dynamic>?)
          ?.map(
            (e) => PurchaseReceivedJobworkData.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      statusCode: json['statusCode'] as int?,
      responseMsg: json['responseMsg']?.toString(),
    );
  }
}

class PurchaseReceivedJobworkData {
  int purchaseDetailId;
  String billDate;
  String supplierVoucherNo;
  String supplierName;
  int jobworkCategoryId;
  String jobworkCategory;
  num qty;
  String imageUrl;

  PurchaseReceivedJobworkData({
    this.purchaseDetailId = 0,
    this.billDate = '',
    this.supplierVoucherNo = '',
    this.supplierName = '',
    this.jobworkCategoryId = 0,
    this.jobworkCategory = '',
    this.qty = 0,
    this.imageUrl = '',
  });

  factory PurchaseReceivedJobworkData.fromJson(Map<String, dynamic> json) {
    return PurchaseReceivedJobworkData(
      purchaseDetailId: (json['purchaseDetailId'] as num?)?.toInt() ?? 0,
      billDate: json['billDate']?.toString() ?? '',
      supplierVoucherNo: json['supplierVoucherNo']?.toString() ?? '',
      supplierName: json['supplierName']?.toString() ?? '',
      jobworkCategoryId: (json['jobworkCategoryId'] as num?)?.toInt() ?? 0,
      jobworkCategory: json['jobworkCategory']?.toString() ?? '',
      qty: (json['qty'] as num?) ?? 0,
      imageUrl: (json['imageUrl'] ?? json['imageurl'])?.toString() ?? '',
    );
  }

  bool get hasImage =>
      imageUrl.startsWith('http://') || imageUrl.startsWith('https://');
}
