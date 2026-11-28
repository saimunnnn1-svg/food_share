/// Represents a neighbour's request to receive a shared food post.
class FoodRequestModel {
  /// Unique ID of this food request.
  final String requestId;

  /// User ID of the neighbour requesting the food.
  final String userId;

  /// Display name of the requesting user.
  final String userName;

  /// Distance in kilometres between the donor and the requesting neighbour.
  final double distanceKm;

  /// Number of donations this user has previously received (helps fair selection).
  final int receivedCount;

  /// Date and time when the request was accepted or recorded.
  final DateTime acceptedAt;

  /// Current status of the request (e.g., "pending", "accepted", "completed").
  final String status;

  /// Creates a [FoodRequestModel] instance with sensible defaults.
  const FoodRequestModel({
    required this.requestId,
    required this.userId,
    required this.userName,
    required this.distanceKm,
    this.receivedCount = 0,
    required this.acceptedAt,
    this.status = 'pending',
  });

  /// Converts this [FoodRequestModel] into a Firestore-compatible Map.
  ///
  /// Uses ISO-8601 strings for [DateTime] values because `cloud_firestore`
  /// is not configured yet.
  Map<String, dynamic> toMap() {
    return {
      'requestId': requestId,
      'userId': userId,
      'userName': userName,
      'distanceKm': distanceKm,
      'receivedCount': receivedCount,
      'acceptedAt': acceptedAt.toIso8601String(),
      'status': status,
    };
  }

  /// Creates a [FoodRequestModel] from a Map retrieved from Firestore.
  factory FoodRequestModel.fromMap(Map<String, dynamic> map) {
    return FoodRequestModel(
      requestId: (map['requestId'] as String?) ?? '',
      userId: (map['userId'] as String?) ?? '',
      userName: (map['userName'] as String?) ?? '',
      distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 0.0,
      receivedCount: (map['receivedCount'] as num?)?.toInt() ?? 0,
      acceptedAt: _parseDateTime(map['acceptedAt']),
      status: (map['status'] as String?) ?? 'pending',
    );
  }

  /// Safely parses a [DateTime] from a [DateTime], ISO-8601 [String], or epoch [int].
  static DateTime _parseDateTime(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    return DateTime.now();
  }
}
