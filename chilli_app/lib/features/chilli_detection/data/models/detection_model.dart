import '../../../../core/constants/api_constants.dart';

class DetectionResult {
  final int id;
  final String classLabel;
  final String displayName;
  final double confidence;
  final String fullImageUrl;
  final String description;
  final String treatmentSteps;
  final String preventionTips;
  final String? detectedAt;

  DetectionResult({
    required this.id,
    required this.classLabel,
    required this.displayName,
    required this.confidence,
    required this.fullImageUrl,
    required this.description,
    required this.treatmentSteps,
    required this.preventionTips,
    this.detectedAt,
  });

  factory DetectionResult.fromJson(Map<String, dynamic> json) {
    final rawImagePath = json['image_url'] ?? '';
    return DetectionResult(
      id: json['history_id'] ?? json['id'] ?? 0,
      classLabel: json['class'] ?? json['class_label'] ?? '',
      displayName: json['display_name'] ?? json['class'] ?? '',
      confidence: (json['confidence'] ?? json['confidence_score'] ?? 0 as num)
          .toDouble(),
      fullImageUrl: rawImagePath.toString().startsWith('http')
          ? rawImagePath
          : '${ApiConstants.baseUrl}$rawImagePath',
      description: json['description'] ?? 'Tidak ada deskripsi gejala.',
      treatmentSteps: json['treatment_steps'] ?? 'Belum ada data penanganan.',
      preventionTips: json['prevention_tips'] ?? 'Belum ada data pencegahan.',
      detectedAt: json['detected_at'],
    );
  }
}
