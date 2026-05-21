import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'map_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String token;
  const DashboardScreen({super.key, required this.token});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List _vehicles = [];
  bool _loading  = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  Future<void> _loadVehicles() async {
    setState(() {
      _loading = true;
      _error   = null;
    });

    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/api/vehicles/'),
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Content-Type':  'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _vehicles = data['results'] ?? data;
          _loading  = false;
        });
      } else {
        setState(() {
          _error   = "Erreur chargement véhicules (${response.statusCode})";
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error   = "Impossible de contacter le serveur";
        _loading = false;
      });
    }
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final total  = _vehicles.length;
    final online = _vehicles.where((v) =>
        v['tracker'] != null &&
        v['tracker']['is_online'] == true).length;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0C2340),
        automaticallyImplyLeading: false,
        title: const Row(
          children: [
            Icon(Icons.location_on,
                color: Color(0xFF1D9E75), size: 20),
            SizedBox(width: 8),
            Text("TransitTrack",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadVehicles,
            tooltip: "Actualiser",
          ),
          IconButton(
            icon: const Icon(Icons.map, color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MapScreen(token: widget.token),
              ),
            ),
            tooltip: "Carte GPS",
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
            tooltip: "Déconnexion",
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadVehicles,
        color: const Color(0xFF185FA5),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Titre ──────────────────────────────
              const Text("Vue d'ensemble",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),

              // ── Stats ──────────────────────────────
              Row(
                children: [
                  _StatCard("Total", "$total",
                      Icons.directions_car,
                      const Color(0xFF185FA5)),
                  const SizedBox(width: 10),
                  _StatCard("En ligne", "$online",
                      Icons.wifi,
                      const Color(0xFF1D9E75)),
                  const SizedBox(width: 10),
                  _StatCard("Hors ligne", "${total - online}",
                      Icons.wifi_off,
                      const Color(0xFFEF9F27)),
                ],
              ),
              const SizedBox(height: 20),

              // ── Bouton carte GPS ───────────────────
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MapScreen(token: widget.token),
                  ),
                ),
                child: Container(
                  width: double.infinity,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF0C2340),
                        Color(0xFF185FA5),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.map, color: Colors.white, size: 40),
                      SizedBox(width: 16),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Carte GPS Live",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "Voir les véhicules en temps réel",
                            style: TextStyle(
                              color: Color(0xFF8AAFCF),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Liste véhicules ────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Véhicules",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text("$total véhicule(s)",
                    style: const TextStyle(
                      color: Color(0xFF8AAFCF),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Chargement
              if (_loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(
                      color: Color(0xFF185FA5),
                    ),
                  ),
                ),

              // Erreur
              if (_error != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.redAccent),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error, color: Colors.redAccent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(_error!,
                          style: const TextStyle(
                              color: Colors.redAccent),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh,
                            color: Colors.redAccent),
                        onPressed: _loadVehicles,
                      ),
                    ],
                  ),
                ),

              // Véhicules depuis API
              if (!_loading && _error == null)
                ..._vehicles.map((v) => _VehicleCard(v)).toList(),

              // Aucun véhicule
              if (!_loading && _error == null && _vehicles.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A3A5C),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.directions_car,
                          color: Color(0xFF8AAFCF), size: 48),
                      SizedBox(height: 12),
                      Text("Aucun véhicule enregistré",
                        style: TextStyle(
                          color: Color(0xFF8AAFCF),
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text("Ajoutez des véhicules dans l'admin Django",
                        style: TextStyle(
                          color: Color(0xFF8AAFCF),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _StatCard(String label, String value,
      IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF1A3A5C),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(label,
              style: const TextStyle(
                color: Color(0xFF8AAFCF),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _VehicleCard(Map vehicle) {
    final tracker = vehicle['tracker'];
    final online  = tracker != null &&
        tracker['is_online'] == true;
    final battery = tracker != null
        ? tracker['battery'] ?? 0
        : 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A3A5C),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: online
              ? const Color(0xFF1D9E75).withOpacity(0.3)
              : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          // Icône véhicule
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: online
                  ? const Color(0xFF1D9E75).withOpacity(0.2)
                  : Colors.grey.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.local_shipping,
              color: online
                  ? const Color(0xFF1D9E75)
                  : Colors.grey,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),

          // Infos véhicule
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vehicle['immatriculation'] ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "${vehicle['marque'] ?? ''} "
                  "${vehicle['modele'] ?? ''}",
                  style: const TextStyle(
                    color: Color(0xFF8AAFCF),
                    fontSize: 12,
                  ),
                ),
                if (vehicle['chauffeur'] != null &&
                    vehicle['chauffeur'].toString().isNotEmpty)
                  Text(
                    "👤 ${vehicle['chauffeur']}",
                    style: const TextStyle(
                      color: Color(0xFF8AAFCF),
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),

          // Statut + batterie
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: online
                      ? const Color(0xFF1D9E75).withOpacity(0.2)
                      : Colors.grey.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  online ? "En ligne" : "Hors ligne",
                  style: TextStyle(
                    color: online
                        ? const Color(0xFF1D9E75)
                        : Colors.grey,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (tracker != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.battery_full,
                        color: battery > 3
                            ? const Color(0xFF1D9E75)
                            : Colors.redAccent,
                        size: 14,
                      ),
                      Text(" $battery/6",
                        style: const TextStyle(
                          color: Color(0xFF8AAFCF),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}