class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final double? lat;
  final double? lng;
  final int receivedCount;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    this.lat,
    this.lng,
    this.receivedCount = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'lat': lat,
      'lng': lng,
      'receivedCount': receivedCount,
    };
  }

  Map<String, dynamic> toJson() => toMap();

  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    return UserModel(
      uid: documentId,
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      lat: (map['lat'] as num?)?.toDouble(),
      lng: (map['lng'] as num?)?.toDouble(),
      receivedCount: (map['receivedCount'] as num?)?.toInt() ?? 0,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json, {String? id}) {
    final docId = (id ?? json['uid'] ?? '').toString();
    return UserModel.fromMap(json, docId);
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    double? lat,
    double? lng,
    int? receivedCount,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      receivedCount: receivedCount ?? this.receivedCount,
    );
  }
}
