class JobworkIssueListModel {
  List<JobworkIssueListItem>? data;
  int? statusCode;
  String? responseMsg;

  JobworkIssueListModel({this.data, this.statusCode, this.responseMsg});

  factory JobworkIssueListModel.fromJson(Map<String, dynamic> json) {
    return JobworkIssueListModel(
      data: (json['data'] as List<dynamic>?)
          ?.map(
            (e) => JobworkIssueListItem.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      statusCode: json['statusCode'] as int?,
      responseMsg: json['responseMsg']?.toString(),
    );
  }
}

class JobworkIssueListItem {
  int jobworkIssueId;
  String serialNo;
  String date;
  String jobworkerName;
  String issuedBy;
  String signImageUrl;

  JobworkIssueListItem({
    this.jobworkIssueId = 0,
    this.serialNo = '',
    this.date = '',
    this.jobworkerName = '',
    this.issuedBy = '',
    this.signImageUrl = '',
  });

  factory JobworkIssueListItem.fromJson(Map<String, dynamic> json) {
    return JobworkIssueListItem(
      jobworkIssueId: (json['jobworkIssueId'] as num?)?.toInt() ?? 0,
      serialNo: json['serialNo']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      jobworkerName: json['jobworkerName']?.toString() ?? '',
      issuedBy: json['issuedBy']?.toString() ?? '',
      signImageUrl: json['signImageUrl']?.toString() ?? '',
    );
  }
}

class JobworkIssueSaveResponse {
  dynamic data;
  int? statusCode;
  String? responseMsg;

  JobworkIssueSaveResponse({this.data, this.statusCode, this.responseMsg});

  factory JobworkIssueSaveResponse.fromJson(Map<String, dynamic> json) {
    return JobworkIssueSaveResponse(
      data: json['data'],
      statusCode: json['statusCode'] as int?,
      responseMsg: json['responseMsg']?.toString(),
    );
  }
}

class JobworkIssueDataModel {
  List<JobworkIssueData>? data;
  int? statusCode;
  String? responseMsg;

  JobworkIssueDataModel({this.data, this.statusCode, this.responseMsg});

  factory JobworkIssueDataModel.fromJson(Map<String, dynamic> json) {
    return JobworkIssueDataModel(
      data: (json['data'] as List<dynamic>?)
          ?.map(
            (e) => JobworkIssueData.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      statusCode: json['statusCode'] as int?,
      responseMsg: json['responseMsg']?.toString(),
    );
  }
}

class JobworkIssueData {
  String date;
  int serialNo;
  int jobworkerId;
  String jobworkerName;
  String remarks;
  String signBase64string;
  num totalQty;
  num totalAmount;
  List<JobworkIssueDetail> issueDetail;

  JobworkIssueData({
    this.date = '',
    this.serialNo = 0,
    this.jobworkerId = 0,
    this.jobworkerName = '',
    this.remarks = '',
    this.signBase64string = '',
    this.totalQty = 0,
    this.totalAmount = 0,
    this.issueDetail = const [],
  });

  factory JobworkIssueData.fromJson(Map<String, dynamic> json) {
    return JobworkIssueData(
      date: json['date']?.toString() ?? '',
      serialNo: (json['serialNo'] as num?)?.toInt() ?? 0,
      jobworkerId: (json['jobworkerId'] as num?)?.toInt() ?? 0,
      jobworkerName: json['jobworkerName']?.toString() ?? '',
      remarks: json['remarks']?.toString() ?? '',
      signBase64string: json['signBase64string']?.toString() ?? '',
      totalQty: (json['totalQty'] as num?) ?? 0,
      totalAmount: (json['totalAmount'] as num?) ?? 0,
      issueDetail: (json['issueDetail'] as List<dynamic>? ?? [])
          .map(
            (e) => JobworkIssueDetail.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
    );
  }
}

class JobworkIssueDetail {
  int jobworkIssueDetId;
  int jobworkCategoryId;
  int purchaseDetailId;
  String jobworkCategory;
  num number;
  num pcs;
  num rate;
  num amount;
  String description;
  String imageBase64;

  bool isBox;
  num perBoxPcs;
  num boxCount;

  bool isPanni;
  num perPanniPcs;
  num panniCount;

  bool isCard;
  num perCardPcs;
  num cardCount;

  JobworkIssueDetail({
    this.jobworkIssueDetId = 0,
    this.jobworkCategoryId = 0,
    this.purchaseDetailId = 0,
    this.jobworkCategory = '',
    this.number = 0,
    this.pcs = 0,
    this.rate = 0,
    this.amount = 0,
    this.description = '',
    this.imageBase64 = '',
    this.isBox = false,
    this.perBoxPcs = 0,
    this.boxCount = 0,
    this.isPanni = false,
    this.perPanniPcs = 0,
    this.panniCount = 0,
    this.isCard = false,
    this.perCardPcs = 0,
    this.cardCount = 0,
  });

  factory JobworkIssueDetail.fromJson(Map<String, dynamic> json) {
    return JobworkIssueDetail(
      jobworkIssueDetId: (json['jobworkIssueDetId'] as num?)?.toInt() ?? 0,
      jobworkCategoryId: (json['jobworkCategoryId'] as num?)?.toInt() ?? 0,
      purchaseDetailId: (json['purchaseDetailId'] as num?)?.toInt() ?? 0,
      jobworkCategory: json['jobworkCategory']?.toString() ?? '',
      number: (json['number'] as num?) ?? 0,
      pcs: (json['pcs'] as num?) ?? 0,
      rate: (json['rate'] as num?) ?? 0,
      amount: (json['amount'] as num?) ?? 0,
      description: json['description']?.toString() ?? '',
      imageBase64:
      (json['imageBase64'] ?? json['imageUrl'] ?? json['imageurl'])
          ?.toString() ??
          '',
      isBox: json['isBox'] == true,
      perBoxPcs: (json['perBoxPcs'] as num?) ?? 0,
      boxCount: (json['boxCount'] as num?) ?? 0,
      isPanni: json['isPanni'] == true,
      perPanniPcs: (json['perPanniPcs'] as num?) ?? 0,
      panniCount: (json['panniCount'] as num?) ?? 0,
      isCard: json['isCard'] == true,
      perCardPcs: (json['perCardPcs'] as num?) ?? 0,
      cardCount: (json['cardCount'] as num?) ?? 0,
    );
  }
}