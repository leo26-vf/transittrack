import 'package:flutter/material.dart';
import '../map_screen.dart';
import '../login_screen.dart';


class ConducteurDashboard extends StatelessWidget {
  final String token;
  const ConducteurDashboard({super.key, required this.token});

  static const kOrange    = Color(0xFFFF6B00);
  static const kWhite     = Colors.white;
  static const kGray      = Color(0xFF888888);
  static const kGrayLight = Color(0xFFF5F5F5);
  static const kDark      = Color(0xFF1A1A1A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kGrayLight,
      body: SingleChildScrollView(
        child: Column(children: [

          // ── Header orange ───────────────────────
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
                  GestureDetector(
                    onTap: () => Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const LoginScreen()),
                      (r) => false,
                    ),
                    child: Container(
                      width: 38, height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.logout,
                          color: kWhite, size: 20),
                    ),
                  ),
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
                        Icon(Icons.drive_eta,
                            color: kWhite, size: 14),
                        SizedBox(width: 6),
                        Text("Conducteur",
                          style: TextStyle(
                            color: kWhite, fontSize: 12,
                            fontWeight: FontWeight.w600,
                          )),
                      ]),
                    ),
                    const SizedBox(height: 8),
                    const Text("Mon espace",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: kWhite,
                      )),
                    const Text("Tableau de bord personnel",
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
                  _StatCard("En service", "Statut",
                      Icons.check_circle_outline,
                      Colors.green),
                  const SizedBox(width: 12),
                  _StatCard("0 km/h", "Vitesse",
                      Icons.speed, kOrange),
                  const SizedBox(width: 12),
                  _StatCard("0 km", "Distance",
                      Icons.route_outlined, Colors.blue),
                ]),
                const SizedBox(height: 20),

                // Mon véhicule
                const Text("Mon véhicule",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: kDark,
                  )),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: kWhite,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )],
                    border: Border.all(
                        color: kOrange.withOpacity(0.2)),
                  ),
                  child: Row(children: [
                    Container(
                      width: 56, height: 56,
                      decoration: BoxDecoration(
                        color: kOrange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                          Icons.local_shipping_outlined,
                          color: kOrange, size: 30),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text("Non assigné",
                          style: TextStyle(
                            color: kDark,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          )),
                        SizedBox(height: 4),
                        Text(
                          "Contactez votre gestionnaire",
                          style: TextStyle(
                              color: kGray, fontSize: 13)),
                      ],
                    )),
                  ]),
                ),
                const SizedBox(height: 20),

                // Carte GPS
                GestureDetector(
                  onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) =>
                        MapScreen(token: token))),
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
                          Text("Ma position",
                            style: TextStyle(
                              color: kWhite, fontSize: 16,
                              fontWeight: FontWeight.w700,
                            )),
                          Text("Voir sur la carte",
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

                // Mes trajets
                const Text("Mes trajets aujourd'hui",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: kDark,
                  )),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: kWhite,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    )],
                  ),
                  child: const Center(child: Column(children: [
                    Icon(Icons.route_outlined,
                        color: kGray, size: 40),
                    SizedBox(height: 12),
                    Text("Aucun trajet aujourd'hui",
                      style: TextStyle(
                          color: kGray, fontSize: 14)),
                  ])),
                ),

                const SizedBox(height: 24),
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
    );
  }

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
            fontSize: 13, fontWeight: FontWeight.w700,
            color: color,
          ), textAlign: TextAlign.center),
          Text(label, style: const TextStyle(
              fontSize: 10, color: kGray)),
        ]),
      ),
    );
}