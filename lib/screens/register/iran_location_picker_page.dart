import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_osm_plugin/flutter_osm_plugin.dart' hide MapController; // برای GeoPoint
import 'package:latlong2/latlong.dart';

class IranLocationPickerPage extends StatefulWidget {
  final GeoPoint initialPosition;
  final String title;

  const IranLocationPickerPage({
    super.key,
    required this.initialPosition,
    this.title = 'موقعیت مکانی',
  });

  @override
  State<IranLocationPickerPage> createState() => _IranLocationPickerPageState();
}

class _IranLocationPickerPageState extends State<IranLocationPickerPage> {
  late final MapController _mapController;
  late LatLng _selectedLatLng;

  // این URL را بر اساس لایه/سرور کاشی مجاز پروژه تغییر میدهیم
  static const String _tileUrlTemplate = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _selectedLatLng = LatLng(
      widget.initialPosition.latitude,
      widget.initialPosition.longitude,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedLatLng,
              initialZoom: 15,
              minZoom: 5,
              maxZoom: 18,
              onPositionChanged: (camera, hasGesture) {
                _selectedLatLng = camera.center!;
              },
            ),
            children: [
              TileLayer(
                urlTemplate: _tileUrlTemplate,
                userAgentPackageName: 'com.example.your_app',
              ),
            ],
          ),
          // پین ثابت در مرکز صفحه برای انتخاب دقیق‌تر و رابط کاربری بهتر
          const IgnorePointer(
            child: Center(
              child: Icon(
                Icons.location_pin,
                size: 44,
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop<GeoPoint?>(null),
                  child: const Text('لغو'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    final picked = GeoPoint(
                      latitude: _selectedLatLng.latitude,
                      longitude: _selectedLatLng.longitude,
                    );
                    Navigator.of(context).pop<GeoPoint?>(picked);
                  },
                  child: const Text('انتخاب'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}