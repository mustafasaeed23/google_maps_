import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Flutter Map', home: const MapSample());
  }
}

class MapSample extends StatefulWidget {
  const MapSample({super.key});

  @override
  State<MapSample> createState() => _MapSampleState();
}

class _MapSampleState extends State<MapSample> {
  final Completer<GoogleMapController> _controller = Completer();

  static const CameraPosition _initialCamera = CameraPosition(
    target: LatLng(31.213049150942677, 29.9339061705647),
    zoom: 14.5,
  );

  final Set<Marker> _markers = {};
  StreamSubscription<Position>? positionStream;
  bool isPermissionGranted = false;
  LatLng? _currentLocation;

  @override
  void initState() {
    super.initState();
    _loadMarkers();
    _checkPermissionRequest();
  }

  Future<void> _loadMarkers() async {
    final customIcon = await _customIcon();

    setState(() {
      _markers.addAll({
        Marker(
          markerId: const MarkerId('marker_1'),
          position: const LatLng(31.185750132401612, 29.907704788887514),
          infoWindow: const InfoWindow(title: 'Karmous', snippet: 'Alexandria'),
          icon: customIcon,
        ),
        Marker(
          markerId: const MarkerId('marker_2'),
          position: const LatLng(31.211671024009153, 29.928600938968724),
          infoWindow: const InfoWindow(
            title: 'Al Ibrahimiya',
            snippet: 'Alexandria',
          ),
          icon: customIcon,
        ),
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GoogleMap(
        initialCameraPosition: _initialCamera,
        markers: _markers,
        onMapCreated: (controller) async {
          _controller.complete(controller);
          await _setMapStyle();
        },
        myLocationButtonEnabled: isPermissionGranted,
        myLocationEnabled: isPermissionGranted,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _moveToCairo,
        child: const Icon(Icons.location_on),
      ),
    );
  }

  /// التحرك للقاهرة
  Future<void> _moveToCairo() async {
    final controller = await _controller.future;
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        const CameraPosition(
          zoom: 12,
          target: LatLng(29.95995702989299, 31.25907517261651),
        ),
      ),
    );
  }

  /// Map Style
  Future<void> _setMapStyle() async {
    final style = await DefaultAssetBundle.of(
      context,
    ).loadString('assets/jsons/map_style.json');
    (await _controller.future).setMapStyle(style);
  }

  /// Custom Marker Icon
  Future<BitmapDescriptor> _customIcon() async {
    return BitmapDescriptor.asset(
      const ImageConfiguration(size: Size(48, 48)),
      'assets/icons/marker_icon.png',
    );
  }

  _checkPermissionRequest() async {
    PermissionStatus status = await Permission.location.request();
    if (status.isGranted) {
      setState(() {
        isPermissionGranted = true;
      });
      _getUserLocation();
    } else {
      // show Dialog
    }
  }

  void _getUserLocation() async {
    if (!isPermissionGranted) {
      return;
    }
    Position position = await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
      ),
    );
    setState(() {
      _currentLocation = LatLng(position.latitude, position.longitude);
      print("_currentLocation: $_currentLocation");
    });
    // tracking
    if (_currentLocation == null) return;
    final controller = await _controller.future;
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(zoom: 14, target: _currentLocation!),
      ),
    );
  }
}
