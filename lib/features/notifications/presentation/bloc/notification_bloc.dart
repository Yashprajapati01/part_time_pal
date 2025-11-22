import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/features/notifications/domain/usecases/initialize_fcm_usecase.dart';
import 'package:part_time_pal_2/features/notifications/domain/usecases/save_fcm_token_usecase.dart';
import 'notification_event.dart';
import 'notification_state.dart';

@injectable
class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final InitializeFcmUseCase initializeFcmUseCase;
  final SaveFcmTokenUseCase saveFcmTokenUseCase;

  NotificationBloc(this.initializeFcmUseCase, this.saveFcmTokenUseCase)
    : super(NotificationInitial()) {
    on<InitializeFcmEvent>(_onInitializeFcm);
    on<SaveFcmTokenEvent>(_onSaveFcmToken);
    on<NotificationReceivedEvent>(_onNotificationReceived);
    on<NotificationClickedEvent>(_onNotificationClicked);
  }

  Future<void> _onInitializeFcm(
    InitializeFcmEvent event,
    Emitter<NotificationState> emit,
  ) async {
    print('🔔 [NotificationBloc] Initializing FCM...');
    emit(NotificationInitializing());

    final result = await initializeFcmUseCase();

    result.fold(
      (failure) {
        print(
          '❌ [NotificationBloc] FCM initialization failed: ${failure.message}',
        );
        emit(NotificationError(failure.message));
      },
      (_) {
        print('✅ [NotificationBloc] FCM initialized successfully');
        emit(NotificationReady());
      },
    );
  }

  Future<void> _onSaveFcmToken(
    SaveFcmTokenEvent event,
    Emitter<NotificationState> emit,
  ) async {
    print('🔔 [NotificationBloc] Saving FCM token for user: ${event.userId}');
    final result = await saveFcmTokenUseCase(event.userId);

    result.fold(
      (failure) {
        print(
          '❌ [NotificationBloc] Failed to save FCM token: ${failure.message}',
        );
        emit(NotificationError(failure.message));
      },
      (_) {
        print('✅ [NotificationBloc] FCM token saved successfully');
        emit(NotificationTokenSaved());
      },
    );
  }

  void _onNotificationReceived(
    NotificationReceivedEvent event,
    Emitter<NotificationState> emit,
  ) {
    final notification = event.message.notification;
    final data = event.message.data;

    if (notification != null) {
      emit(
        NotificationReceived(
          title: notification.title ?? '',
          body: notification.body ?? '',
          data: data,
        ),
      );
    }
  }

  void _onNotificationClicked(
    NotificationClickedEvent event,
    Emitter<NotificationState> emit,
  ) {
    // Navigation will be handled by NotificationRouter
    // This event is mainly for logging/analytics
  }
}
