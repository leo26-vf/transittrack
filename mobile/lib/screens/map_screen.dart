import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapScreen extends StatelessWidget {
  final String token;
  const MapScreen({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    final vehicles = [
      {"name": "DJ-001-A", "lat": 11.5892, "lng": 43.1456, "speed": 60},
      {"name": "DJ-002-B", "lat": 11.5750, "lng": 43.1300, "speed": 0},
      {"name": "DJ-003-C", "lat": 11.5950, "lng": 43.1550, "speed": 45},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0C2340),
        title: const Text(
          "Carte GPS Live",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF1D9E75).withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.circle,
                    color: Color(0xFF1D9E75), size: 8),
                SizedBox(width: 4),
                Text("Live",
                    style: TextStyle(color: Color(0xFF1D9E75))),
              ],
            ),
          ),
        ],
      ),
      body: FlutterMap(
        options: const MapOptions(
          initialCenter: LatLng(11.5892, 43.1456),
          initialZoom: 13,
        ),
        children: [
          TileLayer(
            urlTemplate:
                "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
            userAgentPackageName: "com.hatech.transittrack",
          ),
          MarkerLayer(
            markers: vehicles.map((v) {
              final online = (v["speed"] as int) > 0;
              return Marker(
                point: LatLng(
                  v["lat"] as double,
                  v["lng"] as double,
                ),
                width: 70,
                height: 70,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: online
                            ? const Color(0xFF1D9E75)
                            : Colors.grey,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: (online
                                    ? const Color(0xFF1D9E75)
                                    : Colors.grey)
                                .withOpacity(0.4),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.local_shipping,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0C2340),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        v["name"] as String,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}