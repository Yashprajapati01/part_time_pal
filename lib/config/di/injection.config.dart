// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:firebase_messaging/firebase_messaging.dart' as _i892;
import 'package:firebase_storage/firebase_storage.dart' as _i457;
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as _i163;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:http/http.dart' as _i519;
import 'package:injectable/injectable.dart' as _i526;
import 'package:local_auth/local_auth.dart' as _i152;
import 'package:part_time_pal_2/core/di/core_module.dart' as _i145;
import 'package:part_time_pal_2/core/services/biometric_auth_service.dart'
    as _i45;
import 'package:part_time_pal_2/core/services/secure_storage_service.dart'
    as _i442;
import 'package:part_time_pal_2/features/activity/data/datasources/activity_remote_data_source.dart'
    as _i858;
import 'package:part_time_pal_2/features/activity/data/repositories/activity_repository_impl.dart'
    as _i775;
import 'package:part_time_pal_2/features/activity/domain/repositories/activity_repository.dart'
    as _i621;
import 'package:part_time_pal_2/features/activity/domain/usecases/get_applicants_usecase.dart'
    as _i643;
import 'package:part_time_pal_2/features/activity/domain/usecases/get_applied_jobs_usecase.dart'
    as _i239;
import 'package:part_time_pal_2/features/activity/domain/usecases/get_hirers_usecase.dart'
    as _i75;
import 'package:part_time_pal_2/features/activity/domain/usecases/get_my_hires_usecase.dart'
    as _i634;
import 'package:part_time_pal_2/features/activity/presentation/bloc/activity_bloc.dart'
    as _i895;
import 'package:part_time_pal_2/features/auth/data/datasources/auth_remote_data_source.dart'
    as _i615;
import 'package:part_time_pal_2/features/auth/data/repositories/auth_repository_impl.dart'
    as _i599;
import 'package:part_time_pal_2/features/auth/domain/repositories/auth_repository.dart'
    as _i959;
import 'package:part_time_pal_2/features/auth/domain/usecases/listen_auth_state_usecase.dart'
    as _i490;
import 'package:part_time_pal_2/features/auth/domain/usecases/send_password_reset_usecase.dart'
    as _i627;
import 'package:part_time_pal_2/features/auth/domain/usecases/sign_in_usecase.dart'
    as _i242;
import 'package:part_time_pal_2/features/auth/domain/usecases/sign_out_usecase.dart'
    as _i210;
import 'package:part_time_pal_2/features/auth/domain/usecases/sign_up_usecase.dart'
    as _i953;
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_bloc.dart'
    as _i8;
import 'package:part_time_pal_2/features/chat/data/datasources/chat_remote_data_source.dart'
    as _i812;
import 'package:part_time_pal_2/features/chat/data/repositories/chat_repository_impl.dart'
    as _i547;
import 'package:part_time_pal_2/features/chat/domain/repositories/chat_repository.dart'
    as _i879;
import 'package:part_time_pal_2/features/chat/domain/usecases/create_or_get_chat_usecase.dart'
    as _i1054;
import 'package:part_time_pal_2/features/chat/domain/usecases/get_messages_usecase.dart'
    as _i745;
import 'package:part_time_pal_2/features/chat/domain/usecases/get_user_chats_usecase.dart'
    as _i817;
import 'package:part_time_pal_2/features/chat/domain/usecases/send_message_usecase.dart'
    as _i925;
import 'package:part_time_pal_2/features/chat/presentation/bloc/chat_bloc.dart'
    as _i84;
import 'package:part_time_pal_2/features/dashboard/data/datasources/dashboard_remote_datasource.dart'
    as _i140;
import 'package:part_time_pal_2/features/dashboard/di/dashboard_module.dart'
    as _i404;
import 'package:part_time_pal_2/features/dashboard/domain/repositories/dashboard_repository.dart'
    as _i577;
import 'package:part_time_pal_2/features/dashboard/domain/usecases/get_dashboard_data_usecase.dart'
    as _i666;
import 'package:part_time_pal_2/features/dashboard/domain/usecases/save_job_usecase.dart'
    as _i964;
import 'package:part_time_pal_2/features/dashboard/domain/usecases/toggle_earnings_visibility_usecase.dart'
    as _i281;
import 'package:part_time_pal_2/features/dashboard/domain/usecases/verify_pin_usecase.dart'
    as _i474;
import 'package:part_time_pal_2/features/dashboard/presentation/cubit/dashboard_cubit.dart'
    as _i665;
import 'package:part_time_pal_2/features/jobs/data/datasources/job_remote_data_source.dart'
    as _i980;
import 'package:part_time_pal_2/features/jobs/data/repositories/job_repository_impl.dart'
    as _i448;
import 'package:part_time_pal_2/features/jobs/domain/repositories/job_repository.dart'
    as _i1027;
import 'package:part_time_pal_2/features/jobs/domain/usecases/add_job_usecase.dart'
    as _i1072;
import 'package:part_time_pal_2/features/jobs/domain/usecases/apply_to_job_usecase.dart'
    as _i877;
import 'package:part_time_pal_2/features/jobs/domain/usecases/delete_job_usecase.dart'
    as _i535;
import 'package:part_time_pal_2/features/jobs/domain/usecases/get_job_by_id_usecase.dart'
    as _i343;
import 'package:part_time_pal_2/features/jobs/domain/usecases/get_nearby_jobs_usecase.dart'
    as _i379;
import 'package:part_time_pal_2/features/jobs/domain/usecases/update_job_usecase.dart'
    as _i261;
import 'package:part_time_pal_2/features/jobs/presentation/bloc/job_bloc.dart'
    as _i758;
import 'package:part_time_pal_2/features/location/data/datasources/location_remote_data_source.dart'
    as _i727;
import 'package:part_time_pal_2/features/location/data/datasources/location_service.dart'
    as _i1053;
import 'package:part_time_pal_2/features/location/data/repositories/location_repository_impl.dart'
    as _i209;
import 'package:part_time_pal_2/features/location/domain/repositories/location_repository.dart'
    as _i957;
import 'package:part_time_pal_2/features/location/domain/usecases/get_current_location_usecase.dart'
    as _i721;
import 'package:part_time_pal_2/features/location/domain/usecases/get_user_location_usecase.dart'
    as _i622;
import 'package:part_time_pal_2/features/location/domain/usecases/save_user_location_usecase.dart'
    as _i1046;
import 'package:part_time_pal_2/features/location/presentation/bloc/location_bloc.dart'
    as _i352;
import 'package:part_time_pal_2/features/notifications/data/datasources/notification_api_service.dart'
    as _i1011;
import 'package:part_time_pal_2/features/notifications/data/repositories/notification_repository_impl.dart'
    as _i176;
import 'package:part_time_pal_2/features/notifications/data/services/fcm_service.dart'
    as _i775;
import 'package:part_time_pal_2/features/notifications/di/notification_module.dart'
    as _i872;
import 'package:part_time_pal_2/features/notifications/domain/repositories/notification_repository.dart'
    as _i661;
import 'package:part_time_pal_2/features/notifications/domain/usecases/initialize_fcm_usecase.dart'
    as _i180;
import 'package:part_time_pal_2/features/notifications/domain/usecases/save_fcm_token_usecase.dart'
    as _i563;
import 'package:part_time_pal_2/features/notifications/domain/usecases/send_apply_notification_usecase.dart'
    as _i145;
import 'package:part_time_pal_2/features/notifications/domain/usecases/send_chat_notification_usecase.dart'
    as _i653;
import 'package:part_time_pal_2/features/notifications/domain/usecases/send_hire_notification_usecase.dart'
    as _i219;
import 'package:part_time_pal_2/features/notifications/presentation/bloc/notification_bloc.dart'
    as _i983;
import 'package:part_time_pal_2/features/profile/data/datasources/profile_remote_data_source.dart'
    as _i664;
import 'package:part_time_pal_2/features/profile/data/repositories/profile_repository_impl.dart'
    as _i86;
import 'package:part_time_pal_2/features/profile/domain/repositories/profile_repository.dart'
    as _i363;
import 'package:part_time_pal_2/features/profile/domain/usecases/get_profile_usecase.dart'
    as _i849;
import 'package:part_time_pal_2/features/profile/domain/usecases/toggle_role_usecase.dart'
    as _i139;
import 'package:part_time_pal_2/features/profile/domain/usecases/update_profile_usecase.dart'
    as _i388;
import 'package:part_time_pal_2/features/profile/domain/usecases/upload_portfolio_image_usecase.dart'
    as _i448;
import 'package:part_time_pal_2/features/profile/presentation/bloc/profile_bloc.dart'
    as _i734;
import 'package:part_time_pal_2/features/talent/data/datasources/talent_remote_data_source.dart'
    as _i488;
import 'package:part_time_pal_2/features/talent/data/repositories/talent_repository_impl.dart'
    as _i902;
import 'package:part_time_pal_2/features/talent/domain/repositories/talent_repository.dart'
    as _i370;
import 'package:part_time_pal_2/features/talent/domain/usecases/add_talent_usecase.dart'
    as _i504;
import 'package:part_time_pal_2/features/talent/domain/usecases/delete_talent_usecase.dart'
    as _i349;
import 'package:part_time_pal_2/features/talent/domain/usecases/get_nearby_talents_usecase.dart'
    as _i293;
import 'package:part_time_pal_2/features/talent/domain/usecases/get_talent_by_id_usecase.dart'
    as _i354;
import 'package:part_time_pal_2/features/talent/domain/usecases/get_user_talents_usecase.dart'
    as _i611;
import 'package:part_time_pal_2/features/talent/domain/usecases/hire_talent_usecase.dart'
    as _i5;
import 'package:part_time_pal_2/features/talent/domain/usecases/toggle_talent_status_usecase.dart'
    as _i36;
import 'package:part_time_pal_2/features/talent/domain/usecases/update_talent_usecase.dart'
    as _i171;
import 'package:part_time_pal_2/features/talent/presentation/bloc/talent_bloc.dart'
    as _i365;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final coreModule = _$CoreModule();
    final notificationModule = _$NotificationModule();
    final dashboardModule = _$DashboardModule();
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => coreModule.provideSecureStorage(),
    );
    gh.lazySingleton<_i152.LocalAuthentication>(
      () => coreModule.provideLocalAuthentication(),
    );
    gh.lazySingleton<_i59.FirebaseAuth>(() => notificationModule.firebaseAuth);
    gh.lazySingleton<_i974.FirebaseFirestore>(
      () => notificationModule.firestore,
    );
    gh.lazySingleton<_i892.FirebaseMessaging>(
      () => notificationModule.firebaseMessaging,
    );
    gh.lazySingleton<_i457.FirebaseStorage>(
      () => notificationModule.firebaseStorage,
    );
    gh.lazySingleton<_i519.Client>(() => notificationModule.httpClient);
    gh.lazySingleton<_i163.FlutterLocalNotificationsPlugin>(
      () => notificationModule.localNotifications,
    );
    gh.lazySingleton<_i980.JobRemoteDataSource>(
      () => _i980.JobRemoteDataSourceImpl(gh<_i974.FirebaseFirestore>()),
    );
    gh.lazySingleton<_i858.ActivityRemoteDataSource>(
      () => _i858.ActivityRemoteDataSource(gh<_i974.FirebaseFirestore>()),
    );
    gh.lazySingleton<_i140.DashboardRemoteDataSource>(
      () => dashboardModule.dashboardRemoteDataSource(
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i812.ChatRemoteDataSource>(
      () => _i812.ChatRemoteDataSourceImpl(gh<_i974.FirebaseFirestore>()),
    );
    gh.lazySingleton<_i488.TalentRemoteDataSource>(
      () => _i488.TalentRemoteDataSourceImpl(gh<_i974.FirebaseFirestore>()),
    );
    gh.lazySingleton<_i775.FcmService>(
      () => _i775.FcmService(
        gh<_i892.FirebaseMessaging>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i163.FlutterLocalNotificationsPlugin>(),
      ),
    );
    gh.lazySingleton<_i370.TalentRepository>(
      () => _i902.TalentRepositoryImpl(gh<_i488.TalentRemoteDataSource>()),
    );
    gh.lazySingleton<_i45.BiometricAuthService>(
      () => _i45.BiometricAuthService(gh<_i152.LocalAuthentication>()),
    );
    gh.lazySingleton<_i621.ActivityRepository>(
      () => _i775.ActivityRepositoryImpl(gh<_i858.ActivityRemoteDataSource>()),
    );
    gh.lazySingleton<_i1053.LocationService>(
      () => _i1053.LocationServiceImpl(),
    );
    gh.lazySingleton<_i879.ChatRepository>(
      () => _i547.ChatRepositoryImpl(gh<_i812.ChatRemoteDataSource>()),
    );
    gh.lazySingleton<_i727.LocationRemoteDataSource>(
      () => _i727.LocationRemoteDataSourceImpl(gh<_i974.FirebaseFirestore>()),
    );
    gh.lazySingleton<_i577.DashboardRepository>(
      () => dashboardModule.dashboardRepository(
        gh<_i140.DashboardRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i1011.NotificationApiService>(
      () => _i1011.NotificationApiService(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i1054.CreateOrGetChatUseCase>(
      () => _i1054.CreateOrGetChatUseCase(gh<_i879.ChatRepository>()),
    );
    gh.lazySingleton<_i745.GetMessagesUseCase>(
      () => _i745.GetMessagesUseCase(gh<_i879.ChatRepository>()),
    );
    gh.lazySingleton<_i817.GetUserChatsUseCase>(
      () => _i817.GetUserChatsUseCase(gh<_i879.ChatRepository>()),
    );
    gh.lazySingleton<_i442.SecureStorageService>(
      () => _i442.SecureStorageService(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i504.AddTalentUseCase>(
      () => _i504.AddTalentUseCase(gh<_i370.TalentRepository>()),
    );
    gh.lazySingleton<_i349.DeleteTalentUseCase>(
      () => _i349.DeleteTalentUseCase(gh<_i370.TalentRepository>()),
    );
    gh.lazySingleton<_i293.GetNearbyTalentsUseCase>(
      () => _i293.GetNearbyTalentsUseCase(gh<_i370.TalentRepository>()),
    );
    gh.lazySingleton<_i354.GetTalentByIdUseCase>(
      () => _i354.GetTalentByIdUseCase(gh<_i370.TalentRepository>()),
    );
    gh.lazySingleton<_i611.GetUserTalentsUseCase>(
      () => _i611.GetUserTalentsUseCase(gh<_i370.TalentRepository>()),
    );
    gh.lazySingleton<_i36.ToggleTalentStatusUseCase>(
      () => _i36.ToggleTalentStatusUseCase(gh<_i370.TalentRepository>()),
    );
    gh.lazySingleton<_i171.UpdateTalentUseCase>(
      () => _i171.UpdateTalentUseCase(gh<_i370.TalentRepository>()),
    );
    gh.lazySingleton<_i615.AuthRemoteDataSource>(
      () => _i615.AuthRemoteDataSourceImpl(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i664.ProfileRemoteDataSource>(
      () => _i664.ProfileRemoteDataSourceImpl(
        gh<_i974.FirebaseFirestore>(),
        gh<_i457.FirebaseStorage>(),
      ),
    );
    gh.lazySingleton<_i1027.JobRepository>(
      () => _i448.JobRepositoryImpl(gh<_i980.JobRemoteDataSource>()),
    );
    gh.lazySingleton<_i363.ProfileRepository>(
      () => _i86.ProfileRepositoryImpl(gh<_i664.ProfileRemoteDataSource>()),
    );
    gh.factory<_i474.VerifyPinUseCase>(
      () => _i474.VerifyPinUseCase(
        gh<_i577.DashboardRepository>(),
        gh<_i442.SecureStorageService>(),
      ),
    );
    gh.lazySingleton<_i643.GetApplicantsUseCase>(
      () => _i643.GetApplicantsUseCase(gh<_i621.ActivityRepository>()),
    );
    gh.lazySingleton<_i239.GetAppliedJobsUseCase>(
      () => _i239.GetAppliedJobsUseCase(gh<_i621.ActivityRepository>()),
    );
    gh.lazySingleton<_i75.GetHirersUseCase>(
      () => _i75.GetHirersUseCase(gh<_i621.ActivityRepository>()),
    );
    gh.lazySingleton<_i634.GetMyHiresUseCase>(
      () => _i634.GetMyHiresUseCase(gh<_i621.ActivityRepository>()),
    );
    gh.factory<_i666.GetDashboardDataUseCase>(
      () => _i666.GetDashboardDataUseCase(gh<_i577.DashboardRepository>()),
    );
    gh.factory<_i964.SaveJobUseCase>(
      () => _i964.SaveJobUseCase(gh<_i577.DashboardRepository>()),
    );
    gh.factory<_i281.ToggleEarningsVisibilityUseCase>(
      () => _i281.ToggleEarningsVisibilityUseCase(
        gh<_i577.DashboardRepository>(),
      ),
    );
    gh.lazySingleton<_i957.LocationRepository>(
      () => _i209.LocationRepositoryImpl(
        gh<_i1053.LocationService>(),
        gh<_i727.LocationRemoteDataSource>(),
      ),
    );
    gh.factory<_i895.ActivityBloc>(
      () => _i895.ActivityBloc(
        getAppliedJobsUseCase: gh<_i239.GetAppliedJobsUseCase>(),
        getHirersUseCase: gh<_i75.GetHirersUseCase>(),
        getApplicantsUseCase: gh<_i643.GetApplicantsUseCase>(),
        getMyHiresUseCase: gh<_i634.GetMyHiresUseCase>(),
      ),
    );
    gh.lazySingleton<_i1072.AddJobUseCase>(
      () => _i1072.AddJobUseCase(gh<_i1027.JobRepository>()),
    );
    gh.lazySingleton<_i535.DeleteJobUseCase>(
      () => _i535.DeleteJobUseCase(gh<_i1027.JobRepository>()),
    );
    gh.lazySingleton<_i343.GetJobByIdUseCase>(
      () => _i343.GetJobByIdUseCase(gh<_i1027.JobRepository>()),
    );
    gh.lazySingleton<_i379.GetNearbyJobsUseCase>(
      () => _i379.GetNearbyJobsUseCase(gh<_i1027.JobRepository>()),
    );
    gh.lazySingleton<_i261.UpdateJobUseCase>(
      () => _i261.UpdateJobUseCase(gh<_i1027.JobRepository>()),
    );
    gh.lazySingleton<_i959.AuthRepository>(
      () => _i599.AuthRepositoryImpl(gh<_i615.AuthRemoteDataSource>()),
    );
    gh.factory<_i627.SendPasswordResetUseCase>(
      () => _i627.SendPasswordResetUseCase(gh<_i959.AuthRepository>()),
    );
    gh.lazySingleton<_i490.ListenAuthStateUseCase>(
      () => _i490.ListenAuthStateUseCase(gh<_i959.AuthRepository>()),
    );
    gh.lazySingleton<_i242.SignInUseCase>(
      () => _i242.SignInUseCase(gh<_i959.AuthRepository>()),
    );
    gh.lazySingleton<_i210.SignOutUseCase>(
      () => _i210.SignOutUseCase(gh<_i959.AuthRepository>()),
    );
    gh.lazySingleton<_i953.SignUpUseCase>(
      () => _i953.SignUpUseCase(gh<_i959.AuthRepository>()),
    );
    gh.lazySingleton<_i661.NotificationRepository>(
      () => _i176.NotificationRepositoryImpl(
        gh<_i1011.NotificationApiService>(),
        gh<_i775.FcmService>(),
      ),
    );
    gh.factory<_i849.GetProfileUseCase>(
      () => _i849.GetProfileUseCase(gh<_i363.ProfileRepository>()),
    );
    gh.factory<_i139.ToggleRoleUseCase>(
      () => _i139.ToggleRoleUseCase(gh<_i363.ProfileRepository>()),
    );
    gh.factory<_i388.UpdateProfileUseCase>(
      () => _i388.UpdateProfileUseCase(gh<_i363.ProfileRepository>()),
    );
    gh.factory<_i448.UploadPortfolioImageUseCase>(
      () => _i448.UploadPortfolioImageUseCase(gh<_i363.ProfileRepository>()),
    );
    gh.lazySingleton<_i180.InitializeFcmUseCase>(
      () => _i180.InitializeFcmUseCase(gh<_i661.NotificationRepository>()),
    );
    gh.lazySingleton<_i563.SaveFcmTokenUseCase>(
      () => _i563.SaveFcmTokenUseCase(gh<_i661.NotificationRepository>()),
    );
    gh.lazySingleton<_i145.SendApplyNotificationUseCase>(
      () => _i145.SendApplyNotificationUseCase(
        gh<_i661.NotificationRepository>(),
      ),
    );
    gh.lazySingleton<_i653.SendChatNotificationUseCase>(
      () =>
          _i653.SendChatNotificationUseCase(gh<_i661.NotificationRepository>()),
    );
    gh.lazySingleton<_i219.SendHireNotificationUseCase>(
      () =>
          _i219.SendHireNotificationUseCase(gh<_i661.NotificationRepository>()),
    );
    gh.factory<_i734.ProfileBloc>(
      () => _i734.ProfileBloc(
        getProfileUseCase: gh<_i849.GetProfileUseCase>(),
        updateProfileUseCase: gh<_i388.UpdateProfileUseCase>(),
        uploadPortfolioImageUseCase: gh<_i448.UploadPortfolioImageUseCase>(),
        toggleRoleUseCase: gh<_i139.ToggleRoleUseCase>(),
      ),
    );
    gh.lazySingleton<_i877.ApplyToJobUseCase>(
      () => _i877.ApplyToJobUseCase(
        gh<_i1027.JobRepository>(),
        gh<_i145.SendApplyNotificationUseCase>(),
      ),
    );
    gh.lazySingleton<_i925.SendMessageUseCase>(
      () => _i925.SendMessageUseCase(
        gh<_i879.ChatRepository>(),
        gh<_i653.SendChatNotificationUseCase>(),
      ),
    );
    gh.factory<_i983.NotificationBloc>(
      () => _i983.NotificationBloc(
        gh<_i180.InitializeFcmUseCase>(),
        gh<_i563.SaveFcmTokenUseCase>(),
      ),
    );
    gh.lazySingleton<_i721.GetCurrentLocationUseCase>(
      () => _i721.GetCurrentLocationUseCase(gh<_i957.LocationRepository>()),
    );
    gh.lazySingleton<_i622.GetUserLocationUseCase>(
      () => _i622.GetUserLocationUseCase(gh<_i957.LocationRepository>()),
    );
    gh.lazySingleton<_i1046.SaveUserLocationUseCase>(
      () => _i1046.SaveUserLocationUseCase(gh<_i957.LocationRepository>()),
    );
    gh.factory<_i8.AuthBloc>(
      () => _i8.AuthBloc(
        gh<_i242.SignInUseCase>(),
        gh<_i953.SignUpUseCase>(),
        gh<_i210.SignOutUseCase>(),
        gh<_i490.ListenAuthStateUseCase>(),
        gh<_i627.SendPasswordResetUseCase>(),
      ),
    );
    gh.factory<_i665.DashboardCubit>(
      () => _i665.DashboardCubit(
        gh<_i666.GetDashboardDataUseCase>(),
        gh<_i964.SaveJobUseCase>(),
      ),
    );
    gh.factory<_i352.LocationBloc>(
      () => _i352.LocationBloc(
        gh<_i721.GetCurrentLocationUseCase>(),
        gh<_i1046.SaveUserLocationUseCase>(),
        gh<_i622.GetUserLocationUseCase>(),
      ),
    );
    gh.factory<_i84.ChatBloc>(
      () => _i84.ChatBloc(
        createOrGetChatUseCase: gh<_i1054.CreateOrGetChatUseCase>(),
        sendMessageUseCase: gh<_i925.SendMessageUseCase>(),
        getMessagesUseCase: gh<_i745.GetMessagesUseCase>(),
        getUserChatsUseCase: gh<_i817.GetUserChatsUseCase>(),
      ),
    );
    gh.lazySingleton<_i5.HireTalentUseCase>(
      () => _i5.HireTalentUseCase(
        gh<_i370.TalentRepository>(),
        gh<_i219.SendHireNotificationUseCase>(),
      ),
    );
    gh.factory<_i758.JobBloc>(
      () => _i758.JobBloc(
        addJobUseCase: gh<_i1072.AddJobUseCase>(),
        updateJobUseCase: gh<_i261.UpdateJobUseCase>(),
        deleteJobUseCase: gh<_i535.DeleteJobUseCase>(),
        applyToJobUseCase: gh<_i877.ApplyToJobUseCase>(),
        getNearbyJobsUseCase: gh<_i379.GetNearbyJobsUseCase>(),
        getJobByIdUseCase: gh<_i343.GetJobByIdUseCase>(),
      ),
    );
    gh.factory<_i365.TalentBloc>(
      () => _i365.TalentBloc(
        gh<_i504.AddTalentUseCase>(),
        gh<_i171.UpdateTalentUseCase>(),
        gh<_i293.GetNearbyTalentsUseCase>(),
        gh<_i611.GetUserTalentsUseCase>(),
        gh<_i354.GetTalentByIdUseCase>(),
        gh<_i349.DeleteTalentUseCase>(),
        gh<_i36.ToggleTalentStatusUseCase>(),
        gh<_i5.HireTalentUseCase>(),
      ),
    );
    return this;
  }
}

class _$CoreModule extends _i145.CoreModule {}

class _$NotificationModule extends _i872.NotificationModule {}

class _$DashboardModule extends _i404.DashboardModule {}
