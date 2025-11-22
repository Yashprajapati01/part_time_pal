import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/jobs/domain/repositories/job_repository.dart';
import 'package:part_time_pal_2/features/notifications/domain/usecases/send_apply_notification_usecase.dart';

@lazySingleton
class ApplyToJobUseCase {
  final JobRepository repository;
  final SendApplyNotificationUseCase sendApplyNotificationUseCase;

  ApplyToJobUseCase(this.repository, this.sendApplyNotificationUseCase);

  Future<Either<Failure, void>> call(String jobId, String userId) async {
    // Apply to job
    final result = await repository.applyToJob(jobId, userId);

    return result.fold((failure) => Left(failure), (_) async {
      // Get job details to send notification
      final jobResult = await repository.getJobById(jobId);

      // Send notification (don't fail the apply operation if notification fails)
      await jobResult.fold((failure) => Future.value(), (job) async {
        try {
          print(
            '📤 [ApplyJobUseCase] Sending apply notification to ${job.postedBy}',
          );
          final notifResult = await sendApplyNotificationUseCase(
            targetUserId: job.postedBy,
            senderId: userId,
            jobId: jobId,
            title: 'New Application',
            body: 'Someone applied to your ${job.title} position',
          );
          notifResult.fold(
            (failure) => print(
              '❌ [ApplyJobUseCase] Notification failed: ${failure.message}',
            ),
            (_) => print('✅ [ApplyJobUseCase] Notification sent successfully'),
          );
        } catch (e) {
          // Log error but don't fail the operation
          print('❌ [ApplyJobUseCase] Failed to send apply notification: $e');
        }
      });

      return const Right(null);
    });
  }
}
