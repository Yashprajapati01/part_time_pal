import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:part_time_pal_2/config/di/injection.dart';
import 'package:part_time_pal_2/features/jobs/presentation/bloc/job_bloc.dart';
import 'package:part_time_pal_2/features/jobs/presentation/bloc/job_event.dart';
import 'package:part_time_pal_2/features/jobs/presentation/bloc/job_state.dart';
import 'package:part_time_pal_2/features/jobs/presentation/widgets/job_card.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_bloc.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_state.dart';

/// Page for browsing nearby job postings.
///
/// Displays a list of jobs within 10 km radius sorted by distance.
class JobBrowsingPage extends StatelessWidget {
  const JobBrowsingPage({super.key});

  void _loadJobs(BuildContext context) {
    final locationState = context.read<LocationBloc>().state;

    if (locationState is LocationLoaded) {
      context.read<JobBloc>().add(
        LoadNearbyJobsRequested(userLocation: locationState.location),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<JobBloc>(),
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Browse Jobs'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => _loadJobs(context),
              ),
            ],
          ),
          body: BlocBuilder<LocationBloc, LocationState>(
            builder: (context, locationState) {
              if (locationState is! LocationLoaded) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.location_off,
                        size: 64,
                        color: Colors.grey,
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
                        'Please set your location to browse nearby jobs',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => context.push('/location-setup'),
                        icon: const Icon(Icons.location_on),
                        label: const Text('Set Location'),
                      ),
                    ],
                  ),
                );
              }

              return BlocConsumer<JobBloc, JobState>(
                listener: (context, state) {
                  if (state is JobError) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(state.message)));
                  }
                },
                builder: (context, state) {
                  // Load jobs when the widget is first built
                  if (state is JobInitial) {
                    _loadJobs(context);
                  }

                  if (state is JobLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state is JobsLoaded) {
                    if (state.jobs.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.work_off,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No jobs found nearby',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Try checking back later or post your own job',
                              style: TextStyle(color: Colors.grey[600]),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () async => _loadJobs(context),
                      child: ListView.builder(
                        itemCount: state.jobs.length,
                        itemBuilder: (context, index) {
                          final job = state.jobs[index];
                          return JobCard(
                            job: job,
                            userLocation: locationState.location,
                          );
                        },
                      ),
                    );
                  }

                  // Initial state
                  return const Center(child: Text('Pull down to refresh'));
                },
              );
            },
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => context.push('/jobs/create'),
            icon: const Icon(Icons.add),
            label: const Text('Post Job'),
          ),
        ),
      ),
    );
  }
}
