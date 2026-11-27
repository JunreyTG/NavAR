import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class GpsStabilizationDialog extends StatefulWidget {
  const GpsStabilizationDialog({super.key, required this.onReady});
  final ValueChanged<Position> onReady;
  @override
  State<GpsStabilizationDialog> createState() => _GpsStabilizationDialogState();
}

class _GpsStabilizationDialogState extends State<GpsStabilizationDialog> {
  int _seconds = 0;
  Position? _position;
  String? _error;
  StreamSubscription<Position>? _samples;
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw StateError('Enable location services and try again.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw StateError(
            'Allow precise location access in Settings and try again.');
      }
      if (!mounted) return;
      _samples = Geolocator.getPositionStream(
              locationSettings: const LocationSettings(
                  accuracy: LocationAccuracy.high, distanceFilter: 0))
          .listen((p) {
        if (mounted) setState(() => _position = p);
      },
              onError: (Object e) =>
                  _fail('Unable to sample GPS. Try again outdoors.'));
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) return;
        setState(() => _seconds++);
        if (_seconds == 10) {
          timer.cancel();
          final p = _position;
          if (p == null ||
              !p.accuracy.isFinite ||
              p.accuracy <= 0 ||
              p.accuracy > 15 ||
              DateTime.now().difference(p.timestamp).inSeconds > 15) {
            _fail('GPS is still weak. Move outdoors and try again.');
          } else {
            _samples?.cancel();
            widget.onReady(p);
          }
        }
      });
    } catch (e) {
      _fail(e.toString().replaceFirst('Bad state: ', ''));
    }
  }

  void _fail(String message) {
    _timer?.cancel();
    _samples?.cancel();
    if (mounted) setState(() => _error = message);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _samples?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        backgroundColor: const Color(0xFF720044),
        title: Text('Stabilizing AR... $_seconds/10s',
            style: const TextStyle(color: Colors.white)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(
              _error ??
                  'GPS accuracy: ${_position?.accuracy.toStringAsFixed(1) ?? "--"}m',
              style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 20),
          LinearProgressIndicator(
              value: _seconds / 10,
              color: const Color(0xFFFFB300),
              backgroundColor: Colors.white24),
        ]),
        actions: [
          if (_error != null)
            TextButton(
                onPressed: () {
                  setState(() {
                    _error = null;
                    _seconds = 0;
                    _position = null;
                  });
                  _start();
                },
                child: const Text('Retry',
                    style: TextStyle(color: Color(0xFFFFB300)))),
          TextButton(
              onPressed: () => Navigator.pop(context),
              child:
                  const Text('Cancel', style: TextStyle(color: Colors.white))),
        ],
      );
}
