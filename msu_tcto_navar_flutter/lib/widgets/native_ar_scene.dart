import 'package:campus_ar/campus_ar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../models/poi_model.dart';
import '../services/ar_guidance_math.dart';
import '../services/ar_model.dart';

bool get supportsNativeAr =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

class NativeArScene extends StatefulWidget {
  const NativeArScene(
      {super.key,
      required this.position,
      required this.nextPoint,
      required this.poi,
      required this.onFrame,
      required this.recalibration,
      this.deviceHeading,
      this.waypoints,
      this.arrived = false});
  final Position position;
  final LatLng? nextPoint;
  final Poi poi;
  final ValueChanged<Map<String, dynamic>> onFrame;
  final int recalibration;
  final bool arrived;
  final double? deviceHeading;
  final List<LatLng>? waypoints;
  @override
  State<NativeArScene> createState() => NativeArSceneState();
}

class NativeArSceneState extends State<NativeArScene> {
  MethodChannel? _channel;
  Map<String, dynamic>? _models;
  String? _modelError;
  @override
  void initState() {
    super.initState();
    _loadModel();
  }

  Future<void> _loadModel() async {
    try {
      final models = await Future.wait([
        ArModel.load('assets/models/arrow_3d.gltf'),
        ArModel.load('assets/models/location_pin_3d.gltf'),
      ]);
      if (!mounted) return;
      setState(() => _models = {
            'arrowModel': models[0].primitives,
            'pinModel': models[1].primitives
          });
    } catch (_) {
      if (!mounted) return;
      setState(
          () => _modelError = 'Unable to load AR models. Use the mini-map.');
      widget.onFrame({'tracking': false, 'error': true, 'status': _modelError});
    }
  }

  Map<String, dynamic> get _packet {
    final user = LatLng(widget.position.latitude, widget.position.longitude);
    final next = widget.nextPoint;
    const distance = Distance();
    return {
      'arrived': widget.arrived,
      'lat': user.latitude,
      'lng': user.longitude,
      'accuracy': widget.position.accuracy,
      if (widget.deviceHeading != null) 'deviceHeading': widget.deviceHeading,
      'timestamp': widget.position.timestamp.millisecondsSinceEpoch,
      'bearing':
          next == null ? 0.0 : (distance.bearing(user, next) + 360) % 360,
      'arrows': next == null ? [] : _routeArrows(user, next),
      'destination': {
        'lat': widget.poi.position.latitude,
        'lng': widget.poi.position.longitude
      },
    };
  }

  List<Map<String, double>> _routeArrows(LatLng user, LatLng next) =>
      waypointArrows(widget.waypoints ?? [next, widget.poi.position])
          .map((arrow) => arrow.toJson())
          .toList();

  void _created(int id) {
    _channel = MethodChannel('msutcto/campus_ar/$id');
    _channel!.setMethodCallHandler((call) async {
      if (mounted && call.method == 'frame' && call.arguments is Map) {
        widget.onFrame(Map<String, dynamic>.from(call.arguments as Map));
      }
    });
    _update();
  }

  Future<void> _update() async {
    try {
      await _channel?.invokeMethod<void>('update', _packet);
    } on PlatformException catch (e) {
      if (mounted) {
        widget.onFrame({
          'tracking': false,
          'error': true,
          'status': 'AR unavailable: ${e.message}'
        });
      }
    }
  }

  Future<void> suspend() async {
    try {
      await _channel?.invokeMethod<void>('suspend');
    } on PlatformException {/* Removal still disposes the native view. */}
  }

  @override
  void didUpdateWidget(NativeArScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Native frame callbacks redraw labels, not the geographic input packet.
    if (oldWidget.position != widget.position ||
        oldWidget.nextPoint != widget.nextPoint ||
        oldWidget.deviceHeading != widget.deviceHeading ||
        oldWidget.waypoints != widget.waypoints ||
        oldWidget.arrived != widget.arrived) {
      _update();
    }
    if (oldWidget.recalibration != widget.recalibration) {
      _channel?.invokeMethod<void>('recalibrate');
    }
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_modelError != null) {
      return Center(
          child:
              Text(_modelError!, style: const TextStyle(color: Colors.white)));
    }
    if (_models == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidView(
          viewType: campusArViewType,
          creationParams: {..._packet, ..._models!},
          creationParamsCodec: const StandardMessageCodec(),
          onPlatformViewCreated: _created);
    }
    return UiKitView(
        viewType: campusArViewType,
        creationParams: {..._packet, ..._models!},
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: _created);
  }
}
