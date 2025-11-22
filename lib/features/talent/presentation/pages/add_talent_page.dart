import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_state.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_bloc.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_event.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_state.dart';
import 'package:part_time_pal_2/features/talent/presentation/bloc/talent_bloc.dart';
import 'package:part_time_pal_2/features/talent/presentation/bloc/talent_event.dart';
import 'package:part_time_pal_2/features/talent/presentation/bloc/talent_state.dart';
import 'package:part_time_pal_2/features/talent/presentation/widgets/talent_form.dart';

/// Page for creating a new talent profile.
///
/// Requires user to be authenticated and have a location set.
/// Uses TalentForm widget for input and handles submission via TalentBloc.
class AddTalentPage extends StatelessWidget {
  const AddTalentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _AddTalentView();
  }
}

class _AddTalentView extends StatefulWidget {
  const _AddTalentView();

  @override
  State<_AddTalentView> createState() => _AddTalentViewState();
}

class _AddTalentViewState extends State<_AddTalentView> {
  @override
  void initState() {
    super.initState();
    // Try to load user's saved location when page opens
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      final locationState = context.read<LocationBloc>().state;
      // Only load if not already loaded
      if (locationState is! LocationLoaded && locationState is! LocationSaved) {
        context.read<LocationBloc>().add(
          LoadUserLocationRequested(authState.user.id),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Talent'), elevation: 0),
      body: BlocListener<TalentBloc, TalentState>(
        listener: (context, state) {
          if (state is TalentFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is TalentAdded) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Talent created successfully!'),
                backgroundColor: Colors.green,
              ),
            );
            // Navigate back or to talent list
            context.pop();
          }
        },
        child: BlocBuilder<TalentBloc, TalentState>(
          builder: (context, talentState) {
            if (talentState is TalentLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            // Get auth state to retrieve user ID
            final authState = context.watch<AuthBloc>().state;
            if (authState is! Authenticated) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    const Text('You must be logged in to add a talent'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.go('/login'),
                      child: const Text('Go to Login'),
                    ),
                  ],
                ),
              );
            }

            // Get location state to retrieve user location
            final locationState = context.watch<LocationBloc>().state;

            // Show loading while fetching location
            if (locationState is LocationLoading) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Loading your location...'),
                  ],
                ),
              );
            }

            if (locationState is! LocationLoaded &&
                locationState is! LocationSaved) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.location_off,
                      size: 64,
                      color: Colors.orange,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Please set your location first',
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Your location is required to create a talent profile',
                      style: TextStyle(color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => context.push('/location-setup'),
                      icon: const Icon(Icons.location_on),
                      label: const Text('Set Location'),
                    ),
                  ],
                ),
              );
            }

            final userLocation = locationState is LocationLoaded
                ? locationState.location
                : null;

            if (userLocation == null) {
              return const Center(child: Text('Unable to retrieve location'));
            }

            return TalentForm(
              userLocation: userLocation,
              userId: authState.user.id,
              onSubmit: (talent) {
                context.read<TalentBloc>().add(AddTalentRequested(talent));
              },
            );
          },
        ),
      ),
    );
  }
}
