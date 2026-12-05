class JobworkerListModel {
  List<JobworkerData>? data;
  int? statusCode;
  String? responseMsg;

  JobworkerListModel({this.data, this.statusCode, this.responseMsg});

  factory JobworkerListModel.fromJson(Map<String, dynamic> json) {
    return JobworkerListModel(
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => JobworkerData.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      statusCode: json['statusCode'] as int?,
      responseMsg: json['responseMsg']?.toString(),
    );
  }
}

class JobworkerData {
  int jobworkerId;
  String jobworkerName;
  String mobileNumber;
  String address;

  JobworkerData({
    this.jobworkerId = 0,
    this.jobworkerName = '',
    this.mobileNumber = '',
    this.address = '',
  });

  factory JobworkerData.fromJson(Map<String, dynamic> json) {
    return JobworkerData(
      jobworkerId: (json['jobworkerId'] as num?)?.toInt() ?? 0,
      jobworkerName: json['jobworkerName']?.toString() ?? '',
      mobileNumber: json['mobileNumber']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
    );
  }
}
