import 'package:cj_jewellers/app/face/face_embedding_service.dart';
import 'package:cj_jewellers/app/modules/employee/model/employee_model.dart';

class FaceMatchResult {
  final bool ok;
  final String message;
  final int employeeId;
  final String employeeName;
  final double similarity;

  const FaceMatchResult._({
    required this.ok,
    required this.message,
    this.employeeId = 0,
    this.employeeName = '',
    this.similarity = -1,
  });

  factory FaceMatchResult.success({
    required int employeeId,
    required String employeeName,
    required double similarity,
  }) =>
      FaceMatchResult._(
        ok: true,
        message: 'Face matched',
        employeeId: employeeId,
        employeeName: employeeName,
        similarity: similarity,
      );

  factory FaceMatchResult.failure(String message, {double similarity = -1}) =>
      FaceMatchResult._(
        ok: false,
        message: message,
        similarity: similarity,
      );
}

/// Live 512-d embedding ko enrolled employee faces se match karta hai.
class FaceMatcher {
  static const double cosineMatchThreshold = 0.40;
  static const double ambiguousGap = 0.03;

  FaceMatchResult match({
    required List<double> liveEmbedding,
    required List<EmployeeModel> employees,
  }) {
    if (liveEmbedding.length != FaceEmbeddingService.embeddingSize) {
      return FaceMatchResult.failure('Invalid live face embedding. Please try again.');
    }

    final enrolled = employees.where((e) {
      final emb = e.faceEmbedding;
      return emb != null &&
          emb.length == FaceEmbeddingService.embeddingSize;
    }).toList();

    if (enrolled.isEmpty) {
      return FaceMatchResult.failure(
        'No enrolled employee faces found. Please enroll an employee face first.',
      );
    }

    EmployeeModel? bestEmployee;
    var best = -1.0;
    var second = -1.0;

    for (final employee in enrolled) {
      final score = cosine(liveEmbedding, employee.faceEmbedding!);
      if (score > best) {
        second = best;
        best = score;
        bestEmployee = employee;
      } else if (score > second) {
        second = score;
      }
    }

    if (bestEmployee == null || best < cosineMatchThreshold) {
      return FaceMatchResult.failure(
        'Face not recognized. Please try again with an enrolled employee.',
        similarity: best,
      );
    }

    if (second >= cosineMatchThreshold && (best - second) < ambiguousGap) {
      return FaceMatchResult.failure(
        'Face not recognized. Please try again with an enrolled employee.',
        similarity: best,
      );
    }

    return FaceMatchResult.success(
      employeeId: bestEmployee.id,
      employeeName: bestEmployee.name,
      similarity: best,
    );
  }

  double cosine(List<double> a, List<double> b) {
    if (a.length != b.length || a.isEmpty) return -1;
    var sum = 0.0;
    for (var i = 0; i < a.length; i++) {
      sum += a[i] * b[i];
    }
    return sum;
  }
}
