/// Represents a shared food post created by a donor in FoodShare.
class FoodPostModel {
  /// Unique ID of the food post document.
  final String postId;

  /// User ID of the donor who created this post.
  final String donorId;

  /// Display name of the donor.
  final String donorName;

  /// Short title describing the food item (e.g., "Homemade Vegetable Biryani").
  final String title;

  /// Human-readable quantity (e.g., "3 plates", "2 boxes").
  final String quantity;

  /// Date and time when the food is no longer safe to eat.
  final DateTime expiryTime;

  /// Latitude of the pickup location.
  final double lat;

  /// Longitude of the pickup location.
  final double lng;

  /// Current post status (e.g., "available", "reserved", "completed", "expired").
  final String status;

  /// List of user IDs who have already been notified about this post.
  final List<String> notifiedUserIds;

  /// Number of notification batches sent to nearby neighbours so far.
  final int batchCount;

  /// Timestamp of the most recent notification batch, or null if none sent yet.
  final DateTime? lastBatchSentAt;

  /// Date and time when this food post was created.
  final DateTime createdAt;

  /// Creates a [FoodPostModel] instance with sensible defaults.
  const FoodPostModel({
    required this.postId,
    required this.donorId,
    required this.donorName,
    required this.title,
    required this.quantity,
    required this.expiryTime,
    required this.lat,
    required this.lng,
    this.status = 'available',
    this.notifiedUserIds = const [],
    this.batchCount = 0,
    this.lastBatchSentAt,
    required this.createdAt,
  });

  /// Converts this [FoodPostModel] into a Firestore-compatible Map.
  ///
  /// Uses ISO-8601 strings for [DateTime] values because `cloud_firestore`
  /// is not configured yet.
  Map<String, dynamic> toMap() {
    return {
      'postId': postId,
      'donorId': donorId,
      'donorName': donorName,
      'title': title,
      'quantity': quantity,
      'expiryTime': expiryTime.toIso8601String(),
      'lat': lat,
      'lng': lng,
      'status': status,
      'notifiedUserIds': notifiedUserIds,
      'batchCount': batchCount,
      'lastBatchSentAt': lastBatchSentAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Creates a [FoodPostModel] from a Map retrieved from Firestore.
  factory FoodPostModel.fromMap(Map<String, dynamic> map) {
    return FoodPostModel(
      postId: (map['postId'] as String?) ?? '',
      donorId: (map['donorId'] as String?) ?? '',
      donorName: (map['donorName'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      quantity: (map['quantity'] as String?) ?? '',
      expiryTime: _parseNullableDateTime(map['expiryTime']) ?? DateTime.now(),
      lat: (map['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (map['lng'] as num?)?.toDouble() ?? 0.0,
      status: (map['status'] as String?) ?? 'available',
      notifiedUserIds: _parseStringList(map['notifiedUserIds']),
      batchCount: (map['batchCount'] as num?)?.toInt() ?? 0,
      lastBatchSentAt: _parseNullableDateTime(map['lastBatchSentAt']),
      createdAt: _parseNullableDateTime(map['createdAt']) ?? DateTime.now(),
    );
  }

  /// Safely converts a dynamic list into a `List<String>`.
  static List<String> _parseStringList(dynamic value) {
    if (value is List) {
      return value.map((item) => item.toString()).toList();
    }
    return const [];
  }

  /// Safely parses a [DateTime] from a [DateTime], ISO-8601 [String], or epoch [int].
  static DateTime? _parseNullableDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }
}
