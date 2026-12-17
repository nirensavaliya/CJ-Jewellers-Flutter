class JobworkPendingVerificationListModel {
  List<PendingVerificationItem>? data;
  int? statusCode;
  String? responseMsg;

  JobworkPendingVerificationListModel({
    this.data,
    this.statusCode,
    this.responseMsg,
  });

  factory JobworkPendingVerificationListModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return JobworkPendingVerificationListModel(
      data: (json['data'] as List<dynamic>?)
          ?.map(
            (e) => PendingVerificationItem.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      statusCode: json['statusCode'] as int?,
      responseMsg: json['responseMsg']?.toString(),
    );
  }
}

class PendingVerificationItem {
  int jobworkReturnId;
  String date;
  int serialNo;
  int jobworkerId;
  String jobworkerName;
  int jobworkReturnDetailId;
  String jobworkCategory;
  num number;
  num box;
  num pcs;
  num totalPCS;
  num damagePcs;
  String imageUrl;
  bool isVerified;

  bool isBox;
  num perBoxPcs;
  num boxCount;

  bool isPanni;
  num perPanniPcs;
  num panniCount;

  bool isCard;
  num perCardPcs;
  num cardCount;

  PendingVerificationItem({
    this.jobworkReturnId = 0,
    this.date = '',
    this.serialNo = 0,
    this.jobworkerId = 0,
    this.jobworkerName = '',
    this.jobworkReturnDetailId = 0,
    this.jobworkCategory = '',
    this.number = 0,
    this.box = 0,
    this.pcs = 0,
    this.totalPCS = 0,
    this.imageUrl = '',
    this.isVerified = false,
    this.damagePcs = 0,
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

  factory PendingVerificationItem.fromJson(Map<String, dynamic> json) {
    return PendingVerificationItem(
      jobworkReturnId: (json['jobworkReturnId'] as num?)?.toInt() ?? 0,
      date: json['date']?.toString() ?? '',
      serialNo: (json['serialNo'] as num?)?.toInt() ??
          int.tryParse(json['serialNo']?.toString() ?? '') ??
          0,
      jobworkerId: (json['jobworkerId'] as num?)?.toInt() ?? 0,
      jobworkerName: json['jobworkerName']?.toString() ?? '',
      jobworkReturnDetailId:
          (json['jobworkReturnDetailId'] as num?)?.toInt() ?? 0,
      jobworkCategory: json['jobworkCategory']?.toString() ?? '',
      number: (json['number'] as num?) ?? 0,
      box: (json['box'] as num?) ?? 0,
      pcs: (json['pcs'] as num?) ?? 0,
      totalPCS: (json['totalPCS'] as num?) ?? 0,
      imageUrl: json['imageUrl']?.toString() ?? '',
      isVerified: json['isVerified'] == true,
      damagePcs: (json['damagePcs'] as num?) ?? 0,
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

/// Grouped card for verify UI
class PendingVerificationGroup {
  final int jobworkReturnId;
  final int serialNo;
  final String date;
  final String time; // NEW
  final String jobworkerName;
  final String category;
  final List<PendingVerificationItem> details;

  PendingVerificationGroup({
    required this.jobworkReturnId,
    required this.serialNo,
    required this.date,
    this.time = '',
    required this.jobworkerName,
    required this.category,
    required this.details,
  });
}

class JobworkVerifySaveResponse {
  dynamic data;
  int? statusCode;
  String? responseMsg;

  JobworkVerifySaveResponse({this.data, this.statusCode, this.responseMsg});

  factory JobworkVerifySaveResponse.fromJson(Map<String, dynamic> json) {
    return JobworkVerifySaveResponse(
      data: json['data'],
      statusCode: json['statusCode'] as int?,
      responseMsg: json['responseMsg']?.toString(),
    );
  }
}
