import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import '../models/event.dart';
import 'event_detail_screen.dart';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';


class EventMapScreen extends StatefulWidget {
  final List<Event> events; // ✅ danh sách sự kiện truyền vào

  const EventMapScreen({super.key, required this.events});

  @override
  State<EventMapScreen> createState() => _EventMapScreenState();
}

class _EventMapScreenState extends State<EventMapScreen> {
  MaplibreMapController? mapController;

void _onMapCreated(MaplibreMapController controller) async {
  mapController = controller;

  mapController!.onSymbolTapped.add((symbol) {
    final event = symbol.data?['event'] as Event?;
    if (event != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EventDetailScreen(event: event),
        ),
      );
    }
  });

  for (var event in widget.events) {
    if (event.latitude != null && event.longitude != null) {
      String iconName = "event_${event.eventId ?? event.title}";

      try {
        if (event.imageFile != null && event.imageFile!.isNotEmpty) {
          final Uint8List resizedIcon =
              await loadAndResizeImage(event.imageFile!, size: 64);
          await mapController!.addImage(iconName, resizedIcon);
        } else {
          iconName = "marker-15"; // fallback mặc định
        }
      } catch (e) {
        debugPrint("Không load được ảnh: ${event.imageFile}, dùng icon mặc định");
        iconName = "marker-15";
      }

      await mapController!.addSymbol(
        SymbolOptions(
          geometry: LatLng(event.latitude!, event.longitude!),
          iconImage: iconName,
          iconSize: 1.0, // giữ tỉ lệ, vì mình đã resize trước rồi
        ),
        {"event": event},
      );
    }
  }
}

Future<Uint8List> loadAndResizeImage(String assetPath, {int size = 64}) async {
  final ByteData data = await rootBundle.load(assetPath);
  final Uint8List bytes = data.buffer.asUint8List();

  final ui.Codec codec = await ui.instantiateImageCodec(
    bytes,
    targetWidth: size,
    targetHeight: size,
  );
  final ui.FrameInfo fi = await codec.getNextFrame();
  final ByteData? resizedData =
      await fi.image.toByteData(format: ui.ImageByteFormat.png);
  return resizedData!.buffer.asUint8List();
}


  @override
  Widget build(BuildContext context) {
    // Nếu có sự kiện thì focus vào sự kiện đầu tiên, nếu không thì để ở VN
    final initialLatLng = widget.events.isNotEmpty &&
            widget.events.first.latitude != null &&
            widget.events.first.longitude != null
        ? LatLng(widget.events.first.latitude!, widget.events.first.longitude!)
        : const LatLng(16.0471, 108.2068); // Đà Nẵng

    return Scaffold(
      appBar: AppBar(title: const Text("Bản đồ sự kiện")),
      body: MaplibreMap(
        styleString: "https://demotiles.maplibre.org/style.json",
        onMapCreated: _onMapCreated,
        initialCameraPosition: CameraPosition(
          target: initialLatLng,
          zoom: 5,
        ),
      ),
    );
  }
}
