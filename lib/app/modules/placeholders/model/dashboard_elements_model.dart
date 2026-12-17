class DashboardElementsModel {
  List<DashboardElement>? data;
  int? statusCode;
  String? responseMsg;

  DashboardElementsModel({this.data, this.statusCode, this.responseMsg});

  factory DashboardElementsModel.fromJson(Map<String, dynamic> json) {
    return DashboardElementsModel(
      data: (json['data'] as List<dynamic>?)
          ?.map(
            (e) => DashboardElement.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      statusCode: json['statusCode'] as int?,
      responseMsg: json['responseMsg']?.toString(),
    );
  }
}

class DashboardElement {
  String elementTitle;
  String value;

  DashboardElement({this.elementTitle = '', this.value = ''});

  factory DashboardElement.fromJson(Map<String, dynamic> json) {
    return DashboardElement(
      elementTitle: json['elementTitle']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
    );
  }
}

class DashboardStats {
  String jobworkers;
  String issueQty;
  String issueAmount;
  String receivedQty;
  String receivedAmount;
  String pendingQty;
  String pendingAmount;

  DashboardStats({
    this.jobworkers = '0',
    this.issueQty = '0',
    this.issueAmount = '0',
    this.receivedQty = '0',
    this.receivedAmount = '0',
    this.pendingQty = '0',
    this.pendingAmount = '0',
  });

  factory DashboardStats.fromElements(List<DashboardElement> list) {
    String v(String key) {
      final match = list.where(
        (e) => e.elementTitle.toLowerCase() == key.toLowerCase(),
      );
      return match.isEmpty ? '0' : match.first.value;
    }

    return DashboardStats(
      jobworkers: v('Jobworkers'),
      issueQty: v('IssueQty'),
      issueAmount: v('IssueAmount'),
      receivedQty: v('ReceivedQty'),
      receivedAmount: v('ReceivedAmount'),
      pendingQty: v('PendingQty'),
      pendingAmount: v('PendingAmount'),
    );
  }
}
