class GetItemListModel {
  List<ItemData>? data;
  int? statusCode;
  String? responseMsg;

  GetItemListModel({this.data, this.statusCode, this.responseMsg});

  GetItemListModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <ItemData>[];
      json['data'].forEach((v) {
        data!.add(new ItemData.fromJson(v));
      });
    }
    statusCode = json['statusCode'];
    responseMsg = json['responseMsg'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['statusCode'] = this.statusCode;
    data['responseMsg'] = this.responseMsg;
    return data;
  }
}

class ItemData {
  int? itemid;
  String? itemCode;
  String? itemName;
  int? gstCodeId;
  String? unitCode;
  String? imageUrl;
  double? price;
  double? purchasePrice;
  double? salesDiscountper;
  String? brandName;
  String? category;
  double? stockQty;
  int? intervalQty;

  ItemData(
      {this.itemid,
        this.itemCode,
        this.itemName,
        this.gstCodeId,
        this.unitCode,
        this.price,
        this.purchasePrice,
        this.salesDiscountper,
        this.imageUrl,
        this.brandName,
        this.category,
        this.stockQty,
        this.intervalQty,});

  ItemData.fromJson(Map<String, dynamic> json) {
    itemid = json['itemid'];
    itemCode = json['itemCode']?.toString();
    itemName = json['itemName'];
    gstCodeId = json['gstCodeId'];
    unitCode = json['unitCode'];
    price = (json['price'] != null) ? (json['price'] as num).toDouble() : null;
    purchasePrice = json['purchasePrice'] != null
        ? (json['purchasePrice'] as num).toDouble()
        : null;
    salesDiscountper = json['salesDiscountper'] != null
        ? (json['salesDiscountper'] as num).toDouble()
        : null;
    imageUrl = json['imageUrl'];
    brandName = json['brandName']?.toString();
    category = json['category']?.toString();
    stockQty = json['stockQty'] != null
        ? (json['stockQty'] as num).toDouble()
        : null;
    // API may send intervalQty or orderQtyInterval
    final rawInterval = json['intervalQty'] ?? json['orderQtyInterval'];
    intervalQty = rawInterval != null ? (rawInterval as num).toInt() : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['itemid'] = this.itemid;
    data['itemCode'] = this.itemCode;
    data['itemName'] = this.itemName;
    data['gstCodeId'] = this.gstCodeId;
    data['unitCode'] = this.unitCode;
    data['price'] = this.price;
    data['purchasePrice'] = this.purchasePrice;
    data['salesDiscountper'] = this.salesDiscountper;
    data['imageUrl'] = this.imageUrl;
    data['brandName'] = this.brandName;
    data['category'] = this.category;
    data['stockQty'] = this.stockQty;
    data['intervalQty'] = this.intervalQty;
    return data;
  }
}
