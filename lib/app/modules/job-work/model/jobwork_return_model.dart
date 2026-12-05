class JobworkReturnListModel {
  List<JobworkReturnListItem>? data;
  int? statusCode;
  String? responseMsg;

  JobworkReturnListModel({this.data, this.statusCode, this.responseMsg});

  factory JobworkReturnListModel.fromJson(Map<String, dynamic> json) {
    return JobworkReturnListModel(
      data: (json['data'] as List<dynamic>?)
          ?.map(
            (e) => JobworkReturnListItem.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      statusCode: json['statusCode'] as int?,
      responseMsg: json['responseMsg']?.toString(),
    );
  }
}

class JobworkReturnListItem {
  int jobworkReturnId;
  String serialNo;
  String date;
  String jobworkerName;

  JobworkReturnListItem({
    this.jobworkReturnId = 0,
    this.serialNo = '',
    this.date = '',
    this.jobworkerName = '',
  });

  factory JobworkReturnListItem.fromJson(Map<String, dynamic> json) {
    final idRaw = json['jobworkReturnId'];
    final id = idRaw is num
        ? idRaw.toInt()
        : int.tryParse(idRaw?.toString() ?? '') ?? 0;
    return JobworkReturnListItem(
      jobworkReturnId: id,
      serialNo: json['serialNo']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      jobworkerName: json['jobworkerName']?.toString() ?? '',
    );
  }
}

class JobworkReturnSaveResponse {
  dynamic data;
  int? statusCode;
  String? responseMsg;

  JobworkReturnSaveResponse({this.data, this.statusCode, this.responseMsg});

  factory JobworkReturnSaveResponse.fromJson(Map<String, dynamic> json) {
    return JobworkReturnSaveResponse(
      data: json['data'],
      statusCode: json['statusCode'] as int?,
      responseMsg: json['responseMsg']?.toString(),
    );
  }
}

class JobworkReturnDataModel {
  List<JobworkReturnData>? data;
  int? statusCode;
  String? responseMsg;

  JobworkReturnDataModel({this.data, this.statusCode, this.responseMsg});

  factory JobworkReturnDataModel.fromJson(Map<String, dynamic> json) {
    return JobworkReturnDataModel(
      data: (json['data'] as List<dynamic>?)
          ?.map(
            (e) => JobworkReturnData.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      statusCode: json['statusCode'] as int?,
      responseMsg: json['responseMsg']?.toString(),
    );
  }
}

class JobworkReturnData {
  String date;
  int serialNo;
  int jobworkerId;
  String jobworkerName;
  String remarks;
  List<JobworkReturnDetail> returnDetail;

  JobworkReturnData({
    this.date = '',
    this.serialNo = 0,
    this.jobworkerId = 0,
    this.jobworkerName = '',
    this.remarks = '',
    this.returnDetail = const [],
  });

  factory JobworkReturnData.fromJson(Map<String, dynamic> json) {
    return JobworkReturnData(
      date: json['date']?.toString() ?? '',
      serialNo: (json['serialNo'] as num?)?.toInt() ?? 0,
      jobworkerId: (json['jobworkerId'] as num?)?.toInt() ?? 0,
      jobworkerName: json['jobworkerName']?.toString() ?? '',
      remarks: json['remarks']?.toString() ?? '',
      returnDetail: (json['returnDetail'] as List<dynamic>? ?? [])
          .map(
            (e) => JobworkReturnDetail.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
    );
  }
}

class JobworkReturnDetail {
  int jobworkReturnDetailId;
  int jobworkIssueDetId;
  int jobworkCategoryId;
  String jobworkCategory;
  num number;
  num box;
  num pcs;
  num totalPCS;
  num rate;
  num amount;
  String description;
  String imageUrl;

  JobworkReturnDetail({
    this.jobworkReturnDetailId = 0,
    this.jobworkIssueDetId = 0,
    this.jobworkCategoryId = 0,
    this.jobworkCategory = '',
    this.number = 0,
    this.box = 0,
    this.pcs = 0,
    this.totalPCS = 0,
    this.rate = 0,
    this.amount = 0,
    this.description = '',
    this.imageUrl = '',
  });

  factory JobworkReturnDetail.fromJson(Map<String, dynamic> json) {
    return JobworkReturnDetail(
      jobworkReturnDetailId:
          (json['jobworkReturnDetailId'] as num?)?.toInt() ?? 0,
      jobworkIssueDetId: (json['jobworkIssueDetId'] as num?)?.toInt() ?? 0,
      jobworkCategoryId: (json['jobworkCategoryId'] as num?)?.toInt() ?? 0,
      jobworkCategory: json['jobworkCategory']?.toString() ?? '',
      number: (json['number'] as num?) ?? 0,
      box: (json['box'] as num?) ?? 0,
      pcs: (json['pcs'] as num?) ?? 0,
      totalPCS: (json['totalPCS'] as num?) ?? 0,
      rate: (json['rate'] as num?) ?? 0,
      amount: (json['amount'] as num?) ?? 0,
      description: json['description']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString() ?? '',
    );
  }
}
