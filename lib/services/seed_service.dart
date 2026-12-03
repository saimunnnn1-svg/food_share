import 'package:cloud_firestore/cloud_firestore.dart';

/// Seeds 20 dummy neighbor user documents into Cloud Firestore for testing.
class SeedService {
  final FirebaseFirestore _firestore;

  SeedService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  static const List<String> _dummyNames = [
    'Tanvir Ahmed',
    'Nusrat Jahan',
    'Rakib Hasan',
    'Mim Akter',
    'Fahim Chowdhury',
    'Sadia Islam',
    'Mahmudul Haque',
    'Tanjina Karim',
    'Shakil Mahmud',
    'Farhana Yasmin',
    'Arifur Rahman',
    'Lamia Tabassum',
    'Nayeem Islam',
    'Ruma Begum',
    'Sajib Das',
    'Puja Roy',
    'Mehedi Hasan',
    'Tasnim Ara',
    'Rashedul Karim',
    'Jannatul Ferdous',
  ];

  /// Creates or updates dummy_user_01 through dummy_user_20
  /// around [baseLat] and [baseLng] in a single Firestore batch write.
  Future<void> seedDummyUsers({
    required double baseLat,
    required double baseLng,
  }) async {
    // Validate coordinates before writing to Firestore.
    if (baseLat < -90 || baseLat > 90) {
      throw ArgumentError('Invalid latitude value.');
    }

    if (baseLng < -180 || baseLng > 180) {
      throw ArgumentError('Invalid longitude value.');
    }

    try {
      final WriteBatch batch = _firestore.batch();

      final CollectionReference<Map<String, dynamic>> usersRef = _firestore
          .collection('users');

      for (int i = 0; i < _dummyNames.length; i++) {
        final String indexNum = (i + 1).toString().padLeft(2, '0');
        final String docId = 'dummy_user_$indexNum';

        // Generate nearby and slightly farther coordinates.
        final double latOffset = ((i % 5) - 2) * 0.0035 + (i * 0.0004);

        final double lngOffset =
            (((i ~/ 5) % 4) - 1.5) * 0.0040 + ((i % 3) * 0.0005);

        final double lat = double.parse(
          (baseLat + latOffset).toStringAsFixed(6),
        );

        final double lng = double.parse(
          (baseLng + lngOffset).toStringAsFixed(6),
        );

        batch.set(usersRef.doc(docId), <String, dynamic>{
          'uid': docId,
          'name': _dummyNames[i],
          'email': 'dummy$indexNum@foodshare.local',
          'phone': '017000000$indexNum',
          'lat': lat,
          'lng': lng,
          'isDummy': true,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      await batch.commit();
    } on FirebaseException catch (e) {
      throw Exception(e.message ?? 'Failed to seed dummy users in Firestore.');
    } catch (e) {
      throw Exception(
        'Unable to seed dummy users right now. Please try again.',
      );
    }
  }
}
