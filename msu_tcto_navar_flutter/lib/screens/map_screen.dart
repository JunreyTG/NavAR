import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../constants/app_colors.dart';
import '../models/poi_model.dart';
import '../services/api_service.dart';
import '../widgets/brand_header.dart';
import '../widgets/campus_gallery.dart';
import '../widgets/poi_image.dart';
import 'navigation_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, this.apiService});
  final ApiService? apiService;
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final _api = widget.apiService ?? ApiService();
  final _search = TextEditingController();
  final _map = MapController();
  List<Poi> _pois = [];
  bool _loading = true, _mapView = false, _buildings = false, _routing = false;
  String _zone = 'All', _category = 'All';
  String? _error;
  Poi? _selected;
  Position? _position;
  int _request = 0;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    _map.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final pois = await _api.getPois(
          userLat: _position?.latitude, userLng: _position?.longitude);
      if (!mounted || request != _request) return;
      setState(() {
        _pois = pois;
        _loading = false;
      });
    } catch (e) {
      if (mounted && request == _request) {
        setState(() {
          _loading = false;
          _error = e.toString();
        });
      }
    }
  }

  List<Poi> get _filtered {
    final query = _search.text.trim().toLowerCase();
    return _pois
        .where((p) =>
            (_zone == 'All' || p.zone == _zone) &&
            (_category == 'All' || p.category == _category) &&
            '${p.name} ${p.building} ${p.floor} ${p.description}'
                .toLowerCase()
                .contains(query))
        .toList();
  }

  Future<void> _navigate(Poi poi) async {
    if (_routing) return;
    setState(() => _routing = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception('Enable location services to navigate.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Allow location access to start navigation.');
      }
      final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 20)));
      final route = await _api.getRoute(
          startLat: position.latitude,
          startLng: position.longitude,
          destinationId: poi.id);
      if (!mounted) return;
      setState(() {
        _position = position;
        _routing = false;
      });
      await Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => NavigationScreen(
              poi: poi, route: route, initialPosition: position)));
      if (mounted) _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _routing = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  void _showDestination(Poi poi) {
    setState(() => _selected = poi);
    showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (sheet) => SafeArea(
                child: SingleChildScrollView(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                  SizedBox(
                      height: 210,
                      width: double.infinity,
                      child: PoiImage(poi: poi)),
                  Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(poi.zone.toUpperCase(),
                                style: const TextStyle(
                                    color: AppColors.maroon,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1)),
                            const SizedBox(height: 8),
                            Text(poi.name,
                                style: const TextStyle(
                                    fontSize: 24, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 10),
                            Text(poi.description,
                                style: const TextStyle(
                                    color: AppColors.muted, height: 1.5)),
                            const SizedBox(height: 14),
                            Text('${poi.building} · ${poi.floor}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            if (poi.imageSource != null)
                              const Padding(
                                  padding: EdgeInsets.only(top: 10),
                                  child: Text(
                                      'Photo: MSU-TCTO official website',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.muted))),
                            const SizedBox(height: 24),
                            Wrap(spacing: 10, runSpacing: 8, children: [
                              OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.pop(sheet);
                                    setState(() => _mapView = true);
                                    WidgetsBinding.instance
                                        .addPostFrameCallback((_) {
                                      if (mounted) _map.move(poi.position, 18);
                                    });
                                  },
                                  icon: const Icon(Icons.map_outlined),
                                  label: const Text('Show on map')),
                              FilledButton.icon(
                                  onPressed: () {
                                    Navigator.pop(sheet);
                                    _navigate(poi);
                                  },
                                  icon: const Icon(Icons.navigation_outlined),
                                  label: const Text('Navigate'))
                            ]),
                          ])),
                ]))));
  }

  @override
  Widget build(BuildContext context) {
    final pois = _filtered;
    return Scaffold(
        appBar: AppBar(toolbarHeight: 78, title: const BrandHeader(), actions: [
          IconButton(
              tooltip: 'Refresh directory',
              onPressed: _load,
              icon: const Icon(Icons.refresh))
        ]),
        body: Column(children: [
          Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Column(children: [
                TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                        hintText: 'Search buildings, offices…',
                        prefixIcon:
                            const Icon(Icons.search, color: AppColors.maroon),
                        filled: true,
                        fillColor: AppColors.surface,
                        contentPadding: const EdgeInsets.all(14),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: AppColors.line)))),
                const SizedBox(height: 10),
                SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: [
                      for (final zone in [
                        'All',
                        'Main Campus Zone',
                        'Fisheries Zone'
                      ])
                        Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                                label: Text(zone == 'All'
                                    ? 'All zones'
                                    : zone.replaceAll(' Zone', '')),
                                selected: _zone == zone,
                                onSelected: (_) =>
                                    setState(() => _zone = zone)))
                    ])),
                SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: [
                      for (final category in [
                        'All',
                        'Academic Offices',
                        'Administrative Offices'
                      ])
                        Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                                label: Text(category == 'All'
                                    ? 'All offices'
                                    : category.replaceAll(' Offices', '')),
                                selected: _category == category,
                                onSelected: (_) =>
                                    setState(() => _category = category)))
                    ])),
              ])),
          if (!_mapView)
            Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 20,
                    runSpacing: 10,
                    children: [
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Campus gallery',
                                style: TextStyle(
                                    fontSize: 22, fontWeight: FontWeight.w800)),
                            Text(
                                '${pois.length} destination${pois.length == 1 ? '' : 's'} to discover',
                                style: const TextStyle(
                                    color: AppColors.muted, fontSize: 12))
                          ]),
                      SegmentedButton<bool>(
                          showSelectedIcon: false,
                          style: const ButtonStyle(
                              visualDensity: VisualDensity.compact),
                          segments: const [
                            ButtonSegment(
                                value: true, label: Text('Buildings')),
                            ButtonSegment(value: false, label: Text('Offices'))
                          ],
                          selected: {_buildings},
                          onSelectionChanged: (s) =>
                              setState(() => _buildings = s.first))
                    ])),
          Expanded(
              child: Stack(children: [
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_error != null)
              Center(
                  child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.cloud_off,
                            size: 44, color: AppColors.muted),
                        const SizedBox(height: 12),
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton(
                            onPressed: _load, child: const Text('Try again'))
                      ])))
            else if (_mapView)
              _buildMap(pois)
            else
              CampusGallery(
                  pois: pois,
                  buildings: _buildings,
                  onSelect: _showDestination),
            Positioned(
                bottom: 22,
                left: 0,
                right: 0,
                child: Center(
                    child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                            backgroundColor: AppColors.deepMaroon,
                            elevation: 6,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 14)),
                        onPressed: () => setState(() => _mapView = !_mapView),
                        icon: Icon(_mapView
                            ? Icons.photo_library_outlined
                            : Icons.map_outlined),
                        label: Text(_mapView ? 'Gallery view' : 'Map view')))),
            if (_routing)
              Container(
                  color: Colors.black45,
                  alignment: Alignment.center,
                  child: const Card(
                      child: Padding(
                          padding: EdgeInsets.all(24),
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Finding your walking route…')
                          ])))),
          ])),
        ]));
  }

  Widget _buildMap(List<Poi> pois) => FlutterMap(
          mapController: _map,
          options: MapOptions(
              initialCenter:
                  _selected?.position ?? const LatLng(5.0388, 119.7438),
              initialZoom: 17.5,
              minZoom: 15,
              maxZoom: 19.5),
          children: [
            TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'msu_tcto_navar_flutter'),
            if (const bool.fromEnvironment('ENABLE_CAMPUS_OVERLAY'))
              OverlayImageLayer(overlayImages: [
                OverlayImage(
                    bounds: LatLngBounds(const LatLng(5.0360, 119.7425),
                        const LatLng(5.0405, 119.7452)),
                    imageProvider: const AssetImage('assets/msu_map.png'),
                    opacity: .9)
              ]),
            MarkerLayer(markers: [
              for (final poi in pois)
                Marker(
                    point: poi.position,
                    width: 48,
                    height: 48,
                    child: Tooltip(
                        message: poi.name,
                        child: IconButton(
                            onPressed: () => _showDestination(poi),
                            icon: Icon(Icons.location_on,
                                size: _selected?.id == poi.id ? 44 : 35,
                                color: poi.zone.contains('Fisheries')
                                    ? AppColors.fisheries
                                    : AppColors.maroon)))),
              if (_position != null)
                Marker(
                    point: LatLng(_position!.latitude, _position!.longitude),
                    child: const Icon(Icons.my_location, color: Colors.blue))
            ]),
            const RichAttributionWidget(attributions: [
              TextSourceAttribution('OpenStreetMap contributors')
            ]),
          ]);
}
