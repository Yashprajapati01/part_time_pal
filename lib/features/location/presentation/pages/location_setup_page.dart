import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_state.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_bloc.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_event.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_state.dart';

/// Page for setting up user location via GPS or manual selection.
class LocationSetupPage extends StatelessWidget {
  const LocationSetupPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Get user ID from AuthBloc
    final authState = context.read<AuthBloc>().state;
    final userId = authState is Authenticated ? authState.user.id : null;

    if (userId == null) {
      // If not authenticated, go back
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/login');
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return _LocationSetupView(userId: userId);
  }
}

class _LocationSetupView extends StatefulWidget {
  final String userId;

  const _LocationSetupView({required this.userId});

  @override
  State<_LocationSetupView> createState() => _LocationSetupViewState();
}

class _LocationSetupViewState extends State<_LocationSetupView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set Your Location')),
      body: BlocConsumer<LocationBloc, LocationState>(
        listener: (context, state) {
          if (state is LocationFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is LocationSaved) {
            // Location was just saved successfully
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Location saved successfully!'),
                backgroundColor: Colors.green,
              ),
            );
            // Navigate to home after a short delay
            Future.delayed(const Duration(milliseconds: 500), () {
              if (context.mounted) {
                context.go('/home');
              }
            });
          }
        },
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.location_on, size: 80, color: Colors.blue),
                const SizedBox(height: 24),
                const Text(
                  'Choose how to set your location',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),

                // Use Current Location Button
                ElevatedButton.icon(
                  onPressed: state is LocationLoading
                      ? null
                      : () async {
                          // Check location service and permission
                          final serviceEnabled =
                              await Geolocator.isLocationServiceEnabled();
                          var permission = await Geolocator.checkPermission();

                          if (!serviceEnabled || permission == LocationPermission.denied) {
                            if (context.mounted) {
                              _showEnableLocationSheet(context, serviceEnabled, permission);
                            }
                            return;
                          }

                          if (context.mounted) {
                            context.read<LocationBloc>().add(
                              const GetCurrentLocationRequested(),
                            );
                          }
                        },
                  icon: const Icon(Icons.my_location),
                  label: const Text('Use Current Location'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                ),

                const SizedBox(height: 16),

                // Pick Manually Button
                OutlinedButton.icon(
                  onPressed: state is LocationLoading
                      ? null
                      : () {
                          context.push('/location-picker');
                        },
                  icon: const Icon(Icons.map),
                  label: const Text('Pick Manually on Map'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                ),

                const SizedBox(height: 32),

                // Display selected location
                if (state is LocationLoaded) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Text(
                            'Selected Location:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Lat: ${state.location.latitude.toStringAsFixed(6)}',
                          ),
                          Text(
                            'Lon: ${state.location.longitude.toStringAsFixed(6)}',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<LocationBloc>().add(
                        SaveLocationRequested(
                          userId: widget.userId,
                          location: state.location,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                      backgroundColor: Colors.green,
                    ),
                    child: const Text('Save Location'),
                  ),
                ],

                // Loading indicator
                if (state is LocationLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showEnableLocationSheet(
    BuildContext context,
    bool serviceEnabled,
    LocationPermission permission,
  ) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      barrierColor: Theme.of(context).brightness == Brightness.dark
          ? Colors.black87
          : Colors.black54,
      builder: (_) {
        // local copies for modal state
        bool localServiceEnabled = serviceEnabled;
        LocationPermission localPermission = permission;

        return StatefulBuilder(
          builder: (context, setModalState) {
            final colorScheme = Theme.of(context).colorScheme;
            final isDark = Theme.of(context).brightness == Brightness.dark;
            
            // Decide which label to show
            final buttonLabel = !localServiceEnabled
                ? 'Enable'
                : (localPermission == LocationPermission.denied ||
                        localPermission == LocationPermission.deniedForever)
                    ? 'Enable'
                    : '';

            // If neither case applies, both service + permission are OK → pop & fetch
            if (buttonLabel.isEmpty) {
              // Close sheet and fetch location
              WidgetsBinding.instance.addPostFrameCallback((_) {
                Navigator.pop(context);
                context.read<LocationBloc>().add(
                  const GetCurrentLocationRequested(),
                );
              });
            }

            return Container(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 12,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Handle bar
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(top: 12, bottom: 8),
                      decoration: BoxDecoration(
                        color: colorScheme.onSurface.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Main card with location icon and message
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: [
                                // Location pin icon with background
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: isDark 
                                        ? const Color(0xFFE91E63).withOpacity(0.2)
                                        : const Color(0xFFE91E63).withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.location_on_rounded,
                                    size: 48,
                                    color: Color(0xFFE91E63),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  !localServiceEnabled
                                      ? 'Your device location is off'
                                      : 'Location permission required',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.onSurface,
                                    fontFamily: GoogleFonts.poppins().fontFamily,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  !localServiceEnabled
                                      ? 'Enabling location helps us reach you quickly with accurate delivery'
                                      : 'Grant location permission to show nearby jobs and talents',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: colorScheme.onSurfaceVariant,
                                    fontFamily: GoogleFonts.poppins().fontFamily,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // "Use my Current Location" card (Zepto style)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFFE91E63).withOpacity(0.15)
                                  : const Color(0xFFFCE4EC),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFFE91E63).withOpacity(0.3)
                                    : const Color(0xFFE91E63).withOpacity(0.2),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                // Target icon
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFFE91E63).withOpacity(0.2)
                                        : const Color(0xFFE91E63).withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.my_location_rounded,
                                    color: Color(0xFFE91E63),
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Text
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Use my Current Location',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: colorScheme.onSurface,
                                          fontFamily: GoogleFonts.poppins().fontFamily,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        !localServiceEnabled
                                            ? 'Enable your current location for better services'
                                            : 'Grant permission to access your location',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: colorScheme.onSurfaceVariant,
                                          fontFamily: GoogleFonts.poppins().fontFamily,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Enable button
                                ElevatedButton(
                                  onPressed: () async {
                                    if (!localServiceEnabled) {
                                      await Geolocator.openLocationSettings();
                                    } else {
                                      // Request permission directly instead of opening settings
                                      localPermission = await Geolocator.requestPermission();
                                    }
                                    localServiceEnabled =
                                        await Geolocator.isLocationServiceEnabled();
                                    setModalState(() {});
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFE91E63),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: Text(
                                    buttonLabel,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: GoogleFonts.poppins().fontFamily,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
