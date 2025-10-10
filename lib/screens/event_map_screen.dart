import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'dart:convert';
import 'dart:math' as math; // ✅ sửa ở đây
import '../models/event.dart';
import '../models/user_model.dart';
import 'event_detail_screen.dart';


class EventMapScreen extends StatefulWidget {
  final List<Event> events;
  final User currentUser;

  const EventMapScreen({
    super.key,
    required this.events,
    required this.currentUser,
  });

  @override
  State<EventMapScreen> createState() => _EventMapScreenState();
}

class _EventMapScreenState extends State<EventMapScreen> {
  MapLibreMapController? mapController;

  LatLng get _initialLatLng => widget.events.isNotEmpty &&
          widget.events.first.latitude != null &&
          widget.events.first.longitude != null
      ? LatLng(widget.events.first.latitude!, widget.events.first.longitude!)
      : const LatLng(16.0471, 108.2068); // Đà Nẵng

  final List<String> _provinceColors = [
    "#FF0000", "#008000", "#0000FF", "#800080", "#FFA500", "#008B8B",
    "#DC143C", "#00CED1", "#006400", "#FF1493", "#DAA520", "#4169E1",
    "#FF69B4", "#B22222", "#8B4513", "#2E8B57",
  ];

  @override
  void dispose() {
    mapController?.onSymbolTapped.remove(_onSymbolTapped);
    super.dispose();
  }

  // 🗺️ Khi bản đồ khởi tạo
  Future<void> _onMapCreated(MapLibreMapController controller) async {
    mapController = controller;

    await _addProvinceBoundaries(controller);
    await _addProvinceLabels(controller);
    await Future.delayed(const Duration(milliseconds: 300));
    await _addEventMarkers(controller);

    controller.onSymbolTapped.add(_onSymbolTapped);
  }

  // 🎯 Khi click vào marker → đi ngay đến trang chi tiết
  void _onSymbolTapped(Symbol symbol) {
    final event = symbol.data?['event'] as Event?;
    if (event == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EventDetailScreen(
          event: event,
          currentUser: widget.currentUser,
        ),
      ),
    );
  }

  // 📍 Khi click ra ngoài bản đồ (không làm gì)
    void _onMapClick(math.Point<double> point, LatLng coordinates) {}

  // 🖼️ Resize icon marker
  Future<Uint8List> loadAndResizeImage(String assetPath, {int size = 64}) async {
    final ByteData data = await rootBundle.load(assetPath);
    final Uint8List bytes = data.buffer.asUint8List();
    final ui.Codec codec =
        await ui.instantiateImageCodec(bytes, targetWidth: size, targetHeight: size);
    final ui.FrameInfo fi = await codec.getNextFrame();
    final ByteData? resizedData =
        await fi.image.toByteData(format: ui.ImageByteFormat.png);
    return resizedData!.buffer.asUint8List();
  }

  // 🗺️ Lớp ranh giới tỉnh (chỉ viền màu)
  Future<void> _addProvinceBoundaries(MapLibreMapController controller) async {
    final tinhData = await rootBundle.loadString('assets/geo/diaphantinh.geojson');
    final tinhGeo = jsonDecode(tinhData);

    final coloredFeatures = (tinhGeo['features'] as List).asMap().entries.map((entry) {
      final f = entry.value;
      final color = _provinceColors[entry.key % _provinceColors.length];
      f['properties']['color'] = color;
      return f;
    }).toList();

    await controller.addSource(
      "tinh",
      GeojsonSourceProperties(data: {"type": "FeatureCollection", "features": coloredFeatures}),
    );

    await controller.addLineLayer(
      "tinh",
      "tinh-line",
      const LineLayerProperties(
        lineColor: ["get", "color"],
        lineWidth: 1.6,
        lineOpacity: 0.9,
      ),
    );
  }

  // 🏷️ Thêm tên tỉnh
  Future<void> _addProvinceLabels(MapLibreMapController controller) async {
    final tinhData = await rootBundle.loadString('assets/geo/diaphantinh.geojson');
    final tinhGeo = jsonDecode(tinhData);

    final features = <Map<String, dynamic>>[];
    final seen = <String>{};

    for (var f in tinhGeo['features']) {
      final name = f['properties']['ten_tinh'];
      if (name == null || seen.contains(name)) continue;
      seen.add(name);

      List coords;
      if (f['geometry']['type'] == 'Polygon') {
        coords = f['geometry']['coordinates'][0];
      } else if (f['geometry']['type'] == 'MultiPolygon') {
        coords = f['geometry']['coordinates'][0][0];
      } else {
        continue;
      }

      double lat = 0, lng = 0;
      for (var c in coords) {
        lng += c[0];
        lat += c[1];
      }
      lat /= coords.length;
      lng /= coords.length;

      features.add({
        "type": "Feature",
        "geometry": {"type": "Point", "coordinates": [lng, lat]},
        "properties": {"ten_tinh": name},
      });
    }

    await controller.addSource(
      "tinh_labels",
      GeojsonSourceProperties(
        data: {"type": "FeatureCollection", "features": features},
      ),
    );

    await controller.addSymbolLayer(
      "tinh_labels",
      "tinh-labels-layer",
      const SymbolLayerProperties(
        textField: ["get", "ten_tinh"],
        textSize: 13,
        textColor: "#000000",
        textHaloColor: "#FFFFFF",
        textHaloWidth: 1.5,
        textAnchor: "center",
        textAllowOverlap: true,
      ),
    );
  }

  // 📍 Marker sự kiện
  Future<void> _addEventMarkers(MapLibreMapController controller) async {
    final Uint8List markerIcon =
        await loadAndResizeImage('assets/images_date/marker.png', size: 80);
    await controller.addImage('event_marker', markerIcon);

    for (var e in widget.events) {
      if (e.latitude == null || e.longitude == null) continue;

      await controller.addSymbol(
        SymbolOptions(
          geometry: LatLng(e.latitude!, e.longitude!),
          iconImage: 'event_marker',
          iconSize: 1.1,
          textField: e.title,
          textOffset: const Offset(0, 1.8),
          textSize: 13,
          textColor: "#B22222",
          textHaloColor: "#FFFFFF",
          textHaloWidth: 2.5,
          textAnchor: "top",
        ),
        {'event': e},
      );
    }
  }

  // 🔄 Recenter bản đồ
  void _recenterMap() {
    mapController?.animateCamera(CameraUpdate.newLatLngZoom(_initialLatLng, 5));
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('historical_event_map')),
        backgroundColor: Colors.blue.shade800,
      ),
      body: Stack(
        children: [
          MapLibreMap(
            styleString: "https://demotiles.maplibre.org/style.json",
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(target: _initialLatLng, zoom: 5.3),
            compassEnabled: true,
            onMapClick: _onMapClick,
          ),
          Positioned(
            right: 10,
            bottom: 30,
            child: FloatingActionButton(
              heroTag: 'recenterFab',
              onPressed: _recenterMap,
              backgroundColor: Colors.white,
              foregroundColor: Colors.blue.shade800,
              mini: true,
              tooltip: tr('recenter_map'),
              child: const Icon(Icons.location_searching),
            ),
          ),
        ],
      ),
    );
  }
}
