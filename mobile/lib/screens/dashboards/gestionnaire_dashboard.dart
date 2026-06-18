import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../map_screen.dart';
import '../login_screen.dart';


class GestionnaireDashboard extends StatefulWidget {
  final String token;
  const GestionnaireDashboard({super.key, required this.token});

  @override
  State<GestionnaireDashboard> createState() =>
      _GestionnaireDashboardState();
}

class _GestionnaireDashboardState
    extends State<GestionnaireDashboard> {
  static const kOrange  = Color(0xFFFF6B00);
  static const kWhite   = Colors.white;
  static const kGray    = Color(0xFF888888);
  static const kGrayLight = Color(0xFFF5F5F5);
  static const kDark    = Color(0xFF1A1A1A);

  List    _vehicles = [];
  bool    _loading  = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  Future<void> _loadVehicles() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res = await http.get(
        Uri.parse('http://localhost:8000/api/vehicles/'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          _vehicles = data['results'] ?? data;
          _loading  = false;
        });
      } else {
        setState(() { _error = "Erreur"; _loading = false; });
      }
    } catch (e) {
      setState(() {
        _error = "Serveur inaccessible"; _loading = false;
      });
    }
  }

  void _logout() => Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (r) => false,
  );

  @override
  Widget build(BuildContext context) {
    final online  = _vehicles.where((v) =>
        v['tracker'] != null &&
        v['tracker']['is_online'] == true).length;
    final offline = _vehicles.length - online;

    return Scaffold(
      backgroundColor: kGrayLight,
      body: RefreshIndicator(
        onRefresh: _loadVehicles,
        color: kOrange,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(children: [

            // ── Header ────────────────────────────
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 20,
                bottom: 28, left: 24, right: 24,
              ),
              color: kOrange,
              child: Column(children: [
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: kWhite,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.location_on,
                            color: kOrange, size: 22),
                      ),
                      const SizedBox(width: 10),
                      const Text("TransitTrack",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: kWhite,
                        )),
                    ]),
                    Row(children: [
                      _NavBtn(Icons.refresh, _loadVehicles),
                      const SizedBox(width: 8),
                      _NavBtn(Icons.map_outlined,
                        () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) =>
                              MapScreen(token: widget.token)))),
                      const SizedBox(width: 8),
                      _NavBtn(Icons.logout, _logout),
                    ]),
                  ],
                ),
                const SizedBox(height: 24),
                Row(children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(children: [
                          Icon(Icons.manage_accounts,
                              color: kWhite, size: 14),
                          SizedBox(width: 6),
                          Text("Gestionnaire de Flotte",
                            style: TextStyle(
                              color: kWhite, fontSize: 12,
                              fontWeight: FontWeight.w600,
                            )),
                        ]),
                      ),
                      const SizedBox(height: 8),
                      const Text("Tableau de bord",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: kWhite,
                        )),
                      const Text("Suivi et gestion des véhicules",
                        style: TextStyle(
                            fontSize: 13,
                            color: Colors.white70)),
                    ],
                  ),
                ]),
              ]),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Stats
                  Row(children: [
                    _StatCard("${_vehicles.length}",
                        "Véhicules",
                        Icons.directions_car_outlined,
                        kOrange),
                    const SizedBox(width: 12),
                    _StatCard("$online", "En ligne",
                        Icons.wifi, Colors.green),
                    const SizedBox(width: 12),
                    _StatCard("$offline", "Hors ligne",
                        Icons.wifi_off, Colors.grey),
                  ]),
                  const SizedBox(height: 20),

                  // Actions
                  const Text("Actions",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: kDark,
                    )),
                  const SizedBox(height: 12),
                  Row(children: [
                    _ActionBtn(
                      Icons.map_outlined, "Carte Live",
                      kOrange,
                      () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) =>
                            MapScreen(token: widget.token))),
                    ),
                    const SizedBox(width: 10),
                    _ActionBtn(Icons.history,
                        "Historique", Colors.blue, () {}),
                    const SizedBox(width: 10),
                    _ActionBtn(Icons.notifications_outlined,
                        "Alertes", Colors.red, () {}),
                  ]),
                  const SizedBox(height: 20),

                  // Carte GPS
                  GestureDetector(
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) =>
                          MapScreen(token: widget.token))),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: kOrange,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(
                          color: kOrange.withOpacity(0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        )],
                      ),
                      child: const Row(children: [
                        Icon(Icons.gps_fixed,
                            color: kWhite, size: 36),
                        SizedBox(width: 14),
                        Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text("Carte GPS Live",
                              style: TextStyle(
                                color: kWhite, fontSize: 16,
                                fontWeight: FontWeight.w700,
                              )),
                            Text("Positions en temps réel",
                              style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12)),
                          ],
                        ),
                        Spacer(),
                        Icon(Icons.arrow_forward_ios,
                            color: kWhite, size: 16),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Véhicules
                  const Text("Véhicules actifs",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: kDark,
                    )),
                  const SizedBox(height: 12),

                  if (_loading)
                    const Center(child: CircularProgressIndicator(
                        color: kOrange))
                  else if (_error != null)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEEEE),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(children: [
                        const Icon(Icons.error_outline,
                            color: Colors.redAccent),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_error!,
                            style: const TextStyle(
                                color: Colors.redAccent))),
                      ]),
                    )
                  else
                    ..._vehicles.map((v) {
                      final on = v['tracker'] != null &&
                          v['tracker']['is_online'] == true;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: kWhite,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          )],
                          border: Border.all(
                            color: on
                                ? Colors.green.withOpacity(0.2)
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(children: [
                          Container(
                            width: 46, height: 46,
                            decoration: BoxDecoration(
                              color: on
                                  ? Colors.green.withOpacity(0.1)
                                  : Colors.grey.withOpacity(0.1),
                              borderRadius:
                                  BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.local_shipping_outlined,
                              color: on
                                  ? Colors.green
                                  : Colors.grey,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(v['immatriculation'] ?? '',
                                style: const TextStyle(
                                  color: kDark,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                )),
                              Text(
                                "${v['marque'] ?? ''} "
                                "${v['modele'] ?? ''}",
                                style: const TextStyle(
                                    color: kGray, fontSize: 12)),
                              if (v['chauffeur'] != null &&
                                  v['chauffeur']
                                      .toString()
                                      .isNotEmpty)
                                Text("👤 ${v['chauffeur']}",
                                  style: const TextStyle(
                                      color: kGray,
                                      fontSize: 11)),
                            ],
                          )),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: on
                                  ? Colors.green.withOpacity(0.1)
                                  : Colors.grey.withOpacity(0.1),
                              borderRadius:
                                  BorderRadius.circular(20),
                              border: Border.all(
                                color: on
                                    ? Colors.green.withOpacity(0.3)
                                    : Colors.grey.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              on ? "En ligne" : "Hors ligne",
                              style: TextStyle(
                                color: on
                                    ? Colors.green
                                    : Colors.grey,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              )),
                          ),
                        ]),
                      );
                    }).toList(),

                  const SizedBox(height: 16),
                  Center(child: Text(
                    "© 2026 HATECH Djibouti — TransitTrack",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.withOpacity(0.6),
                    ),
                  )),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _NavBtn(IconData icon, VoidCallback onTap) =>
    GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38, height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: kWhite, size: 20),
      ),
    );

  Widget _StatCard(String value, String label,
      IconData icon, Color color) =>
    Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10, offset: const Offset(0, 4),
          )],
        ),
        child: Column(children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(
            fontSize: 20, fontWeight: FontWeight.w700,
            color: color,
          )),
          Text(label, style: const TextStyle(
              fontSize: 10, color: kGray)),
        ]),
      ),
    );

  Widget _ActionBtn(IconData icon, String label,
      Color color, VoidCallback onTap) =>
    Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: kWhite,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10, offset: const Offset(0, 4),
            )],
          ),
          child: Column(children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(
              fontSize: 11, fontWeight: FontWeight.w600,
              color: kDark,
            ), textAlign: TextAlign.center),
          ]),
        ),
      ),
    );
}