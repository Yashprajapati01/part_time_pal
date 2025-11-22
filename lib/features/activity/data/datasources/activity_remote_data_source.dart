import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/exceptions.dart';
import 'package:part_time_pal_2/features/activity/data/models/applicant_activity_model.dart';
import 'package:part_time_pal_2/features/activity/data/models/applied_job_activity_model.dart';
import 'package:part_time_pal_2/features/activity/data/models/hirer_activity_model.dart';
import 'package:part_time_pal_2/features/activity/data/models/my_hire_activity_model.dart';
import 'package:part_time_pal_2/features/jobs/data/models/job_model.dart';
import 'package:part_time_pal_2/features/talent/data/models/talent_model.dart';

/// Remote data source for activity-related Firestore operations.
///
/// Handles all Firestore queries for the Activity Center module,
/// including fetching applied jobs, hirers, applicants, and hired talents.
@lazySingleton
class ActivityRemoteDataSource {
  final FirebaseFirestore firestore;

  ActivityRemoteDataSource(this.firestore);

  /// Fetches user details from the users collection.
  ///
  /// Returns a map containing user information including name.
  /// Throws [ServerException] if user not found or on Firestore errors.
  Future<Map<String, dynamic>> fetchUserDetails(String userId) async {
    try {
      final doc = await firestore.collection('users').doc(userId).get();

      if (!doc.exists) {
        throw ServerException('User not found: $userId');
      }

      return doc.data() ?? {};
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch user details');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(e.toString());
    }
  }

  /// Fetches all jobs where the user is in the applicants array.
  ///
  /// Query: jobs.where("applicants", arrayContains: userId)
  /// Returns a list of [AppliedJobActivityModel].
  /// Throws [ServerException] on Firestore errors.
  Future<List<AppliedJobActivityModel>> fetchAppliedJobs(String userId) async {
    try {
      final querySnapshot = await firestore
          .collection('jobs')
          .where('applicants', arrayContains: userId)
          .get();

      final activities = <AppliedJobActivityModel>[];

      for (final doc in querySnapshot.docs) {
        final jobModel = JobModel.fromFirestore(doc);
        
        // Fetch poster's name
        try {
          final userDetails = await fetchUserDetails(jobModel.postedBy);
          final posterName = userDetails['name'] as String? ?? 
              (userDetails['email'] as String? ?? 'Unknown User').split('@')[0];
          
          final activity = AppliedJobActivityModel.fromJobEntity(
            jobModel,
            userId,
            posterName,
          );
          activities.add(activity);
        } catch (e) {
          // If user details fetch fails, use fallback name
          final activity = AppliedJobActivityModel.fromJobEntity(
            jobModel,
            userId,
            'Unknown User',
          );
          activities.add(activity);
        }
      }

      return activities;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch applied jobs');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(e.toString());
    }
  }

  /// Fetches all talents owned by the user where other users are in the hirers array.
  ///
  /// Query: talents.where("user_id", isEqualTo: userId)
  /// Then filters for talents where hirers array is not empty and doesn't only contain the owner.
  /// Returns a list of [HirerActivityModel].
  /// Throws [ServerException] on Firestore errors.
  Future<List<HirerActivityModel>> fetchHirers(String userId) async {
    try {
      // Query for talents owned by the user
      final querySnapshot = await firestore
          .collection('talents')
          .where('user_id', isEqualTo: userId)
          .get();

      final activities = <HirerActivityModel>[];

      for (final doc in querySnapshot.docs) {
        final talentModel = TalentModel.fromFirestore(doc);

        // Filter for talents that have hirers (excluding the owner if present)
        final hirers = talentModel.hirers.where((id) => id != userId).toList();

        if (hirers.isNotEmpty) {
          // Create an activity for each hirer
          for (final hirerUserId in hirers) {
            try {
              final userDetails = await fetchUserDetails(hirerUserId);
              final hirerName =
                  userDetails['name'] as String? ?? 'Unknown User';

              final activity = HirerActivityModel.fromTalentEntity(
                talentModel,
                hirerUserId,
                hirerName,
              );
              activities.add(activity);
            } catch (e) {
              // Skip this hirer if user details fetch fails
              continue;
            }
          }
        }
      }

      return activities;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch hirers');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(e.toString());
    }
  }

  /// Fetches all jobs posted by the user along with their applicants.
  ///
  /// Query: jobs.where("posted_by", isEqualTo: userId)
  /// Returns a list of [ApplicantActivityModel].
  /// Throws [ServerException] on Firestore errors.
  Future<List<ApplicantActivityModel>> fetchApplicants(String userId) async {
    try {
      final querySnapshot = await firestore
          .collection('jobs')
          .where('posted_by', isEqualTo: userId)
          .get();

      final activities = <ApplicantActivityModel>[];

      for (final doc in querySnapshot.docs) {
        final jobModel = JobModel.fromFirestore(doc);

        // Fetch applicant details for each applicant
        final applicantInfoList = <ApplicantInfoModel>[];

        for (final applicantUserId in jobModel.applicants) {
          try {
            final userDetails = await fetchUserDetails(applicantUserId);
            final applicantName =
                userDetails['name'] as String? ?? 'Unknown User';

            final applicantInfo = ApplicantInfoModel(
              userId: applicantUserId,
              name: applicantName,
              appliedAt: jobModel.createdAt, // Using job creation as fallback
            );
            applicantInfoList.add(applicantInfo);
          } catch (e) {
            // Skip this applicant if user details fetch fails
            continue;
          }
        }

        final activity = ApplicantActivityModel.fromJobEntity(
          jobModel,
          applicantInfoList,
        );
        activities.add(activity);
      }

      return activities;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch applicants');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(e.toString());
    }
  }

  /// Fetches all talents where the user is in the hirers array.
  ///
  /// Query: talents.where("hirers", arrayContains: userId)
  /// Returns a list of [MyHireActivityModel].
  /// Throws [ServerException] on Firestore errors.
  Future<List<MyHireActivityModel>> fetchMyHires(String userId) async {
    try {
      final querySnapshot = await firestore
          .collection('talents')
          .where('hirers', arrayContains: userId)
          .get();

      final activities = <MyHireActivityModel>[];

      for (final doc in querySnapshot.docs) {
        final talentModel = TalentModel.fromFirestore(doc);

        try {
          final userDetails = await fetchUserDetails(talentModel.userId);
          final providerName = userDetails['name'] as String? ?? 'Unknown User';

          final activity = MyHireActivityModel.fromTalentEntity(
            talentModel,
            userId,
            providerName,
          );
          activities.add(activity);
        } catch (e) {
          // Skip this talent if user details fetch fails
          continue;
        }
      }

      return activities;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch my hires');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(e.toString());
    }
  }
}
