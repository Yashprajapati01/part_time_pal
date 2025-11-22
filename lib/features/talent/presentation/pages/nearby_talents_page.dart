import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:part_time_pal_2/config/di/injection.dart';
import 'package:part_time_pal_2/core/utils/distance_calculator.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_bloc.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_event.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_state.dart';
import 'package:part_time_pal_2/features/talent/presentation/bloc/talent_bloc.dart';
import 'package:part_time_pal_2/features/talent/presentation/bloc/talent_event.dart';
import 'package:part_time_pal_2/features/talent/presentation/bloc/talent_state.dart';
import 'package:part_time_pal_2/features/talent/presentation/widgets/talent_card.dart';

/// Page for discovering nearby talents within a specified radius.
///
/// Displays a list of talents sorted by distance from the user's location.
/// Supports pull-to-refresh and shows empty state when no talents are found.
class NearbyTalentsPage extends StatelessWidget {
  const NearbyTalentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<TalentBloc>(),
      child: const _NearbyTalentsView(),
    );
  }
}

class _NearbyTalentsView extends StatefulWidget {
  const _NearbyTalentsView();

  @override
  State<_NearbyTalentsView> createState() => _NearbyTalentsViewState();
}

class _NearbyTalentsViewState extends State<_NearbyTalentsView> {
  @override
  void initState() {
    super.initState();
    _loadNearbyTalents();
  }

  void _loadNearbyTalents() {
    final locationState = context.read<LocationBloc>().state;

    if (locationState is LocationLoaded) {
      context.read<TalentBloc>().add(
        LoadNearbyTalentsRequested(
          userLocation: locationState.location,
          radiusKm: 10.0,
        ),
      );
    } else {
      // Try to load user location first
      // Note: This assumes user ID is available from auth
      // In production, you'd get this from AuthBloc
      context.read<LocationBloc>().add(
        const LoadUserLocationRequested('current_user_id'),
      );
    }
  }

  Future<void> _handleRefresh() async {
    _loadNearbyTalents();
    // Wait for the bloc to emit a new state
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Talents'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => context.push('/talents/add'),
            icon: const Icon(Icons.add),
            tooltip: 'Add Talent',
          ),
        ],
      ),
      body: BlocListener<TalentBloc, TalentState>(
        listener: (context, state) {
          if (state is TalentFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
                action: SnackBarAction(
                  label: 'Retry',
                  textColor: Colors.white,
                  onPressed: _loadNearbyTalents,
                ),
              ),
            );
          }
        },
        child: BlocBuilder<LocationBloc, LocationState>(
          builder: (context, locationState) {
            if (locationState is! LocationLoaded) {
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
                      'Location not set',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Please set your location to discover nearby talents',
                      style: TextStyle(color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () async {
                        // Check if GPS is enabled first
                        final isEnabled =
                            await Geolocator.isLocationServiceEnabled();
                        if (!isEnabled && context.mounted) {
                          _showGPSDisabledDialog(context);
                          return;
                        }
                        if (context.mounted) {
                          context.push('/location-setup');
                        }
                      },
                      icon: const Icon(Icons.location_on),
                      label: const Text('Set Location'),
                    ),
                  ],
                ),
              );
            }

            return BlocBuilder<TalentBloc, TalentState>(
              builder: (context, talentState) {
                if (talentState is TalentLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (talentState is TalentsLoaded) {
                  if (talentState.talents.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: _handleRefresh,
                      child: ListView(
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.7,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.search_off,
                                    size: 80,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No talents found nearby',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Try expanding your search radius\nor check back later',
                                    style: TextStyle(color: Colors.grey[600]),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 24),
                                  ElevatedButton.icon(
                                    onPressed: () =>
                                        context.push('/talents/add'),
                                    icon: const Icon(Icons.add),
                                    label: const Text('Add Your Talent'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: _handleRefresh,
                    child: ListView.builder(
                      itemCount: talentState.talents.length,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemBuilder: (context, index) {
                        final talent = talentState.talents[index];
                        final distance = DistanceCalculator.haversine(
                          locationState.location.latitude,
                          locationState.location.longitude,
                          talent.location.latitude,
                          talent.location.longitude,
                        );

                        return TalentCard(
                          talent: talent,
                          distance: distance,
                          onTap: () {
                            // Navigate to talent details page
                            context.push('/talents/details/${talent.id}');
                          },
                        );
                      },
                    ),
                  );
                }

                // Initial state - show instruction
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.explore, size: 80, color: Colors.blue[300]),
                      const SizedBox(height: 16),
                      const Text(
                        'Discover Nearby Talents',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Find service providers within 10km',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _loadNearbyTalents,
                        child: const Text('Search Now'),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _showGPSDisabledDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.location_off, color: Colors.orange),
            SizedBox(width: 8),
            Text('GPS Disabled'),
          ],
        ),
        content: const Text(
          'Location services (GPS) are turned off. Please enable GPS in your device settings to discover nearby talents.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              // Open device location settings
              await Geolocator.openLocationSettings();
            },
            icon: const Icon(Icons.settings),
            label: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }
}
