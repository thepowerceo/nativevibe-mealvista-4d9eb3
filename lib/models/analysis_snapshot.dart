import 'package:flutter/foundation.dart';

@immutable
class AnalysisSnapshot {
  final String? id;
  final String? ownerUid;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String mealEntryId;
  final String? analysisVersion;
  final String? requestPrompt;
  final String? rawResponseText;
  final num? estimatedCalories;
  final String? portionSummary;
  final num? confidenceScore;
  final String status;
  final String? errorMessage;

  const AnalysisSnapshot({
    this.id,
    this.ownerUid,
    this.createdAt,
    this.updatedAt,
    required this.mealEntryId,
    this.analysisVersion,
    this.requestPrompt,
    this.rawResponseText,
    this.estimatedCalories,
    this.portionSummary,
    this.confidenceScore,
    required this.status,
    this.errorMessage,
  });

  factory AnalysisSnapshot.fromJson(Map<String, dynamic> json) {
    return AnalysisSnapshot(
      id: json['id'] as String?,
      ownerUid: json['owner_uid'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.tryParse(json['updated_at'] as String),
      mealEntryId: json['meal_entry_id'] as String,
      analysisVersion: json['analysis_version'] as String?,
      requestPrompt: json['request_prompt'] as String?,
      rawResponseText: json['raw_response_text'] as String?,
      estimatedCalories: json['estimated_calories'] as num?,
      portionSummary: json['portion_summary'] as String?,
      confidenceScore: json['confidence_score'] as num?,
      status: json['status'] as String,
      errorMessage: json['error_message'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_uid': ownerUid,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'meal_entry_id': mealEntryId,
      'analysis_version': analysisVersion,
      'request_prompt': requestPrompt,
      'raw_response_text': rawResponseText,
      'estimated_calories': estimatedCalories,
      'portion_summary': portionSummary,
      'confidence_score': confidenceScore,
      'status': status,
      'error_message': errorMessage,
    };
  }

  AnalysisSnapshot copyWith({
    String? id,
    String? ownerUid,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? mealEntryId,
    String? analysisVersion,
    String? requestPrompt,
    String? rawResponseText,
    num? estimatedCalories,
    String? portionSummary,
    num? confidenceScore,
    String? status,
    String? errorMessage,
  }) {
    return AnalysisSnapshot(
      id: id ?? this.id,
      ownerUid: ownerUid ?? this.ownerUid,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      mealEntryId: mealEntryId ?? this.mealEntryId,
      analysisVersion: analysisVersion ?? this.analysisVersion,
      requestPrompt: requestPrompt ?? this.requestPrompt,
      rawResponseText: rawResponseText ?? this.rawResponseText,
      estimatedCalories: estimatedCalories ?? this.estimatedCalories,
      portionSummary: portionSummary ?? this.portionSummary,
      confidenceScore: confidenceScore ?? this.confidenceScore,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnalysisSnapshot &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          ownerUid == other.ownerUid &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt &&
          mealEntryId == other.mealEntryId &&
          analysisVersion == other.analysisVersion &&
          requestPrompt == other.requestPrompt &&
          rawResponseText == other.rawResponseText &&
          estimatedCalories == other.estimatedCalories &&
          portionSummary == other.portionSummary &&
          confidenceScore == other.confidenceScore &&
          status == other.status &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode =>
      id.hashCode ^
      ownerUid.hashCode ^
      createdAt.hashCode ^
      updatedAt.hashCode ^
      mealEntryId.hashCode ^
      analysisVersion.hashCode ^
      requestPrompt.hashCode ^
      rawResponseText.hashCode ^
      estimatedCalories.hashCode ^
      portionSummary.hashCode ^
      confidenceScore.hashCode ^
      status.hashCode ^
      errorMessage.hashCode;
}