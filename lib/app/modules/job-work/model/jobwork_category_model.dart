class JobworkCategoryListModel {
  List<JobworkCategoryData>? data;
  int? statusCode;
  String? responseMsg;

  JobworkCategoryListModel({this.data, this.statusCode, this.responseMsg});

  factory JobworkCategoryListModel.fromJson(Map<String, dynamic> json) {
    return JobworkCategoryListModel(
      data: (json['data'] as List<dynamic>?)
          ?.map(
            (e) => JobworkCategoryData.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      statusCode: json['statusCode'] as int?,
      responseMsg: json['responseMsg']?.toString(),
    );
  }
}

class JobworkCategoryData {
  int jobworkCategoryId;
  String jobworkCategoryName;

  JobworkCategoryData({
    this.jobworkCategoryId = 0,
    this.jobworkCategoryName = '',
  });

  factory JobworkCategoryData.fromJson(Map<String, dynamic> json) {
    return JobworkCategoryData(
      jobworkCategoryId: (json['jobworkCategoryId'] as num?)?.toInt() ?? 0,
      jobworkCategoryName: json['jobworkCategoryName']?.toString() ?? '',
    );
  }
}
