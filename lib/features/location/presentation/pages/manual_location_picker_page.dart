import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:part_time_pal_2/config/di/injection.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_state.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';
import 'package:part_time_pal_2/features/location/domain/usecases/save_user_location_usecase.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_bloc.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_event.dart';

/// Page for manually selecting a location on a map.
class ManualLocationPickerPage extends StatefulWidget {
  const ManualLocationPickerPage({super.key});

  @override
  State<ManualLocationPickerPage> createState() =>
      _ManualLocationPickerPageState();
}

class _ManualLocationPickerPageState extends State<ManualLocationPickerPage> {
  GoogleMapController? _mapController;
  LatLng _selectedLocation = const LatLng(
    28.6139,
    77.2090,
  ); // Default: Delhi, India
  final Set<Marker> _markers = {};
  bool _isSaving = false;
  late final SaveUserLocationUseCase _saveUserLocationUseCase;

  @override
  void initState() {
    super.initState();
    _saveUserLocationUseCase = getIt<SaveUserLocationUseCase>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pick Location'),
        backgroundColor: const Color(0xFF6D6FFD),
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: _isSaving ? null : () async {
              // Get authenticated user
              final authState = context.read<AuthBloc>().state;
              if (authState is! Authenticated) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('You must be logged in to save location'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              setState(() {
                _isSaving = true;
              });

              // Create location entity
              final location = LocationEntity(
                latitude: _selectedLocation.latitude,
                longitude: _selectedLocation.longitude,
                timestamp: DateTime.now(),
              );

              // Save location to Firestore
              final result = await _saveUserLocationUseCase(
                authState.user.id,
                location,
              );

              if (mounted) {
                setState(() {
                  _isSaving = false;
                });

                result.fold(
                  (failure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Failed to save location: ${failure.message}'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  },
                  (_) {
                    // Add event to LocationBloc with location
                    context.read<LocationBloc>().add(
                      ManualLocationSelected(
                        latitude: _selectedLocation.latitude,
                        longitude: _selectedLocation.longitude,
                      ),
                    );
                    // Go back to previous page with success
                    context.pop(true);
                  },
                );
              }
            },
            child: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    'Confirm',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _selectedLocation,
              zoom: 14.0,
            ),
            onMapCreated: (controller) {
              _mapController = controller;
            },
            onTap: (LatLng position) {
              setState(() {
                _selectedLocation = position;
                _markers.clear();
                _markers.add(
                  Marker(
                    markerId: const MarkerId('selected_location'),
                    position: position,
                    infoWindow: InfoWindow(
                      title: 'Selected Location',
                      snippet:
                          'Lat: ${position.latitude.toStringAsFixed(4)}, Lon: ${position.longitude.toStringAsFixed(4)}',
                    ),
                  ),
                );
              });
            },
            markers: _markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: true,
          ),

          // Info card at bottom
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Tap on the map to select a location',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Lat: ${_selectedLocation.latitude.toStringAsFixed(6)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    Text(
                      'Lon: ${_selectedLocation.longitude.toStringAsFixed(6)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}
