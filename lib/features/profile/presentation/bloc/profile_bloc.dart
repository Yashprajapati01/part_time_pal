import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:part_time_pal_2/features/profile/domain/usecases/toggle_role_usecase.dart';
import 'package:part_time_pal_2/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:part_time_pal_2/features/profile/domain/usecases/upload_portfolio_image_usecase.dart';
import 'package:part_time_pal_2/features/profile/presentation/bloc/profile_event.dart';
import 'package:part_time_pal_2/features/profile/presentation/bloc/profile_state.dart';

@injectable
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetProfileUseCase getProfileUseCase;
  final UpdateProfileUseCase updateProfileUseCase;
  final UploadPortfolioImageUseCase uploadPortfolioImageUseCase;
  final ToggleRoleUseCase toggleRoleUseCase;

  ProfileBloc({
    required this.getProfileUseCase,
    required this.updateProfileUseCase,
    required this.uploadPortfolioImageUseCase,
    required this.toggleRoleUseCase,
  }) : super(ProfileInitial()) {
    on<LoadProfileRequested>(_onLoadProfileRequested);
    on<UpdateProfileRequested>(_onUpdateProfileRequested);
    on<UploadPortfolioImageRequested>(_onUploadPortfolioImageRequested);
    on<ToggleRoleRequested>(_onToggleRoleRequested);
  }

  Future<void> _onLoadProfileRequested(
    LoadProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    final result = await getProfileUseCase(event.userId);
    result.fold(
      (failure) => emit(ProfileFailure(failure.message)),
      (profile) => emit(ProfileLoaded(profile)),
    );
  }

  Future<void> _onUpdateProfileRequested(
    UpdateProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    if (state is ProfileLoaded) {
      emit(ProfileSaving((state as ProfileLoaded).profile));
    }
    final result = await updateProfileUseCase(event.userId, event.profile);
    result.fold(
      (failure) => emit(ProfileFailure(failure.message)),
      (profile) => emit(ProfileSaved(profile)),
    );
  }

  Future<void> _onUploadPortfolioImageRequested(
    UploadPortfolioImageRequested event,
    Emitter<ProfileState> emit,
  ) async {
    if (state is! ProfileLoaded) return;

    final currentProfile = (state as ProfileLoaded).profile;
    emit(ProfileSaving(currentProfile));

    final result = await uploadPortfolioImageUseCase(
      event.userId,
      event.filePath,
    );

    result.fold(
      (failure) {
        // On upload failure, return to loaded state (don't replace entire view)
        // The error will be shown via BlocConsumer listener
        emit(ProfileLoaded(currentProfile));
      },
      (imageUrl) async {
        final updatedPortfolio = [...currentProfile.portfolioUrls, imageUrl];
        final updatedProfile = currentProfile.copyWith(
          portfolioUrls: updatedPortfolio,
        );
        // Update profile in Firestore with new portfolio URL
        final updateResult = await updateProfileUseCase(event.userId, updatedProfile);
        updateResult.fold(
          (failure) {
            // On update failure, return to loaded state with original profile
            emit(ProfileLoaded(currentProfile));
          },
          (profile) => emit(ProfileLoaded(profile)),
        );
      },
    );
  }

  Future<void> _onToggleRoleRequested(
    ToggleRoleRequested event,
    Emitter<ProfileState> emit,
  ) async {
    if (state is ProfileLoaded) {
      emit(ProfileSaving((state as ProfileLoaded).profile));
    }
    final result = await toggleRoleUseCase(
      event.userId,
      event.isProvider,
      event.isTalent,
    );
    result.fold(
      (failure) => emit(ProfileFailure(failure.message)),
      (profile) => emit(ProfileSaved(profile)),
    );
  }
}

