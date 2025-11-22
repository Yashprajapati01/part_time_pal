import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/exceptions.dart';
import 'package:part_time_pal_2/features/jobs/data/models/job_model.dart';

/// Abstract interface for job remote data operations.
///
/// Defines the contract for interacting with Firestore
/// for job-related CRUD operations.
abstract class JobRemoteDataSource {
  /// Creates a new job in Firestore.
  ///
  /// Returns the created [JobModel] with generated ID.
  /// Throws [ServerException] on Firestore errors.
  Future<JobModel> createJob(JobModel job);

  /// Updates an existing job in Firestore.
  ///
  /// Returns the updated [JobModel].
  /// Throws [ServerException] on Firestore errors.
  Future<JobModel> updateJob(JobModel job);

  /// Deletes a job from Firestore.
  ///
  /// Throws [ServerException] on Firestore errors.
  Future<void> deleteJob(String jobId);

  /// Adds a user to the job's applicants array.
  ///
  /// Uses FieldValue.arrayUnion for concurrency-safe updates.
  /// Throws [ServerException] on Firestore errors.
  Future<void> applyToJob(String jobId, String userId);

  /// Fetches all jobs with status "open" from Firestore.
  ///
  /// Returns a list of [JobModel].
  /// Throws [ServerException] on Firestore errors.
  Future<List<JobModel>> fetchAllOpenJobs();

  /// Fetches a single job by ID from Firestore.
  ///
  /// Returns the [JobModel].
  /// Throws [ServerException] if job not found or on Firestore errors.
  Future<JobModel> fetchJobById(String jobId);
}

/// Implementation of JobRemoteDataSource using Firestore.
@LazySingleton(as: JobRemoteDataSource)
class JobRemoteDataSourceImpl implements JobRemoteDataSource {
  final FirebaseFirestore firestore;

  JobRemoteDataSourceImpl(this.firestore);

  @override
  Future<JobModel> createJob(JobModel job) async {
    try {
      final docRef = await firestore.collection('jobs').add(job.toFirestore());
      return job.copyWith(id: docRef.id);
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to create job');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<JobModel> updateJob(JobModel job) async {
    try {
      await firestore.collection('jobs').doc(job.id).update(job.toFirestore());
      return job;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to update job');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> deleteJob(String jobId) async {
    try {
      await firestore.collection('jobs').doc(jobId).delete();
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to delete job');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> applyToJob(String jobId, String userId) async {
    try {
      await firestore.collection('jobs').doc(jobId).update({
        'applicants': FieldValue.arrayUnion([userId]),
        'updated_at': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to apply to job');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<List<JobModel>> fetchAllOpenJobs() async {
    try {
      final snapshot = await firestore
          .collection('jobs')
          .where('status', isEqualTo: 'open')
          .get();

      return snapshot.docs.map((doc) => JobModel.fromFirestore(doc)).toList();
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch jobs');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<JobModel> fetchJobById(String jobId) async {
    try {
      final doc = await firestore.collection('jobs').doc(jobId).get();

      if (!doc.exists) {
        throw ServerException('Job not found');
      }

      return JobModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch job');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
