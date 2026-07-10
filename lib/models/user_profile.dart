/// Represents a user's profile information and daily calorie goal.
class UserProfile {
  final String id;
  final String email;
  String? displayName;
  int dailyCalorieGoal;

  /// Constructs a [UserProfile].
  UserProfile({
    required this.id,
    required this.email,
    this.displayName,
    this.dailyCalorieGoal = 2000,
  });

  /// Creates a [UserProfile] from a JSON map.
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String?,
      dailyCalorieGoal: json['dailyCalorieGoal'] as int? ?? 2000,
    );
  }

  /// Converts this [UserProfile] to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'dailyCalorieGoal': dailyCalorieGoal,
    };
  }

  /// Creates a copy of this [UserProfile] with updated values.
  UserProfile copyWith({
    String? id,
    String? email,
    String? displayName,
    int? dailyCalorieGoal,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      dailyCalorieGoal: dailyCalorieGoal ?? this.dailyCalorieGoal,
    );
  }
}