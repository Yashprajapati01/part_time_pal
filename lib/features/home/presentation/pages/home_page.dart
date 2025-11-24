import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:part_time_pal_2/config/di/injection.dart';
import 'package:part_time_pal_2/core/utils/distance_calculator.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_state.dart';
import 'package:part_time_pal_2/features/jobs/domain/entities/job_entity.dart';
import 'package:part_time_pal_2/features/jobs/domain/usecases/get_nearby_jobs_usecase.dart';
import 'package:part_time_pal_2/features/jobs/presentation/widgets/job_card.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';
import 'package:part_time_pal_2/features/location/domain/usecases/get_user_location_usecase.dart';
import 'package:part_time_pal_2/features/location/domain/usecases/save_user_location_usecase.dart';
import 'package:part_time_pal_2/features/location/utils/location_helper.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/talent_entity.dart';
import 'package:part_time_pal_2/features/talent/domain/usecases/get_nearby_talents_usecase.dart';
import 'package:part_time_pal_2/features/talent/presentation/widgets/talent_card.dart';
import 'package:part_time_pal_2/features/home/presentation/widgets/bottom_nav_bar.dart';
import 'package:part_time_pal_2/features/home/presentation/widgets/pill_top_nav_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late ScrollController _scrollController;
  bool _isTopBarVisible = true;
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  bool _isLoadingLocation = false;
  bool _isLocationRequestInProgress = false;
  bool _hasInitialLocationFetched = false;
  int _selectedTab = 0; // 0 = Jobs, 1 = Talents
  LocationEntity? _userLocation;
  List<JobEntity> _jobs = [];
  List<TalentEntity> _talents = [];
  bool _isLoadingJobs = false;
  bool _isLoadingTalents = false;

  late final GetNearbyJobsUseCase _getNearbyJobsUseCase;
  late final GetNearbyTalentsUseCase _getNearbyTalentsUseCase;
  late final GetUserLocationUseCase _getUserLocationUseCase;
  late final SaveUserLocationUseCase _saveUserLocationUseCase;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);

    // Initialize use cases
    _getNearbyJobsUseCase = getIt<GetNearbyJobsUseCase>();
    _getNearbyTalentsUseCase = getIt<GetNearbyTalentsUseCase>();
    _getUserLocationUseCase = getIt<GetUserLocationUseCase>();
    _saveUserLocationUseCase = getIt<SaveUserLocationUseCase>();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Always prompt for location on first load
    if (!_hasInitialLocationFetched) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_hasInitialLocationFetched) {
          _hasInitialLocationFetched = true;
          // Always prompt for current location on first load
          _ensureLocationEnabled();
        }
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    _locationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _hasInitialLocationFetched) {
      _isLocationRequestInProgress = false;
      _loadUserLocationAndData();
    }
  }

  void _scrollListener() {
    if (_scrollController.hasClients) {
      if (_scrollController.position.userScrollDirection ==
          ScrollDirection.reverse) {
        if (_isTopBarVisible) {
          setState(() {
            _isTopBarVisible = false;
          });
        }
      } else if (_scrollController.position.userScrollDirection ==
          ScrollDirection.forward) {
        if (!_isTopBarVisible) {
          setState(() {
            _isTopBarVisible = true;
          });
        }
      } else {
        if (_scrollController.position.pixels <= 0 && !_isTopBarVisible) {
          setState(() {
            _isTopBarVisible = true;
          });
        }
      }
    }
  }

  Future<void> _loadUserLocationAndData() async {
    if (_isLocationRequestInProgress || !mounted) return;

    _isLocationRequestInProgress = true;

    try {
      // Get authenticated user
      final authState = context.read<AuthBloc>().state;
      if (authState is! Authenticated) return;

      final userId = authState.user.id;

      // Try to get saved location from Firestore
      final locationResult = await _getUserLocationUseCase(userId);
      locationResult.fold(
        (failure) {
          // If no saved location, always prompt for current GPS location
          _ensureLocationEnabled();
        },
        (location) async {
          // Use saved location - but also update the address text
          setState(() {
            _userLocation = location;
          });

          // Reverse geocode to get address for display
          try {
            final placemarks = await placemarkFromCoordinates(
              location.latitude,
              location.longitude,
            );

            if (placemarks.isNotEmpty && mounted) {
              final place = placemarks.first;
              final addressParts = <String>[];
              if (place.street != null && place.street!.isNotEmpty) {
                addressParts.add(place.street!);
              }
              if (place.locality != null && place.locality!.isNotEmpty) {
                addressParts.add(place.locality!);
              }
              if (place.postalCode != null && place.postalCode!.isNotEmpty) {
                addressParts.add(place.postalCode!);
              }
              if (place.country != null && place.country!.isNotEmpty) {
                addressParts.add(place.country!);
              }

              final address = addressParts.isEmpty
                  ? '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}'
                  : addressParts.join(', ');

              if (mounted) {
                setState(() {
                  _locationController.text = address;
                });
              }
            } else if (mounted) {
              setState(() {
                _locationController.text =
                    '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}';
              });
            }
          } catch (e) {
            // If geocoding fails, show coordinates
            if (mounted) {
              setState(() {
                _locationController.text =
                    '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}';
              });
            }
          }

          // Load data after location is set
          if (mounted) {
            _loadData();
          }
        },
      );
    } finally {
      if (mounted) {
        _isLocationRequestInProgress = false;
      }
    }
  }

  Future<void> _ensureLocationEnabled() async {
    if (_isLocationRequestInProgress || !mounted) return;

    _isLocationRequestInProgress = true;

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      var permission = await Geolocator.checkPermission();

      if (!mounted) return;

      if (!serviceEnabled ||
          permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          showEnableLocationSheet(context, serviceEnabled, permission, () {
            if (mounted) {
              getCurrentLocation(
                context: context,
                locationController: _locationController,
                onLocationFetched: (lat, lng) async {
                  if (mounted) {
                    final location = LocationEntity(
                      latitude: lat,
                      longitude: lng,
                      timestamp: DateTime.now(),
                    );
                    setState(() {
                      _userLocation = location;
                    });

                    // Save location to Firestore to persist across tab switches
                    final authState = context.read<AuthBloc>().state;
                    if (authState is Authenticated) {
                      await _saveUserLocationUseCase(
                        authState.user.id,
                        location,
                      );
                    }

                    _loadData();
                  }
                },
                onLoadingChanged: (loading) {
                  if (mounted) {
                    setState(() => _isLoadingLocation = loading);
                  }
                },
              );
            }
          });
        }
      } else {
        if (mounted) {
          getCurrentLocation(
            context: context,
            locationController: _locationController,
            onLocationFetched: (lat, lng) {
              if (mounted) {
                setState(() {
                  _userLocation = LocationEntity(
                    latitude: lat,
                    longitude: lng,
                    timestamp: DateTime.now(),
                  );
                });
                _loadData();
              }
            },
            onLoadingChanged: (loading) {
              if (mounted) {
                setState(() => _isLoadingLocation = loading);
              }
            },
          );
        }
      }
    } finally {
      if (mounted) {
        _isLocationRequestInProgress = false;
      }
    }
  }

  Future<void> _loadData() async {
    // CRITICAL: Don't load data if location is not available
    if (_userLocation == null) {
      // Reset loading states
      if (mounted) {
        setState(() {
          _isLoadingJobs = false;
          _isLoadingTalents = false;
          _jobs = [];
          _talents = [];
        });
      }
      return;
    }

    if (_selectedTab == 0) {
      // Load jobs
      setState(() => _isLoadingJobs = true);
      final result = await _getNearbyJobsUseCase(
        _userLocation!,
        radiusKm: 10.0,
      );
      result.fold(
        (failure) {
          if (mounted) {
            setState(() {
              _isLoadingJobs = false;
              _jobs = [];
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to load jobs: ${failure.message}'),
                backgroundColor: Theme.of(context).colorScheme.errorContainer,
              ),
            );
          }
        },
        (jobs) {
          if (mounted) {
            setState(() {
              _jobs = jobs;
              _isLoadingJobs = false;
            });
          }
        },
      );
    } else {
      // Load talents
      setState(() => _isLoadingTalents = true);
      final result = await _getNearbyTalentsUseCase(
        _userLocation!,
        radiusKm: 10.0,
      );
      result.fold(
        (failure) {
          if (mounted) {
            setState(() {
              _isLoadingTalents = false;
              _talents = [];
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to load talents: ${failure.message}'),
                backgroundColor: Theme.of(context).colorScheme.errorContainer,
              ),
            );
          }
        },
        (talents) {
          if (mounted) {
            setState(() {
              _talents = talents;
              _isLoadingTalents = false;
            });
          }
        },
      );
    }
  }

  void _onTabChanged(int index) {
    setState(() {
      _selectedTab = index;
      // Clear search when switching tabs
      _searchController.clear();
    });
    // Only load data if location is available
    if (_userLocation != null) {
      _loadData();
    } else {
      // Clear data when switching tabs without location
      setState(() {
        _jobs = [];
        _talents = [];
        _isLoadingJobs = false;
        _isLoadingTalents = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Unauthenticated) {
          context.go('/login');
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          if (authState is! Authenticated) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final theme = Theme.of(context);
          final colorScheme = theme.colorScheme;

          return Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: colorScheme.surface,
            body: SafeArea(
              child: Column(
                children: [
                  // Top Bar (Greeting and Location) - hides on scroll
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: _isTopBarVisible ? null : 0,
                    child: _isTopBarVisible
                        ? Column(
                            children: [
                              // Greeting and Location
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Hi ${authState.user.email.split('@')[0]},',
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                          fontFamily:
                                              GoogleFonts.poppins().fontFamily,
                                          color: colorScheme.onSurface,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.notifications_outlined,
                                        color: colorScheme.onSurface,
                                      ),
                                      onPressed: () {
                                        context.push('/notifications');
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              // Location Display
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                child: GestureDetector(
                                  onTap: () async {
                                    if (!_isLoadingLocation) {
                                      final result = await context.push(
                                        '/location-picker',
                                      );
                                      // If location was saved successfully, reload it
                                      if (result == true) {
                                        _loadUserLocationAndData();
                                      }
                                    }
                                  },
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.location_on,
                                        color: colorScheme.primary,
                                      ),
                                      const SizedBox(width: 4),
                                      _isLoadingLocation
                                          ? SizedBox(
                                              height: 16,
                                              width: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: colorScheme.primary,
                                              ),
                                            )
                                          : Expanded(
                                              child: Text(
                                                _locationController.text.isEmpty
                                                    ? 'Unknown'
                                                    : _locationController.text,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  color: colorScheme
                                                      .onSurfaceVariant,
                                                  fontFamily:
                                                      GoogleFonts.poppins()
                                                          .fontFamily,
                                                ),
                                              ),
                                            ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                  // Fixed section (Pill Tab Bar and Search Bar) - always visible
                  Column(
                    children: [
                      const SizedBox(height: 8),
                      // Pill Tab Bar
                      PillTopNavBar(
                        initialPill: _selectedTab,
                        onPillChanged: _onTabChanged,
                      ),
                      const SizedBox(height: 12),
                      // Search Bar
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.primary.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) =>
                              setState(() {}), // Trigger rebuild for filtering
                          style: TextStyle(color: colorScheme.onSurface),
                          decoration: InputDecoration(
                            hintText: _selectedTab == 0
                                ? 'Search jobs...'
                                : 'Search talents...',
                            hintStyle: TextStyle(
                              fontFamily: GoogleFonts.poppins().fontFamily,
                              color: colorScheme.onSurfaceVariant.withOpacity(
                                0.6,
                              ),
                            ),
                            prefixIcon: Icon(
                              Icons.search,
                              color: colorScheme.primary,
                            ),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: Icon(
                                      Icons.clear,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _searchController.clear();
                                      });
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Content
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        if (_userLocation != null) {
                          await _loadData();
                        }
                      },
                      child: _userLocation == null
                          ? Builder(
                              builder: (context) {
                                final theme = Theme.of(context);
                                final colorScheme = theme.colorScheme;
                                return Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.location_off,
                                        size: 64,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Location required',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: colorScheme.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Please enable location to see jobs and talents',
                                        style: TextStyle(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            )
                          : _selectedTab == 0
                          ? _buildJobsList()
                          : _buildTalentsList(),
                    ),
                  ),
                ],
              ),
            ),
            floatingActionButton: _userLocation != null
                ? Builder(
                    builder: (context) {
                      final colorScheme = Theme.of(context).colorScheme;
                      return FloatingActionButton.extended(
                        onPressed: () {
                          if (_selectedTab == 0) {
                            context.push('/jobs/create');
                          } else {
                            context.push('/talents/add');
                          }
                        },
                        backgroundColor: colorScheme.primary,
                        icon: Icon(
                          _selectedTab == 0 ? Icons.work : Icons.person_add,
                          color: colorScheme.onPrimary,
                        ),
                        label: Text(
                          _selectedTab == 0 ? 'Post Job' : 'Add Talent',
                          style: TextStyle(
                            color: colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                            fontFamily: GoogleFonts.poppins().fontFamily,
                          ),
                        ),
                      );
                    },
                  )
                : null,
            bottomNavigationBar: const BottomNavBar(currentIndex: 0),
          );
        },
      ),
    );
  }

  List<JobEntity> _getFilteredJobs() {
    final searchQuery = _searchController.text.toLowerCase().trim();
    if (searchQuery.isEmpty) {
      return _jobs;
    }

    return _jobs.where((job) {
      return job.title.toLowerCase().contains(searchQuery) ||
          job.description.toLowerCase().contains(searchQuery) ||
          job.category.toLowerCase().contains(searchQuery);
    }).toList();
  }

  List<TalentEntity> _getFilteredTalents() {
    final searchQuery = _searchController.text.toLowerCase().trim();
    if (searchQuery.isEmpty) {
      return _talents;
    }

    return _talents.where((talent) {
      return talent.category.toLowerCase().contains(searchQuery) ||
          talent.subCategory.toLowerCase().contains(searchQuery) ||
          talent.description.toLowerCase().contains(searchQuery);
    }).toList();
  }

  Widget _buildJobsList() {
    if (_isLoadingJobs) {
      return const Center(child: CircularProgressIndicator());
    }

    final filteredJobs = _getFilteredJobs();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_jobs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.work_off, size: 64, color: colorScheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(
              'No jobs found nearby',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Be the first to post a job!',
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    if (filteredJobs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No jobs match your search',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try a different search term',
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: filteredJobs.length,
      itemBuilder: (context, index) {
        final job = filteredJobs[index];
        return JobCard(job: job, userLocation: _userLocation!);
      },
    );
  }

  Widget _buildTalentsList() {
    if (_isLoadingTalents) {
      return const Center(child: CircularProgressIndicator());
    }

    final filteredTalents = _getFilteredTalents();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_talents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 64,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No talents found nearby',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Be the first to add your talent!',
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    if (filteredTalents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No talents match your search',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try a different search term',
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: filteredTalents.length,
      itemBuilder: (context, index) {
        final talent = filteredTalents[index];
        final distance = DistanceCalculator.haversine(
          _userLocation!.latitude,
          _userLocation!.longitude,
          talent.location.latitude,
          talent.location.longitude,
        );
        return TalentCard(
          talent: talent,
          distance: distance,
          onTap: () {
            context.push('/talents/details/${talent.id}');
          },
        );
      },
    );
  }
}
