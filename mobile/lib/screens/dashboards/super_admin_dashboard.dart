import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../vehicles_screen.dart';
import '../map_screen.dart';
import '../login_screen.dart';


class SuperAdminDashboard extends StatefulWidget {
  final String token;
  const SuperAdminDashboard({super.key, required this.token});

  @override
  State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard> {

  // ── Couleurs TransitTrack ───────────────────────────
  static const kOrange      = Color(0xFFFF6B00);
  static const kOrangeLight = Color(0xFFFFF3E0);
  static const kWhite       = Colors.white;
  static const kGray        = Color(0xFF888888);
  static const kGrayLight   = Color(0xFFF5F5F5);
  static const kDark        = Color(0xFF1A1A1A);

  List _vehicles  = [];
  bool _loading   = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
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
        setState(() { _error = "Erreur chargement"; _loading = false; });
      }
    } catch (e) {
      setState(() { _error = "Serveur inaccessible"; _loading = false; });
    }
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (r) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final online  = _vehicles.where((v) =>
        v['tracker'] != null &&
        v['tracker']['is_online'] == true).length;
    final offline = _vehicles.length - online;

    return Scaffold(
      backgroundColor: kGrayLight,
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: kOrange,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [

              // ── Header orange ─────────────────────
              Container(
                width: double.infinity,
                padding: EdgeInsets.only(
                  top:    MediaQuery.of(context).padding.top + 20,
                  bottom: 28,
                  left:   24,
                  right:  24,
                ),
                color: kOrange,
                child: Column(
                  children: [
                    // Navbar
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        // Logo + titre
                        Row(
                          children: [
                            Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(
                                color: kWhite,
                                borderRadius:
                                    BorderRadius.circular(10),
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
                              ),
                            ),
                          ],
                        ),

                        // Actions
                        Row(
                          children: [
                            _NavBtn(Icons.refresh, _loadData),
                            const SizedBox(width: 8),
                            _NavBtn(Icons.logout, _logout),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Badge rôle + titre
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white
                                    .withOpacity(0.25),
                                borderRadius:
                                    BorderRadius.circular(20),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.admin_panel_settings,
                                    color: kWhite,
                                    size: 14,
                                  ),
                                  SizedBox(width: 6),
                                  Text("Super Administrateur",
                                    style: TextStyle(
                                      color: kWhite,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text("Tableau de bord",
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                color: kWhite,
                              ),
                            ),
                            const Text(
                              "Contrôle total du système TransitTrack",
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Contenu ───────────────────────────
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ── Statistiques ─────────────────
                    Row(
                      children: [
                        _StatCard(
                          label: "Total",
                          value: "${_vehicles.length}",
                          icon: Icons.directions_car_outlined,
                          color: kOrange,
                        ),
                        const SizedBox(width: 12),
                        _StatCard(
                          label: "En ligne",
                          value: "$online",
                          icon: Icons.wifi,
                          color: Colors.green,
                        ),
                        const SizedBox(width: 12),
                        _StatCard(
                          label: "Hors ligne",
                          value: "$offline",
                          icon: Icons.wifi_off,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── Actions rapides ───────────────
                    const Text("Actions rapides",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: kDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics:
                          const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.6,
                      children: [
                        _ActionCard(
                          icon: Icons.directions_car_outlined,
                          label: "Véhicules",
                          color: kOrange,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) =>
                                VehiclesScreen(
                                    token: widget.token)),
                          ),
                        ),
                        _ActionCard(
                          icon: Icons.map_outlined,
                          label: "Carte GPS",
                          color: Colors.blue,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) =>
                                MapScreen(token: widget.token)),
                          ),
                        ),
                        _ActionCard(
                          icon: Icons.people_outline,
                          label: "Utilisateurs",
                          color: Colors.purple,
                          onTap: () {},
                        ),
                        _ActionCard(
                          icon: Icons.business_outlined,
                          label: "Entreprises",
                          color: Colors.teal,
                          onTap: () {},
                        ),
                        _ActionCard(
                          icon: Icons.bar_chart,
                          label: "Rapports",
                          color: Colors.indigo,
                          onTap: () {},
                        ),
                        _ActionCard(
                          icon: Icons.settings_outlined,
                          label: "Paramètres",
                          color: Colors.grey,
                          onTap: () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── Carte GPS Live openstreetmap────────────────
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) =>
                            MapScreen(token: widget.token)),
                      ),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: kOrange,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: kOrange.withOpacity(0.3),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.map,
                                color: kWhite, size: 40),
                            SizedBox(width: 16),
                            Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text("Carte GPS Live",
                                  style: TextStyle(
                                    color: kWhite,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  "Suivi en temps réel de tous les véhicules",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            Spacer(),
                            Icon(Icons.arrow_forward_ios,
                                color: kWhite, size: 16),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Liste véhicules en lignes et hors lignes───────────────
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Véhicules récents",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: kDark,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) =>
                                VehiclesScreen(
                                    token: widget.token)),
                          ),
                          child: const Text("Voir tout →",
                            style: TextStyle(
                              color: kOrange,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Loading
                    if (_loading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(
                              color: kOrange),
                        ),
                      )

                    // Erreur
                    else if (_error != null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEEEE),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: Colors.redAccent
                                  .withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline,
                                color: Colors.redAccent),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(_error!,
                                style: const TextStyle(
                                    color: Colors.redAccent)),
                            ),
                            IconButton(
                              icon: const Icon(Icons.refresh,
                                  color: Colors.redAccent),
                              onPressed: _loadData,
                            ),
                          ],
                        ),
                      )

                    // Liste
                    else if (_vehicles.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: kWhite,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Column(
                            children: [
                              Icon(Icons.directions_car_outlined,
                                  color: kGray, size: 48),
                              SizedBox(height: 12),
                              Text("Aucun véhicule enregistré",
                                style: TextStyle(
                                    color: kGray, fontSize: 15)),
                            ],
                          ),
                        ),
                      )

                    else
                      ..._vehicles.take(5).map((v) =>
                          _VehicleCard(v)).toList(),

                    const SizedBox(height: 24),

                    // ── Footer ────────────────────────
                    Center(
                      child: Text(
                        "© 2026 youssouf Mahdi Houssein Djibouti — TransitTrack",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.withOpacity(0.6),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Widgets ─────────────────────────────────────────

  Widget _NavBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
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
  }

  Widget _StatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 10),
            Text(value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            Text(label,
              style: const TextStyle(
                fontSize: 11,
                color: kGray,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: kDark,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _VehicleCard(Map v) {
    final tracker = v['tracker'];
    final online  = tracker != null &&
        tracker['is_online'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: online
              ? Colors.green.withOpacity(0.2)
              : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          // Icône
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: online
                  ? Colors.green.withOpacity(0.1)
                  : Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.local_shipping_outlined,
              color: online ? Colors.green : Colors.grey,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),

          // Infos
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  v['immatriculation'] ?? '',
                  style: const TextStyle(
                    color: kDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  "${v['marque'] ?? ''} ${v['modele'] ?? ''}",
                  style: const TextStyle(
                      color: kGray, fontSize: 13),
                ),
                if (v['chauffeur'] != null &&
                    v['chauffeur'].toString().isNotEmpty)
                  Text(
                    "👤 ${v['chauffeur']}",
                    style: const TextStyle(
                        color: kGray, fontSize: 12),
                  ),
              ],
            ),
          ),

          // Badge statut
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: online
                  ? Colors.green.withOpacity(0.1)
                  : Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: online
                    ? Colors.green.withOpacity(0.3)
                    : Colors.grey.withOpacity(0.3),
              ),
            ),
            child: Text(
              online ? "En ligne" : "Hors ligne",
              style: TextStyle(
                color: online ? Colors.green : Colors.grey,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}