import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:part_time_pal_2/features/dashboard/data/models/user_profile_model.dart';
import 'package:part_time_pal_2/features/dashboard/domain/entities/activity_tab.dart';
import 'package:part_time_pal_2/features/jobs/data/models/job_model.dart';

/// Remote data source for dashboard data from Firestore
class DashboardRemoteDataSource {
  final FirebaseFirestore _firestore;

  DashboardRemoteDataSource(this._firestore);

  /// Fetches user profile from Firestore
  Future<UserProfileModel> getUserProfile(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();

      if (!doc.exists) {
        throw Exception('User not found');
      }

      return UserProfileModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to fetch user profile: $e');
    }
  }

  /// Fetches suggested jobs based on user profile and location
  Future<List<JobModel>> getSuggestedJobs(String userId, int limit) async {
    final userProfile = await getUserProfile(userId);
    final userDoc = await _firestore.collection('users').doc(userId).get();
    final userData = userDoc.data();
    final location = userData?['location'] as Map<String, dynamic>?;

    final userLat = (location?['latitude'] as num?)?.toDouble();
    final userLng = (location?['longitude'] as num?)?.toDouble();

    // Query open jobs
    final query = _firestore
        .collection('jobs')
        .where('status', isEqualTo: 'open')
        .orderBy('created_at', descending: true)
        .limit(limit * 3); // Fetch more to filter by distance

    final snapshot = await query.get();
    final jobs = snapshot.docs
        .map((doc) => JobModel.fromFirestore(doc))
        .toList();

    // Filter by distance (50km radius) if location is available
    List<JobModel> nearbyJobs = jobs;
    if (userLat != null && userLng != null) {
      nearbyJobs = jobs.where((job) {
        final distance = _calculateDistance(
          userLat,
          userLng,
          job.location.latitude,
          job.location.longitude,
        );
        return distance <= 50;
      }).toList();
    }

    // Sort by role match
    nearbyJobs.sort((a, b) {
      final aMatches = userProfile.roles.contains(a.category);
      final bMatches = userProfile.roles.contains(b.category);
      if (aMatches && !bMatches) return -1;
      if (!aMatches && bMatches) return 1;
      return 0;
    });

    return nearbyJobs.take(limit).toList();
  }

  /// Fetches all open jobs
  Future<List<JobModel>> getAllJobs() async {
    final snapshot = await _firestore
        .collection('jobs')
        .where('status', isEqualTo: 'open')
        .orderBy('created_at', descending: true)
        .limit(50)
        .get();

    return snapshot.docs.map((doc) => JobModel.fromFirestore(doc)).toList();
  }

  /// Fetches ongoing jobs for a user
  Future<List<JobModel>> getOngoingJobs(String userId) async {
    final snapshot = await _firestore
        .collection('jobs')
        .where('hired_user_id', isEqualTo: userId)
        .where('status', isEqualTo: 'in_progress')
        .orderBy('updated_at', descending: true)
        .get();

    return snapshot.docs.map((doc) => JobModel.fromFirestore(doc)).toList();
  }

  /// Fetches jobs the user has applied to
  Future<List<JobModel>> getAppliedJobs(String userId) async {
    final snapshot = await _firestore
        .collection('jobs')
        .where('applicants', arrayContains: userId)
        .orderBy('created_at', descending: true)
        .get();

    return snapshot.docs.map((doc) => JobModel.fromFirestore(doc)).toList();
  }

  /// Fetches saved jobs for a user
  Future<List<JobModel>> getSavedJobs(String userId) async {
    final userDoc = await _firestore.collection('users').doc(userId).get();

    final savedJobIds = List<String>.from(
      (userDoc.data()?['saved_jobs'] as List?) ?? [],
    );

    if (savedJobIds.isEmpty) return [];

    final jobs = <JobModel>[];
    for (final jobId in savedJobIds) {
      final jobDoc = await _firestore.collection('jobs').doc(jobId).get();

      if (jobDoc.exists) {
        jobs.add(JobModel.fromFirestore(jobDoc));
      }
    }

    return jobs;
  }

  /// Fetches jobs by category and activity type
  Future<List<JobModel>> getJobsByCategory(
    String userId,
    String category,
    ActivityTab activityType,
  ) async {
    List<JobModel> jobs;

    switch (activityType) {
      case ActivityTab.allJobs:
        jobs = await getAllJobs();
        break;
      case ActivityTab.ongoing:
        jobs = await getOngoingJobs(userId);
        break;
      case ActivityTab.applied:
        jobs = await getAppliedJobs(userId);
        break;
      case ActivityTab.saved:
        jobs = await getSavedJobs(userId);
        break;
    }

    // Filter by category if not "All"
    if (category != 'All') {
      jobs = jobs.where((job) => job.category == category).toList();
    }

    return jobs;
  }

  /// Verifies user PIN
  Future<bool> verifyPin(String userId, String pin) async {
    final userDoc = await _firestore.collection('users').doc(userId).get();
    final preferences = userDoc.data()?['preferences'] as Map<String, dynamic>?;
    final storedPin = preferences?['pin'] as String?;

    return storedPin == pin;
  }

  /// Toggles earnings visibility preference
  Future<void> toggleEarningsVisibility(String userId, bool hide) async {
    await _firestore.collection('users').doc(userId).update({
      'preferences.hide_earnings': hide,
    });
  }

  /// Toggles save status for a job
  Future<void> toggleSaveJob(String userId, String jobId) async {
    final userDoc = await _firestore.collection('users').doc(userId).get();
    final savedJobIds = List<String>.from(
      (userDoc.data()?['saved_jobs'] as List?) ?? [],
    );

    if (savedJobIds.contains(jobId)) {
      savedJobIds.remove(jobId);
    } else {
      savedJobIds.add(jobId);
    }

    await _firestore.collection('users').doc(userId).update({
      'saved_jobs': savedJobIds,
    });
  }

  /// Gets unread notification count
  Future<int> getUnreadNotificationCount(String userId) async {
    final snapshot = await _firestore
        .collection('notifications')
        .where('user_id', isEqualTo: userId)
        .where('read', isEqualTo: false)
        .count()
        .get();

    return snapshot.count ?? 0;
  }

  /// Calculates distance between two coordinates in kilometers using Haversine formula
  double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadius = 6371; // Earth's radius in kilometers

    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);

    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * math.pi / 180;
  }
}
