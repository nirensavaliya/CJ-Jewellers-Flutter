class NextSerialNoModel {
  SerialData? data;
  int? statusCode;
  String? responseMsg;

  NextSerialNoModel({this.data, this.statusCode, this.responseMsg});

  NextSerialNoModel.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null ? new SerialData.fromJson(json['data']) : null;
    statusCode = json['statusCode'];
    responseMsg = json['responseMsg'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['statusCode'] = this.statusCode;
    data['responseMsg'] = this.responseMsg;
    return data;
  }
}

class SerialData {
  int? serialNumber;
  int? orderNumber;
  int? serialNo;

  SerialData({this.serialNumber, this.orderNumber, this.serialNo});

  SerialData.fromJson(Map<String, dynamic> json) {
    serialNumber = (json['serialNumber'] as num?)?.toInt();
    orderNumber = (json['orderNumber'] as num?)?.toInt();
    serialNo = (json['serialNo'] as num?)?.toInt();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['serialNumber'] = serialNumber;
    data['orderNumber'] = orderNumber;
    data['serialNo'] = serialNo;
    return data;
  }
}
