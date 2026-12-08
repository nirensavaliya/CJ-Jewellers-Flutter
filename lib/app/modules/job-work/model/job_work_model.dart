class JobWorkModel {
  int jobworkIssueId;
  String serialNo;
  String date;
  String jobMaster;
  int itemId;
  String itemName;
  String number;
  int pcs;
  String remark;
  String signatureBase64;
  String signImageUrl;
  String status;
  int returnedPcs;
  String issuedBy;
  String imageUrl;


  JobWorkModel({
    this.jobworkIssueId = 0,
    this.serialNo = '',
    this.date = '',
    this.jobMaster = '',
    this.itemId = 0,
    this.itemName = '',
    this.number = '',
    this.pcs = 0,
    this.remark = '',
    this.signatureBase64 = '',
    this.signImageUrl = '',
    this.status = 'Pending',
    this.returnedPcs = 0,
    this.issuedBy = '',
    this.imageUrl = ''
  });

  int get remainingPcs {
    final remaining = pcs - returnedPcs;
    return remaining < 0 ? 0 : remaining;
  }

  bool get hasNetworkSign =>
      signImageUrl.startsWith('http://') || signImageUrl.startsWith('https://');
  bool get hasNetworkImage =>
      imageUrl.startsWith('http://') || imageUrl.startsWith('https://');

  factory JobWorkModel.fromJson(Map<String, dynamic> json) {
    return JobWorkModel(
      jobworkIssueId: (json['jobworkIssueId'] as num?)?.toInt() ?? 0,
      serialNo: json['serialNo']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      jobMaster: json['jobMaster']?.toString() ??
          json['jobworkerName']?.toString() ??
          '',
      itemId: (json['itemId'] as num?)?.toInt() ?? 0,
      itemName: json['itemName']?.toString() ??
          json['issuedBy']?.toString() ??
          '',
      number: json['number']?.toString() ?? '',
      pcs: (json['pcs'] as num?)?.toInt() ?? 0,
      remark: json['remark']?.toString() ?? '',
      signatureBase64: json['signatureBase64']?.toString() ?? '',
      signImageUrl: json['signImageUrl']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Pending',
      returnedPcs: (json['returnedPcs'] as num?)?.toInt() ?? 0,
      issuedBy: json['issuedBy']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString() ?? ''
    );
  }

  /// IssueList API item → UI model
  factory JobWorkModel.fromIssueListItem(Map<String, dynamic> json) {
    return JobWorkModel(
      jobworkIssueId: (json['jobworkIssueId'] as num?)?.toInt() ?? 0,
      serialNo: json['serialNo']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      jobMaster: json['jobworkerName']?.toString() ?? '',
      itemName: json['issuedBy']?.toString().isNotEmpty == true
          ? 'Issued by ${json['issuedBy']}'
          : 'Job Work Issue',
      signImageUrl: json['signImageUrl']?.toString() ?? '',
      status: 'Pending',
      issuedBy: json['issuedBy']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'jobworkIssueId': jobworkIssueId,
        'serialNo': serialNo,
        'date': date,
        'jobMaster': jobMaster,
        'itemId': itemId,
        'itemName': itemName,
        'number': number,
        'pcs': pcs,
        'remark': remark,
        'signatureBase64': signatureBase64,
        'signImageUrl': signImageUrl,
        'status': status,
        'returnedPcs': returnedPcs,
        'issuedBy': issuedBy,
      };
}


class JobWorkReturnEntry {
  final int box;
  final int pcs;
  bool isVerified;
  String verifySignature;

   JobWorkReturnEntry({
    required this.box,
    required this.pcs,
    this.isVerified = false,
    this.verifySignature = '',
  });

  int get totalPcs => box * pcs;

  factory JobWorkReturnEntry.fromJson(Map<String, dynamic> json) {
    return JobWorkReturnEntry(
      box: (json['box'] as num?)?.toInt() ?? 0,
      pcs: (json['pcs'] as num?)?.toInt() ?? 0,
      isVerified: json['isVerified'] == true,
      verifySignature: json['verifySignature']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'box': box,
    'pcs': pcs,
    'totalPcs': totalPcs,
    'isVerified': isVerified,
    'verifySignature': verifySignature,
  };
}

class JobWorkReturnRecord {
  final String serialNo;
  final String date;
  final int itemId;
  final String itemName;
  final String jobMaster;
  final List<JobWorkReturnEntry> entries;
  final String signImageUrl;

  JobWorkReturnRecord({
    required this.serialNo,
    required this.date,
    required this.itemId,
    required this.itemName,
    required this.jobMaster,
    required this.entries,
    this.signImageUrl = '',
  });

  int get totalBoxes => entries.fold(0, (sum, entry) => sum + entry.box);

  int get totalPcs => entries.fold(0, (sum, entry) => sum + entry.totalPcs);

  bool get hasNetworkSign =>
      signImageUrl.startsWith('http://') || signImageUrl.startsWith('https://');

  factory JobWorkReturnRecord.fromJson(Map<String, dynamic> json) {
    return JobWorkReturnRecord(
      serialNo: json['serialNo']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      itemId: (json['itemId'] as num?)?.toInt() ?? 0,
      itemName: json['itemName']?.toString() ?? '',
      jobMaster: json['jobMaster']?.toString() ?? '',
      entries: (json['entries'] as List<dynamic>? ?? [])
          .map(
            (entry) => JobWorkReturnEntry.fromJson(
              Map<String, dynamic>.from(entry as Map),
            ),
          )
          .toList(),
      signImageUrl: json['imageUrl']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'serialNo': serialNo,
        'date': date,
        'itemId': itemId,
        'itemName': itemName,
        'jobMaster': jobMaster,
        'entries': entries.map((entry) => entry.toJson()).toList(),
        'totalBoxes': totalBoxes,
        'totalPcs': totalPcs,
        'imageUrl': signImageUrl,
      };
}