enum MealType {
  breakfast,
  lunch,
  dinner,
  snack,
  meal, // Generic meal type for manual entries or when specific type is unknown
}

class MealEntry {
  final String id;
  final String ownerUid;
  final String profileId;
  final String mealName;
  final MealType mealType;
  final String imageUrl;
  final String imageStoragePath;
  final DateTime capturedAt;
  final String loggedDate;
  final double? estimatedCalories;
  final double? estimatedProteinG;
  final double? estimatedCarbsG;
  final double? estimatedFatG;
  final double? estimatedFiberG;
  final String? servingSizeText;
  final String? aiSummary;
  final double? aiConfidence;
  final String? aiModelSource;
  final List<Map<String, dynamic>> identifiedItems;
  final String? userNotes;
  final bool isFavorite;
  final String analysisStatus;
  final String? lastErrorMessage;

  MealEntry({
    required this.id,
    required this.ownerUid,
    required this.profileId,
    required this.mealName,
    required this.mealType,
    required this.imageUrl,
    required this.imageStoragePath,
    required this.capturedAt,
    required this.loggedDate,
    this.estimatedCalories,
    this.estimatedProteinG,
    this.estimatedCarbsG,
    this.estimatedFatG,
    this.estimatedFiberG,
    this.servingSizeText,
    this.aiSummary,
    this.aiConfidence,
    this.aiModelSource,
    this.identifiedItems = const [],
    this.userNotes,
    this.isFavorite = false,
    this.analysisStatus = 'completed',
    this.lastErrorMessage,
  });

  factory MealEntry.fromJson(Map<String, dynamic> json) {
    return MealEntry(
      id: json['id'] as String,
      ownerUid: json['owner_uid'] as String,
      profileId: json['profile_id'] as String,
      mealName: json['meal_name'] as String,
      mealType: MealType.values.firstWhere(
          (e) => e.toString().split('.').last == json['meal_type'],
          orElse: () => MealType.meal), // Default to generic meal type
      imageUrl: json['photo_url'] as String,
      imageStoragePath: json['photo_storage_path'] as String,
      capturedAt: DateTime.parse(json['captured_at'] as String),
      loggedDate: json['logged_date'] as String,
      estimatedCalories: (json['estimated_calories'] as num?)?.toDouble(),
      estimatedProteinG: (json['estimated_protein_g'] as num?)?.toDouble(),
      estimatedCarbsG: (json['estimated_carbs_g'] as num?)?.toDouble(),
      estimatedFatG: (json['estimated_fat_g'] as num?)?.toDouble(),
      estimatedFiberG: (json['estimated_fiber_g'] as num?)?.toDouble(),
      servingSizeText: json['serving_size_text'] as String?,
      aiSummary: json['ai_summary'] as String?,
      aiConfidence: (json['ai_confidence'] as num?)?.toDouble(),
      aiModelSource: json['ai_model_source'] as String?,
      identifiedItems: (json['identified_items'] as List<dynamic>?)
              ?.map((e) => e as Map<String, dynamic>)
              .toList() ??
          const [],
      userNotes: json['user_notes'] as String?,
      isFavorite: json['is_favorite'] as bool? ?? false,
      analysisStatus: json['analysis_status'] as String? ?? 'completed',
      lastErrorMessage: json['last_error_message'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_uid': ownerUid,
      'profile_id': profileId,
      'meal_name': mealName,
      'meal_type': mealType.toString().split('.').last,
      'photo_url': imageUrl,
      'photo_storage_path': imageStoragePath,
      'captured_at': capturedAt.toIso8601String(),
      'logged_date': loggedDate,
      'estimated_calories': estimatedCalories,
      'estimated_protein_g': estimatedProteinG,
      'estimated_carbs_g': estimatedCarbsG,
      'estimated_fat_g': estimatedFatG,
      'estimated_fiber_g': estimatedFiberG,
      'serving_size_text': servingSizeText,
      'ai_summary': aiSummary,
      'ai_confidence': aiConfidence,
      'ai_model_source': aiModelSource,
      'identified_items': identifiedItems,
      'user_notes': userNotes,
      'is_favorite': isFavorite,
      'analysis_status': analysisStatus,
      'last_error_message': lastErrorMessage,
    };
  }

  MealEntry copyWith({
    String? id,
    String? ownerUid,
    String? profileId,
    String? mealName,
    MealType? mealType,
    String? imageUrl,
    String? imageStoragePath,
    DateTime? capturedAt,
    String? loggedDate,
    double? estimatedCalories,
    double? estimatedProteinG,
    double? estimatedCarbsG,
    double? estimatedFatG,
    double? estimatedFiberG,
    String? servingSizeText,
    String? aiSummary,
    double? aiConfidence,
    String? aiModelSource,
    List<Map<String, dynamic>>? identifiedItems,
    String? userNotes,
    bool? isFavorite,
    String? analysisStatus,
    String? lastErrorMessage,
  }) {
    return MealEntry(
      id: id ?? this.id,
      ownerUid: ownerUid ?? this.ownerUid,
      profileId: profileId ?? this.profileId,
      mealName: mealName ?? this.mealName,
      mealType: mealType ?? this.mealType,
      imageUrl: imageUrl ?? this.imageUrl,
      imageStoragePath: imageStoragePath ?? this.imageStoragePath,
      capturedAt: capturedAt ?? this.capturedAt,
      loggedDate: loggedDate ?? this.loggedDate,
      estimatedCalories: estimatedCalories ?? this.estimatedCalories,
      estimatedProteinG: estimatedProteinG ?? this.estimatedProteinG,
      estimatedCarbsG: estimatedCarbsG ?? this.estimatedCarbsG,
      estimatedFatG: estimatedFatG ?? this.estimatedFatG,
      estimatedFiberG: estimatedFiberG ?? this.estimatedFiberG,
      servingSizeText: servingSizeText ?? this.servingSizeText,
      aiSummary: aiSummary ?? this.aiSummary,
      aiConfidence: aiConfidence ?? this.aiConfidence,
      aiModelSource: aiModelSource ?? this.aiModelSource,
      identifiedItems: identifiedItems ?? this.identifiedItems,
      userNotes: userNotes ?? this.userNotes,
      isFavorite: isFavorite ?? this.isFavorite,
      analysisStatus: analysisStatus ?? this.analysisStatus,
      lastErrorMessage: lastErrorMessage ?? this.lastErrorMessage,
    );
  }
}