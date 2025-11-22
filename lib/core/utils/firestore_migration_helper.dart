import 'package:cloud_firestore/cloud_firestore.dart';

/// Helper class for one-time Firestore data migrations
class FirestoreMigrationHelper {
  final FirebaseFirestore _firestore;

  FirestoreMigrationHelper(this._firestore);

  /// Adds 'hirers' field to all talent documents that don't have it
  ///
  /// Call this once from your app to migrate existing data:
  /// ```dart
  /// await FirestoreMigrationHelper(FirebaseFirestore.instance)
  ///   .addHirersFieldToTalents();
  /// ```
  Future<void> addHirersFieldToTalents() async {
    try {
      final snapshot = await _firestore.collection('talents').get();

      int updated = 0;
      int skipped = 0;

      for (final doc in snapshot.docs) {
        final data = doc.data();

        if (!data.containsKey('hirers')) {
          await doc.reference.update({'hirers': []});
          updated++;
          print('✓ Updated talent ${doc.id}');
        } else {
          skipped++;
        }
      }

      print('Migration complete: $updated updated, $skipped skipped');
    } catch (e) {
      print('Migration error: $e');
      rethrow;
    }
  }
}
