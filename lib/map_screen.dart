import 'dart:async';

import 'package:flutter/material.dart';
import 'package:free_map/free_map.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart';

import 'models/hotel_model.dart';
import 'services/hotel_service.dart';

class MapScreen extends StatefulWidget {
  final HotelService? hotelService;
  final bool enableTiles;

  const MapScreen({super.key, this.hotelService, this.enableTiles = true});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final MapController _map;

  late final HotelService _hotelService = widget.hotelService ?? HotelService();

  final TextEditingController _searchController = TextEditingController();

  final String mapTilerKey = dotenv.env['MAPTILER_KEY'] ?? '';

  static const LatLng fcSitLocation = LatLng(
    1.468368743608616,
    110.42900987116514,
  );

  bool _isSearching = false;
  bool _isLocating = false;

  // Stores the latest GPS location so its marker stays visible on the map.
  LatLng? _currentLocation;
  LatLng? _searchedPlace;

  @override
  void initState() {
    super.initState();
    _map = MapController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _map.dispose();
    super.dispose();
  }

  // ==========================================
  // SEARCH PLACE BY NAME
  // ==========================================

  Future<void> _searchPlace() async {
    final place = _searchController.text.trim();

    if (place.isEmpty) {
      _showMessage('Please enter a place name.');
      return;
    }

    setState(() => _isSearching = true);

    try {
      final geo = await FmService().getGeocode(address: place);

      final lat = geo?.lat;
      final lng = geo?.lng;

      if (lat == null || lng == null) {
        _showMessage('Place not found. Try another name.');
        return;
      }

      final found = await FmService().getAddress(lat: lat, lng: lng);

      if (!mounted) return;

      if (found == null) {
        _showMessage('Unable to retrieve the place address.');
        return;
      }

      final searchedPlace = LatLng(found.lat, found.lng);
      setState(() => _searchedPlace = searchedPlace);
      _map.move(searchedPlace, 16);

      _showMessage('Found: ${found.address}');
    } catch (e) {
      if (!mounted) return;

      _showMessage('Search failed. Please try again.');
      debugPrint('Place search error: $e');
    } finally {
      if (mounted) {
        setState(() => _isSearching = false);
      }
    }
  }

  // ==========================================
  // CHECK LOCATION PERMISSION AND GET GPS
  // ==========================================

  Future<Position?> _getPosition() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();

      if (!enabled) {
        _showMessage('Please enable Location on your emulator.');
        return null;
      }

      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        _showMessage(
          'Location permission is blocked. Enable it in your device settings.',
        );
        return null;
      }

      if (permission == LocationPermission.denied) {
        _showMessage('Location permission is not granted.');
        return null;
      }

      // Ask for a fresh fix first. A last-known fix can be old or point to a
      // different place, which makes Locate me appear not to work.
      try {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 30),
          ),
        );

        debugPrint(
          'New GPS location: ${position.latitude}, ${position.longitude}',
        );
        return position;
      } on LocationServiceDisabledException {
        _showMessage('Location services are off. Turn on GPS and try again.');
        return null;
      } on PermissionDeniedException {
        _showMessage('Location permission is not granted.');
        return null;
      } on TimeoutException {
        // Some emulators cannot obtain a fresh fix until a mock location is
        // set. Use the cached fix as a fallback when available.
        final lastPosition = await Geolocator.getLastKnownPosition();
        if (lastPosition != null) {
          _showMessage('Using the last known location.');
          return lastPosition;
        }
        _showMessage(
          'Could not get a GPS fix. Enable location and set an emulator location.',
        );
        return null;
      }
    } catch (e) {
      debugPrint('GET POSITION ERROR: $e');
      _showMessage('Unable to locate: $e');
      return null;
    }
  }

  // ==========================================
  // LOCATE USER
  // ==========================================

  Future<void> _locateMe() async {
    setState(() => _isLocating = true);

    try {
      // Get user's current GPS position
      final position = await _getPosition();

      if (!mounted || position == null) return;

      // Save the user's current location so the blue marker is displayed.
      final userLocation = LatLng(position.latitude, position.longitude);

      setState(() {
        _currentLocation = userLocation;
      });

      // Move map to user's current location.
      _map.move(userLocation, 16);

      // Find and display the nearest hotel.
      await _findNearestHotel(position);
    } catch (e) {
      if (!mounted) return;

      _showMessage('Unable to get your current location. Please try again.');

      debugPrint('GPS error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLocating = false);
      }
    }
  }

  Future<void> _findNearestHotel(Position position) async {
    try {
      // Get hotels from Firestore
      final hotels = await _hotelService.getHotels().first;

      if (!mounted) return;

      if (hotels.isEmpty) {
        _showMessage('No hotels available to find nearby.');
        return;
      }

      HotelModel? nearestHotel;
      double shortestDistance = double.infinity;

      // Calculate distance to each hotel
      for (final hotel in hotels) {
        final distance = Geolocator.distanceBetween(
          position.latitude,
          position.longitude,
          hotel.latitude,
          hotel.longitude,
        );

        if (distance < shortestDistance) {
          shortestDistance = distance;
          nearestHotel = hotel;
        }
      }

      if (!mounted || nearestHotel == null) return;

      final distanceInKm = shortestDistance / 1000;

      _showMessage(
        'Nearest hotel: ${nearestHotel.name} '
        '(${distanceInKm.toStringAsFixed(2)} km away)',
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage('Unable to find the nearest hotel.');
      debugPrint('Nearest hotel error: $e');
    }
  }

  // ==========================================
  // SHOW MESSAGE
  // ==========================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
    );
  }

  // ==========================================
  // SHOW HOTEL DETAILS
  // ==========================================

  void _showHotelDetails(HotelModel hotel) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hotel.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                // Hotel address
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: Color(0xFF0878D1),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(hotel.address)),
                  ],
                ),

                const SizedBox(height: 16),

                const Divider(),

                // Latitude
                Row(
                  children: [
                    const Icon(
                      Icons.explore_outlined,
                      color: Color(0xFF0878D1),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Latitude:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: SelectableText(hotel.latitude.toString())),
                  ],
                ),

                const SizedBox(height: 12),

                // Longitude
                Row(
                  children: [
                    const Icon(
                      Icons.explore_outlined,
                      color: Color(0xFF0878D1),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Longitude:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: SelectableText(hotel.longitude.toString())),
                  ],
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);

                      _map.move(LatLng(hotel.latitude, hotel.longitude), 17);
                    },
                    icon: const Icon(Icons.map),
                    label: const Text('View on Map'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0878D1),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // FCSIT MARKER
  // ==========================================

  Widget _fcSitMarker() {
    return MarkerLayer(
      markers: [
        Marker(
          point: fcSitLocation,
          width: 160,
          height: 90,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 4),
                  ],
                ),
                child: const Text(
                  'FCSIT - UNIMAS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF0878D1),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Icon(
                Icons.location_pin,
                color: Color(0xFF0878D1),
                size: 40,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // CURRENT LOCATION MARKER
  // ==========================================

  Widget _currentLocationMarker() {
    if (_currentLocation == null) {
      return const SizedBox.shrink();
    }

    return MarkerLayer(
      markers: [
        Marker(
          point: _currentLocation!,
          width: 60,
          height: 60,
          child: const Icon(
            Icons.my_location,
            color: Color(0xFF0878D1),
            size: 45,
            shadows: [Shadow(color: Colors.white, blurRadius: 8)],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // SEARCH RESULT MARKER
  // ==========================================

  Widget _searchedPlaceMarker() {
    final searchedPlace = _searchedPlace;
    if (searchedPlace == null) {
      return const SizedBox.shrink();
    }

    return MarkerLayer(
      markers: [
        Marker(
          point: searchedPlace,
          width: 130,
          height: 80,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 4),
                  ],
                ),
                child: const Text(
                  'Search result',
                  style: TextStyle(
                    color: Color(0xFFD32F2F),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Icon(
                Icons.location_pin,
                color: Color(0xFFD32F2F),
                size: 46,
                shadows: [Shadow(color: Colors.white, blurRadius: 5)],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // HOTEL MARKERS
  // ==========================================

  Widget _hotelMarkers(List<HotelModel> hotels) {
    return MarkerLayer(
      markers: hotels.map((hotel) {
        return Marker(
          point: LatLng(hotel.latitude, hotel.longitude),
          width: 120,
          height: 75,
          child: GestureDetector(
            onTap: () => _showHotelDetails(hotel),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.location_on, color: Colors.red, size: 38),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 4),
                    ],
                  ),
                  child: Text(
                    hotel.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ==========================================
  // MAP CONTROLS
  // ==========================================

  Widget _mapControls() {
    return Positioned(
      top: 85,
      left: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Tooltip(
            message: 'Move map to FCSIT',
            child: ElevatedButton.icon(
              onPressed: () {
                _map.move(fcSitLocation, 17);
                _showMessage('Moving to FCSIT, UNIMAS.');
              },
              icon: const Icon(Icons.school),
              label: const Text('Go to FCSIT'),
            ),
          ),

          const SizedBox(height: 8),

          Tooltip(
            message: 'Zoom in on the map',
            child: ElevatedButton.icon(
              onPressed: () {
                _map.move(_map.camera.center, _map.camera.zoom + 1);
              },
              icon: const Icon(Icons.zoom_in),
              label: const Text('Zoom in'),
            ),
          ),

          const SizedBox(height: 8),

          Tooltip(
            message: 'Rotate the map by 45 degrees',
            child: ElevatedButton.icon(
              onPressed: () {
                _map.rotate(_map.camera.rotation + 45);
              },
              icon: const Icon(Icons.rotate_right),
              label: const Text('Rotate 45°'),
            ),
          ),

          const SizedBox(height: 8),

          Tooltip(
            message: 'Find my current location',
            child: ElevatedButton.icon(
              onPressed: _isLocating ? null : _locateMe,
              icon: _isLocating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location),
              label: Text(_isLocating ? 'Locating...' : 'Locate me'),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SEARCH BAR
  // ==========================================

  Widget _searchBar() {
    return Positioned(
      top: 12,
      left: 12,
      right: 12,
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: [
              const Icon(Icons.search, color: Color(0xFF0878D1)),
              const SizedBox(width: 8),

              Expanded(
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'Search a place by name',
                    border: InputBorder.none,
                  ),
                  onSubmitted: (_) => _searchPlace(),
                ),
              ),

              IconButton(
                onPressed: _isSearching ? null : _searchPlace,
                icon: _isSearching
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search, color: Color(0xFF0878D1)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotel Map'),
        backgroundColor: const Color(0xFF0878D1),
        foregroundColor: Colors.white,
      ),

      body: StreamBuilder<List<HotelModel>>(
        stream: _hotelService.getHotels(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Unable to load hotels.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final hotels = snapshot.data ?? [];

          return Stack(
            children: [
              FlutterMap(
                mapController: _map,
                options: const MapOptions(
                  initialCenter: fcSitLocation,
                  initialZoom: 15,
                  minZoom: 5,
                  maxZoom: 20,
                ),

                children: [
                  if (widget.enableTiles)
                    TileLayer(
                      urlTemplate:
                          'https://api.maptiler.com/maps/'
                          'openstreetmap/{z}/{x}/{y}.jpg'
                          '?key=$mapTilerKey',
                      userAgentPackageName: 'com.example.hotel_reservation_app',
                    ),

                  // FCSIT marker
                  _fcSitMarker(),

                  // Hotel markers from Firestore (tap a marker for details).
                  if (hotels.isNotEmpty) _hotelMarkers(hotels),

                  // Blue marker showing the user's latest GPS location.
                  _currentLocationMarker(),

                  // Red marker showing the place returned by the last search.
                  _searchedPlaceMarker(),
                ],
              ),

              _searchBar(),
              _mapControls(),

              if (snapshot.connectionState == ConnectionState.waiting)
                const Positioned(
                  bottom: 20,
                  left: 20,
                  right: 20,
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 10),
                          Text('Loading hotels...'),
                        ],
                      ),
                    ),
                  ),
                ),

              if (snapshot.connectionState != ConnectionState.waiting &&
                  !snapshot.hasError &&
                  hotels.isEmpty)
                const Positioned(
                  bottom: 20,
                  left: 20,
                  right: 20,
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        'No hotels available yet.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
