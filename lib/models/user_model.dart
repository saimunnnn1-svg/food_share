/// Represents a registered user (donor or receiver) in the FoodShare app.
class UserModel {
  /// Unique user ID (matches Firebase Auth UID).
  final String uid;

  /// Full display name of the user.
  final String name;

  /// Contact phone number for coordinating food pickup.
  final String phone;

  /// Email address of the user.
  final String email;

  /// User's last known latitude (nullable until location permission is granted).
  final double? lat;

  /// User's last known longitude (nullable until location permission is granted).
  final double? lng;

  /// Firebase Cloud Messaging token for push notifications (nullable).
  final String? fcmToken;

  /// Total number of food donations this user has received.
  final int receivedCount;

  /// Creates a [UserModel] instance with safe defaults for optional fields.
  const UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.email,
    this.lat,
    this.lng,
    this.fcmToken,
    this.receivedCount = 0,
  });

  /// Converts this [UserModel] into a Firestore-compatible Map.
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'phone': phone,
      'email': email,
      'lat': lat,
      'lng': lng,
      'fcmToken': fcmToken,
      'receivedCount': receivedCount,
    };
  }

  /// Creates a [UserModel] from a Map retrieved from Firestore.
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: (map['uid'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      lat: (map['lat'] as num?)?.toDouble(),
      lng: (map['lng'] as num?)?.toDouble(),
      fcmToken: map['fcmToken'] as String?,
      receivedCount: (map['receivedCount'] as num?)?.toInt() ?? 0,
    );
  }
}
