class JobworkIssuePendingListModel {
  List<IssuePendingItem>? data;
  int? statusCode;
  String? responseMsg;

  JobworkIssuePendingListModel({
    this.data,
    this.statusCode,
    this.responseMsg,
  });

  factory JobworkIssuePendingListModel.fromJson(Map<String, dynamic> json) {
    return JobworkIssuePendingListModel(
      data: (json['data'] as List<dynamic>?)
          ?.map(
            (e) => IssuePendingItem.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      statusCode: json['statusCode'] as int?,
      responseMsg: json['responseMsg']?.toString(),
    );
  }
}

class IssuePendingItem {
  int jobworkIssueId;
  String date;
  int serialNo;
  int jobworkerId;
  String jobworkerName;
  int jobworkIssueDetId;
  int jobworkCategoryId;
  String jobworkCategory;
  num number;
  num pcs;
  num pendingPCS;
  num rate;
  String description;
  String imageUrl;

  IssuePendingItem({
    this.jobworkIssueId = 0,
    this.date = '',
    this.serialNo = 0,
    this.jobworkerId = 0,
    this.jobworkerName = '',
    this.jobworkIssueDetId = 0,
    this.jobworkCategoryId = 0,
    this.jobworkCategory = '',
    this.number = 0,
    this.pcs = 0,
    this.pendingPCS = 0,
    this.rate = 0,
    this.description = '',
    this.imageUrl = '',
  });

  factory IssuePendingItem.fromJson(Map<String, dynamic> json) {
    return IssuePendingItem(
      jobworkIssueId: (json['jobworkIssueId'] as num?)?.toInt() ?? 0,
      date: json['date']?.toString() ?? '',
      serialNo: (json['serialNo'] as num?)?.toInt() ??
          int.tryParse(json['serialNo']?.toString() ?? '') ??
          0,
      jobworkerId: (json['jobworkerId'] as num?)?.toInt() ?? 0,
      jobworkerName: json['jobworkerName']?.toString() ?? '',
      jobworkIssueDetId: (json['jobworkIssueDetId'] as num?)?.toInt() ?? 0,
      jobworkCategoryId: (json['jobworkCategoryId'] as num?)?.toInt() ?? 0,
      jobworkCategory: json['jobworkCategory']?.toString() ?? '',
      number: (json['number'] as num?) ?? 0,
      pcs: (json['pcs'] as num?) ?? 0,
      pendingPCS: (json['pendingPCS'] as num?) ?? 0,
      rate: (json['rate'] as num?) ?? 0,
      description: json['description']?.toString() ?? '',
      imageUrl: (json['imageurl'] ?? json['imageUrl'])?.toString() ?? '',
    );
  }

  int get returnedPcs {
    final v = pcs.round() - pendingPCS.round();
    return v < 0 ? 0 : v;
  }
}
