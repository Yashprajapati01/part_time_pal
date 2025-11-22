import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_fonts/google_fonts.dart';

/// Helper function to get current location with reverse geocoding
Future<void> getCurrentLocation({
  required BuildContext context,
  required TextEditingController locationController,
  required Function(double lat, double lng) onLocationFetched,
  required Function(bool isLoading) onLoadingChanged,
}) async {
  onLoadingChanged(true);

  try {
    bool servicePermission = await Geolocator.isLocationServiceEnabled();
    if (!servicePermission) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Location services are disabled.")),
        );
      }
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Location permission denied.")),
          );
        }
        return;
      }
    }

    // Get current position with timeout - this will get a fresh GPS fix
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
      timeLimit: const Duration(seconds: 20), // Timeout after 20 seconds
    );
    
    // Verify the location is recent (within last 2 minutes)
    final now = DateTime.now();
    final locationAge = now.difference(position.timestamp);
    
    // If location is too old or accuracy is poor, try again with best accuracy
    if (locationAge.inMinutes > 2 || position.accuracy > 100) {
      // Try to get a fresh location with better accuracy
      position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
        timeLimit: const Duration(seconds: 15),
      );
    }

    // Log coordinates for debugging - check if this looks like a real location
    print('📍 Current location: ${position.latitude}, ${position.longitude}');
    print('📍 Location accuracy: ${position.accuracy} meters');
    print('📍 Location timestamp: ${position.timestamp}');
    
    // Check if location seems suspicious (like Google HQ coordinates)
    // If it's exactly 37.7749, -122.4194, it might be a mock/cached location
    if ((position.latitude - 37.7749).abs() < 0.0001 && 
        (position.longitude - (-122.4194)).abs() < 0.0001) {
      print('⚠️ WARNING: Location appears to be Google HQ (Mountain View). This might be a cached/mock location.');
      // Try one more time with best accuracy
      try {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.best,
          timeLimit: const Duration(seconds: 10),
        );
        print('📍 Retried location: ${position.latitude}, ${position.longitude}');
      } catch (e) {
        print('⚠️ Failed to get fresh location: $e');
      }
    }

    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    if (placemarks.isNotEmpty) {
      Placemark place = placemarks.first;
      
      // Build address with better formatting
      List<String> addressParts = [];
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
      
      String address = addressParts.join(', ');
      
      // If address is empty, use coordinates as fallback
      if (address.isEmpty) {
        address = '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
      }

      locationController.text = address;
      onLocationFetched(position.latitude, position.longitude);
    } else {
      // If geocoding fails, use coordinates
      locationController.text = '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
      onLocationFetched(position.latitude, position.longitude);
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to get location: $e')),
      );
    }
  } finally {
    onLoadingChanged(false);
  }
}

// Global flag to prevent multiple bottom sheets
bool _isLocationSheetShowing = false;

/// Shows a bottom sheet to enable location with direct permission request
void showEnableLocationSheet(
  BuildContext context,
  bool serviceEnabled,
  LocationPermission permission,
  VoidCallback onLocationEnabled,
) {
  // Prevent multiple bottom sheets from showing
  if (_isLocationSheetShowing) return;
  
  _isLocationSheetShowing = true;
  
  showModalBottomSheet(
    context: context,
    isDismissible: false,
    enableDrag: false,
    backgroundColor: Colors.transparent,
    barrierColor: Theme.of(context).brightness == Brightness.dark
        ? Colors.black87
        : Colors.black54,
    builder: (_) {
      return _LocationPermissionSheet(
        initialServiceEnabled: serviceEnabled,
        initialPermission: permission,
        onLocationEnabled: () {
          _isLocationSheetShowing = false;
          onLocationEnabled();
        },
        onDismiss: () {
          _isLocationSheetShowing = false;
        },
      );
    },
  ).then((_) {
    // Reset flag when sheet is dismissed
    _isLocationSheetShowing = false;
  });
}

/// Stateful widget for location permission bottom sheet
class _LocationPermissionSheet extends StatefulWidget {
  final bool initialServiceEnabled;
  final LocationPermission initialPermission;
  final VoidCallback onLocationEnabled;
  final VoidCallback onDismiss;

  const _LocationPermissionSheet({
    required this.initialServiceEnabled,
    required this.initialPermission,
    required this.onLocationEnabled,
    required this.onDismiss,
  });

  @override
  State<_LocationPermissionSheet> createState() => _LocationPermissionSheetState();
}

class _LocationPermissionSheetState extends State<_LocationPermissionSheet> with WidgetsBindingObserver {
  bool _serviceEnabled = false;
  LocationPermission _permission = LocationPermission.denied;
  bool _isChecking = false;
  bool _isPolling = false;
  bool _hasCalledCallback = false; // Prevent multiple callbacks

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _serviceEnabled = widget.initialServiceEnabled;
    _permission = widget.initialPermission;
    _checkPermissionStatus();
  }

  @override
  void dispose() {
    _isPolling = false;
    WidgetsBinding.instance.removeObserver(this);
    widget.onDismiss();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // When app resumes (e.g., from settings), check permission again
      _checkPermissionStatus();
    }
  }

  Future<void> _checkPermissionStatus() async {
    if (_isChecking || _hasCalledCallback) return;
    
    setState(() {
      _isChecking = true;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      final permission = await Geolocator.checkPermission();

      if (mounted && !_hasCalledCallback) {
        setState(() {
          _serviceEnabled = serviceEnabled;
          _permission = permission;
        });

        // If both service and permission are granted, close sheet and fetch location
        if (serviceEnabled && 
            (permission == LocationPermission.whileInUse || 
             permission == LocationPermission.always)) {
          _hasCalledCallback = true;
          _isPolling = false; // Stop polling
          
          // Close sheet first, then call callback
          if (mounted && Navigator.canPop(context)) {
            Navigator.pop(context);
          }
          
          // Small delay to ensure sheet is closed before calling callback
          await Future.delayed(const Duration(milliseconds: 100));
          widget.onLocationEnabled();
        }
      }
    } catch (e) {
      // Handle error
    } finally {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }
    }
  }

  Future<void> _handleButtonPress() async {
    if (!_serviceEnabled) {
      // Open location settings
      await Geolocator.openLocationSettings();
      // Start polling for permission changes
      _startPolling();
    } else {
      // Request permission directly
      final newPermission = await Geolocator.requestPermission();
      
      if (mounted) {
        setState(() {
          _permission = newPermission;
        });

        // Check if permission was granted immediately
        if (newPermission == LocationPermission.whileInUse || 
            newPermission == LocationPermission.always) {
          // Small delay to ensure permission is fully processed
          await Future.delayed(const Duration(milliseconds: 300));
          _checkPermissionStatus();
        } else {
          // If not granted yet, start polling (user might grant it)
          _startPolling();
        }
      }
    }
  }

  void _startPolling() {
    if (_isPolling || _hasCalledCallback) return;
    _isPolling = true;
    
    // Poll every 500ms for up to 10 seconds
    int attempts = 0;
    const maxAttempts = 20; // 20 * 500ms = 10 seconds
    
    Future<void> poll() async {
      if (!_isPolling || attempts >= maxAttempts || _hasCalledCallback) {
        _isPolling = false;
        return;
      }
      
      attempts++;
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (mounted && _isPolling && !_hasCalledCallback) {
        await _checkPermissionStatus();
        // Continue polling if permission not granted yet and callback not called
        if (!_hasCalledCallback && _serviceEnabled && 
            _permission != LocationPermission.whileInUse && 
            _permission != LocationPermission.always) {
          poll();
        } else {
          _isPolling = false;
        }
      } else {
        _isPolling = false;
      }
    }
    
    poll();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final buttonLabel = !_serviceEnabled
        ? 'Enable'
        : (_permission == LocationPermission.denied ||
                _permission == LocationPermission.deniedForever)
            ? 'Enable'
            : '';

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
                          child: _isChecking
                              ? const Center(
                                  child: SizedBox(
                                    width: 32,
                                    height: 32,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 3,
                                      color: Color(0xFFE91E63),
                                    ),
                                  ),
                                )
                              : const Icon(
                                  Icons.location_on_rounded,
                                  size: 48,
                                  color: Color(0xFFE91E63),
                                ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          !_serviceEnabled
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
                          !_serviceEnabled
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
                                !_serviceEnabled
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
                          onPressed: _isChecking ? null : _handleButtonPress,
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
                            disabledBackgroundColor: colorScheme.surfaceContainerHighest,
                          ),
                          child: _isChecking
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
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
  }
}

