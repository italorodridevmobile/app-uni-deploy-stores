import 'package:app_colabora_unimedjp/app/services/config.service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../../../config/colors/colors.dart';

class MapsViewComponents extends StatelessWidget {
  final LatLng initialCenter;
  final double initialZoom;
  final double height;
  final List<LatLng> markers;
  final bool showZoomControls;
  final Function(LatLng)? onTap;

  const MapsViewComponents({
    super.key,
    required this.initialCenter,
    this.initialZoom = 13,
    this.height = 300,
    this.markers = const [],
    this.showZoomControls = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final mapController = MapController();

    return SizedBox(
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            FlutterMap(
              mapController: mapController,
              options: MapOptions(
                initialCenter: initialCenter,
                initialZoom: initialZoom,
                onTap: (tapPosition, point) {
                  onTap?.call(point);
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName:
                      Get.find<ConfigService>().packageName.value,
                ),
                MarkerLayer(
                  markers: markers.map((point) {
                    return Marker(
                      point: point,
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.location_on,
                        color: AppColor.pantone348C,
                        size: 40,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),

            if (showZoomControls)
              Positioned(
                right: 12,
                bottom: 12,
                child: Column(
                  children: [
                    FloatingActionButton.small(
                      heroTag: 'map_zoom_in',
                      onPressed: () {
                        mapController.move(
                          mapController.camera.center,
                          mapController.camera.zoom + 1,
                        );
                      },
                      child: const Icon(Icons.add),
                    ),
                    const SizedBox(height: 8),
                    FloatingActionButton.small(
                      heroTag: 'map_zoom_out',
                      onPressed: () {
                        mapController.move(
                          mapController.camera.center,
                          mapController.camera.zoom - 1,
                        );
                      },
                      child: const Icon(Icons.remove),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
