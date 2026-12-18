import 'dart:convert';

class EmployeeFaceBiometricListModel {
  List<EmployeeModel>? data;
  int? statusCode;
  String? responseMsg;

  EmployeeFaceBiometricListModel({
    this.data,
    this.statusCode,
    this.responseMsg,
  });

  factory EmployeeFaceBiometricListModel.fromJson(Map<String, dynamic> json) {
    return EmployeeFaceBiometricListModel(
      data: (json['data'] as List<dynamic>?)
          ?.map(
            (e) => EmployeeModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      statusCode: json['statusCode'] as int?,
      responseMsg: json['responseMsg']?.toString(),
    );
  }
}

class EmployeeModel {
  final int id;
  final String name;
  final String mobileNumber;
  final String imageUrl;
  List<double>? faceEmbedding;
  bool embeddingRegistered;

  bool get hasFace =>
      embeddingRegistered ||
      (faceEmbedding != null && faceEmbedding!.isNotEmpty);

  bool get hasFaceImage {
    final url = imageUrl.trim();
    if (!(url.startsWith('http://') || url.startsWith('https://'))) {
      return false;
    }
    // Empty blob path like ".../cjjwellers/.jpg" ignore
    final name = url.split('/').last;
    return name.isNotEmpty && name != '.jpg' && name != '.jpeg' && name != '.png';
  }

  EmployeeModel({
    required this.id,
    required this.name,
    this.mobileNumber = '',
    this.imageUrl = '',
    this.faceEmbedding,
    this.embeddingRegistered = false,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    final raw = json['embedding'];
    final parsed = _parseEmbedding(raw);
    return EmployeeModel(
      id: int.tryParse(json['employeeId']?.toString() ?? '') ?? 0,
      name: json['employeeName']?.toString() ?? '',
      mobileNumber: json['mobileNumber']?.toString() ?? '',
      imageUrl: (json['imageUrl'] ?? json['imageurl'])?.toString() ?? '',
      faceEmbedding: parsed,
      embeddingRegistered: parsed != null || _hasEmbeddingValue(raw),
    );
  }

  EmployeeModel copyWith({
    int? id,
    String? name,
    String? mobileNumber,
    String? imageUrl,
    List<double>? faceEmbedding,
    bool? embeddingRegistered,
  }) {
    return EmployeeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      imageUrl: imageUrl ?? this.imageUrl,
      faceEmbedding: faceEmbedding ?? this.faceEmbedding,
      embeddingRegistered:
          embeddingRegistered ?? this.embeddingRegistered,
    );
  }

  static bool _hasEmbeddingValue(dynamic raw) {
    if (raw == null) return false;
    if (raw is List) return raw.isNotEmpty;
    final text = raw.toString().trim();
    return text.isNotEmpty && text.toLowerCase() != 'null';
  }

  static List<double>? _parseEmbedding(dynamic raw) {
    if (raw == null) return null;

    if (raw is List) {
      final values = raw
          .map((e) => double.tryParse(e.toString()) ?? 0)
          .toList();
      return values.isEmpty ? null : values;
    }

    final text = raw.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return null;

    try {
      final decoded = jsonDecode(text);
      if (decoded is List) {
        final values = decoded
            .map((e) => double.tryParse(e.toString()) ?? 0)
            .toList();
        return values.isEmpty ? null : values;
      }
    } catch (_) {}

    if (text.contains(',')) {
      final values = text
          .split(',')
          .map((e) => double.tryParse(e.trim()))
          .whereType<double>()
          .toList();
      return values.isEmpty ? null : values;
    }

    return null;
  }
}
