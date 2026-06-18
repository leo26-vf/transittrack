import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../vehicles_screen.dart';
import '../map_screen.dart';
import '../login_screen.dart';

class AdminDashboard extends StatefulWidget {
  final String token;
  const AdminDashboard({super.key, required this.token});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  static const kOrange      = Color(0xFFFF6B00);
  static const kWhite       = Colors.white;
  static const kGray        = Color(0xFF888888);
  static const kGrayLight   = Color(0xFFF5F5F5);
  static const kDark        = Color(0xFF1A1A1A);

  // ── Données ─────────────────────────────────────────
  List    _vehicles  = [];
  List    _users     = [];
  List    _alerts    = [];
  bool    _loading   = true;
  String? _error;
  int     _selectedTab = 0;

  final List<String> _tabs = [
    "Vue générale",
    "Véhicules",
    "Utilisateurs",
    "Alertes",
  ];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() { _loading = true; _error = null; });
    try {
      // Charger véhicules
      final vRes = await http.get(
        Uri.parse('http://localhost:8000/api/vehicles/'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      );
      if (vRes.statusCode == 200) {
        final data = jsonDecode(vRes.body);
        _vehicles = data['results'] ?? data;
      }

      // Charger utilisateurs
      final uRes = await http.get(
        Uri.parse('http://localhost:8000/api/users/list/'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      );
      if (uRes.statusCode == 200) {
        final data = jsonDecode(uRes.body);
        _users = data['results'] ?? data;
      }

      setState(() => _loading = false);
    } catch (e) {
      setState(() {
        _error   = "Serveur inaccessible";
        _loading = false;
      });
    }
  }

  void _logout() => Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (r) => false,
  );

  // ── Supprimer un utilisateur ─────────────────────────
  Future<void> _deleteUser(int id, String username) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text("Confirmer",
          style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text("Supprimer $username ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Annuler",
                style: TextStyle(color: kGray)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("Supprimer",
                style: TextStyle(color: kWhite)),
          ),
        ],
      ),
    );

    if (ok != true) return;

    try {
      await http.delete(
        Uri.parse('http://localhost:8000/api/users/$id/delete/'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      );
      _snack("$username supprimé ✓", Colors.green);
      _loadAll();
    } catch (e) {
      _snack("Erreur suppression", Colors.red);
    }
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10)),
    ));
  }

  // ── Export PDF ───────────────────────────────────────
  Future<void> _exportPDF() async {
    _snack("Génération du PDF en cours...", kOrange);
    try {
      final res = await http.get(
        Uri.parse(
            'http://localhost:8000/api/vehicles/export-pdf/'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      );

      if (res.statusCode == 200) {
        _snack(
          "PDF généré — vérifiez vos téléchargements ✓",
          Colors.green,
        );
      } else {
        _snack("Erreur génération PDF", Colors.red);
      }
    } catch (e) {
      _snack("Serveur inaccessible", Colors.red);
    }
  }

  // ── Alertes simulées ────────────────────────────────
  List<Map> get _simulatedAlerts => [
    {
      "type":    "vitesse",
      "icon":    Icons.speed,
      "color":   Colors.red,
      "title":   "Vitesse excessive",
      "message": "DJ-001-A dépasse 120 km/h",
      "time":    "Il y a 5 min",
    },
    {
      "type":    "batterie",
      "icon":    Icons.battery_alert,
      "color":   Colors.orange,
      "title":   "Batterie faible",
      "message": "Tracker DJ-002-B — batterie à 10%",
      "time":    "Il y a 20 min",
    },
    {
      "type":    "connexion",
      "icon":    Icons.wifi_off,
      "color":   Colors.blue,
      "title":   "Tracker déconnecté",
      "message": "123-D110 hors ligne depuis 30 min",
      "time":    "Il y a 30 min",
    },
  ];

  @override
  Widget build(BuildContext context) {
    final online  = _vehicles.where((v) =>
        v['tracker'] != null &&
        v['tracker']['is_online'] == true).length;
    final offline = _vehicles.length - online;

    return Scaffold(
      backgroundColor: kGrayLight,
      body: Column(
        children: [

          // ── Header orange ─────────────────────────
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top:    MediaQuery.of(context).padding.top + 16,
              bottom: 20,
              left:   20,
              right:  20,
            ),
            color: kOrange,
            child: Column(children: [

              // Navbar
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
                    _NavBtn(Icons.refresh, _loadAll),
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
              const SizedBox(height: 16),

              // Badge + titre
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
                        Icon(Icons.business,
                            color: kWhite, size: 14),
                        SizedBox(width: 6),
                        Text("Admin Entreprise",
                          style: TextStyle(
                            color: kWhite, fontSize: 12,
                            fontWeight: FontWeight.w600,
                          )),
                      ]),
                    ),
                    const SizedBox(height: 8),
                    const Text("Tableau de bord",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: kWhite,
                      )),
                    const Text("Gestion complète de votre flotte",
                      style: TextStyle(
                          fontSize: 13,
                          color: Colors.white70)),
                  ],
                ),
              ]),
              const SizedBox(height: 16),

              // ── Tabs ──────────────────────────────
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(_tabs.length, (i) {
                    final selected = _selectedTab == i;
                    return GestureDetector(
                      onTap: () =>
                          setState(() => _selectedTab = i),
                      child: AnimatedContainer(
                        duration:
                            const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected
                              ? kWhite
                              : Colors.white.withOpacity(0.2),
                          borderRadius:
                              BorderRadius.circular(20),
                        ),
                        child: Text(
                          _tabs[i],
                          style: TextStyle(
                            color: selected
                                ? kOrange
                                : kWhite,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ]),
          ),

          // ── Contenu selon tab ─────────────────────
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(
                    color: kOrange))
                : RefreshIndicator(
                    onRefresh: _loadAll,
                    color: kOrange,
                    child: SingleChildScrollView(
                      physics:
                          const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      child: _buildTabContent(
                          online, offline),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent(int online, int offline) {
    switch (_selectedTab) {
      case 0: return _buildOverview(online, offline);
      case 1: return _buildVehicles();
      case 2: return _buildUsers();
      case 3: return _buildAlerts();
      default: return _buildOverview(online, offline);
    }
  }

  // ════════════════════════════════════════════════════
  // TAB 0 — Vue générale
  // ════════════════════════════════════════════════════
  Widget _buildOverview(int online, int offline) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // Stats
        Row(children: [
          _StatCard("${_vehicles.length}", "Véhicules",
              Icons.directions_car_outlined, kOrange),
          const SizedBox(width: 12),
          _StatCard("$online", "En ligne",
              Icons.wifi, Colors.green),
          const SizedBox(width: 12),
          _StatCard("$offline", "Hors ligne",
              Icons.wifi_off, Colors.grey),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          _StatCard("${_users.length}", "Utilisateurs",
              Icons.people_outline, Colors.blue),
          const SizedBox(width: 12),
          _StatCard(
              "${_simulatedAlerts.length}", "Alertes",
              Icons.notifications_outlined, Colors.red),
          const SizedBox(width: 12),
          _StatCard("0", "Trajets",
              Icons.route_outlined, Colors.purple),
        ]),
        const SizedBox(height: 20),

        // Actions rapides
        const Text("Actions rapides",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: kDark,
          )),
        const SizedBox(height: 12),
        Row(children: [
          _ActionBtn(
            Icons.directions_car_outlined,
            "Véhicules", kOrange,
            () => Navigator.push(context,
              MaterialPageRoute(builder: (_) =>
                  VehiclesScreen(token: widget.token))),
          ),
          const SizedBox(width: 10),
          _ActionBtn(
            Icons.map_outlined, "Carte GPS",
            Colors.blue,
            () => Navigator.push(context,
              MaterialPageRoute(builder: (_) =>
                  MapScreen(token: widget.token))),
          ),
          const SizedBox(width: 10),
          _ActionBtn(
            Icons.picture_as_pdf_outlined,
            "Export PDF",
            Colors.red,
            () => _exportPDF(),
          ),
        ]),
        const SizedBox(height: 20),

        // Carte GPS Live
        _GpsBanner(
          onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) =>
                MapScreen(token: widget.token))),
        ),
        const SizedBox(height: 20),

        // Dernières alertes
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Alertes récentes",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: kDark,
              )),
            GestureDetector(
              onTap: () =>
                  setState(() => _selectedTab = 3),
              child: const Text("Voir tout →",
                style: TextStyle(
                  color: kOrange, fontSize: 13,
                  fontWeight: FontWeight.w600,
                )),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._simulatedAlerts.take(2).map(
            (a) => _AlertCard(a)).toList(),

        const SizedBox(height: 16),
        _Footer(),
      ],
    );
  }

  // ════════════════════════════════════════════════════
  // TAB 1 — Véhicules
  // ════════════════════════════════════════════════════
  Widget _buildVehicles() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("${_vehicles.length} véhicule(s)",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: kDark,
              )),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) =>
                    VehiclesScreen(token: widget.token))),
              icon: const Icon(Icons.add, size: 16),
              label: const Text("Gérer"),
              style: ElevatedButton.styleFrom(
                backgroundColor: kOrange,
                foregroundColor: kWhite,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (_vehicles.isEmpty)
          _EmptyState(Icons.directions_car_outlined,
              "Aucun véhicule enregistré")
        else
          ..._vehicles.map((v) => _VehicleCard(v)).toList(),

        const SizedBox(height: 16),
        _Footer(),
      ],
    );
  }

  // ════════════════════════════════════════════════════
  // TAB 2 — Utilisateurs
  // ════════════════════════════════════════════════════
  Widget _buildUsers() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("${_users.length} utilisateur(s)",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: kDark,
              )),
            ElevatedButton.icon(
              onPressed: () => _showAddUserForm(),
              icon: const Icon(Icons.person_add_outlined,
                  size: 16),
              label: const Text("Ajouter"),
              style: ElevatedButton.styleFrom(
                backgroundColor: kOrange,
                foregroundColor: kWhite,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (_users.isEmpty)
          _EmptyState(Icons.people_outline,
              "Aucun utilisateur trouvé")
        else
          ..._users.map((u) => _UserCard(u)).toList(),

        const SizedBox(height: 16),
        _Footer(),
      ],
    );
  }

  // ════════════════════════════════════════════════════
  // TAB 3 — Alertes
  // ════════════════════════════════════════════════════
  Widget _buildAlerts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Alertes du système",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: kDark,
          )),
        const SizedBox(height: 8),
        const Text(
          "Les alertes sont générées automatiquement "
          "par les trackers GPS",
          style: TextStyle(color: kGray, fontSize: 13),
        ),
        const SizedBox(height: 16),

        ..._simulatedAlerts.map(
            (a) => _AlertCard(a)).toList(),

        const SizedBox(height: 16),
        _Footer(),
      ],
    );
  }

  // ── Formulaire ajout utilisateur ─────────────────────
  void _showAddUserForm() {
    final usernameCtrl   = TextEditingController();
    final emailCtrl      = TextEditingController();
    final passwordCtrl   = TextEditingController();
    String selectedRole  = 'conducteur';
    bool   loading       = false;
    String? error;

    final roles = [
      {"value": "conducteur",   "label": "Conducteur"},
      {"value": "gestionnaire", "label": "Gestionnaire"},
      {"value": "client",       "label": "Client"},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 20, right: 20, top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Titre
              Row(children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: kOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                      Icons.person_add_outlined,
                      color: kOrange),
                ),
                const SizedBox(width: 12),
                const Text("Ajouter un utilisateur",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: kDark,
                  )),
              ]),
              const SizedBox(height: 20),

              // Erreur
              if (error != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEEEE),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(error!,
                    style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 13)),
                ),
                const SizedBox(height: 12),
              ],

              // Champs
              _FormField(usernameCtrl,
                  "Nom d'utilisateur", Icons.person_outline),
              const SizedBox(height: 10),
              _FormField(emailCtrl, "Email",
                  Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 10),
              _FormField(passwordCtrl, "Mot de passe",
                  Icons.lock_outline, isPassword: true),
              const SizedBox(height: 16),

              // Rôle
              const Text("Rôle",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: kDark,
                )),
              const SizedBox(height: 8),
              Row(
                children: roles.map((r) {
                  final sel = selectedRole == r['value'];
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setModalState(() =>
                          selectedRole = r['value']!),
                      child: Container(
                        margin: const EdgeInsets.only(
                            right: 6),
                        padding: const EdgeInsets.symmetric(
                            vertical: 10),
                        decoration: BoxDecoration(
                          color: sel
                              ? kOrange.withOpacity(0.1)
                              : kGrayLight,
                          borderRadius:
                              BorderRadius.circular(10),
                          border: Border.all(
                            color: sel
                                ? kOrange
                                : Colors.grey
                                    .withOpacity(0.3),
                            width: sel ? 2 : 1,
                          ),
                        ),
                        child: Text(r['label']!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: sel ? kOrange : kGray,
                          )),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Bouton
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: loading
                      ? null
                      : () async {
                          if (usernameCtrl.text.isEmpty ||
                              passwordCtrl.text.isEmpty) {
                            setModalState(() => error =
                                "Champs obligatoires vides");
                            return;
                          }
                          setModalState(() {
                            loading = true;
                            error   = null;
                          });
                          try {
                            final res = await http.post(
                              Uri.parse(
                                'http://localhost:8000'
                                '/api/users/register/'),
                              headers: {
                                'Content-Type':
                                    'application/json',
                                'Authorization':
                                    'Bearer ${widget.token}',
                              },
                              body: jsonEncode({
                                'username':
                                    usernameCtrl.text.trim(),
                                'email':
                                    emailCtrl.text.trim(),
                                'password':
                                    passwordCtrl.text,
                                'role': selectedRole,
                                'nom':
                                    usernameCtrl.text.trim(),
                              }),
                            );
                            if (res.statusCode == 201) {
                              Navigator.pop(ctx);
                              _snack(
                                "Utilisateur créé ✓",
                                Colors.green,
                              );
                              _loadAll();
                            } else {
                              final d = jsonDecode(res.body);
                              setModalState(() {
                                loading = false;
                                error   = d['error'] ??
                                    "Erreur création";
                              });
                            }
                          } catch (e) {
                            setModalState(() {
                              loading = false;
                              error =
                                  "Serveur inaccessible";
                            });
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kOrange,
                    foregroundColor: kWhite,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(12)),
                  ),
                  child: loading
                      ? const SizedBox(
                          width: 22, height: 22,
                          child: CircularProgressIndicator(
                            color: kWhite, strokeWidth: 2.5,
                          ))
                      : const Text("Créer l'utilisateur",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          )),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ── Widgets réutilisables ────────────────────────────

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
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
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

  Widget _VehicleCard(Map v) {
    final online = v['tracker'] != null &&
        v['tracker']['is_online'] == true;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 8, offset: const Offset(0, 3),
        )],
        border: Border.all(
          color: online
              ? Colors.green.withOpacity(0.2)
              : Colors.transparent,
        ),
      ),
      child: Row(children: [
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(
            color: online
                ? Colors.green.withOpacity(0.1)
                : Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.local_shipping_outlined,
            color: online ? Colors.green : Colors.grey,
            size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(v['immatriculation'] ?? '',
              style: const TextStyle(
                color: kDark, fontWeight: FontWeight.w700,
                fontSize: 14,
              )),
            Text("${v['marque'] ?? ''} ${v['modele'] ?? ''}",
              style: const TextStyle(
                  color: kGray, fontSize: 12)),
            if (v['chauffeur'] != null &&
                v['chauffeur'].toString().isNotEmpty)
              Text("👤 ${v['chauffeur']}",
                style: const TextStyle(
                    color: kGray, fontSize: 11)),
          ],
        )),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 4),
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
                )),
            ),
          ],
        ),
      ]),
    );
  }

  Widget _UserCard(Map u) {
    final profile = u['profile'];
    final role    = profile?['role'] ?? 'client';

    final roleColors = {
      'super_admin':  Colors.red,
      'admin':        kOrange,
      'gestionnaire': Colors.green,
      'conducteur':   Colors.blue,
      'client':       Colors.grey,
    };

    final roleLabels = {
      'super_admin':  'Super Admin',
      'admin':        'Admin',
      'gestionnaire': 'Gestionnaire',
      'conducteur':   'Conducteur',
      'client':       'Client',
    };

    final color = roleColors[role] ?? Colors.grey;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 8, offset: const Offset(0, 3),
        )],
      ),
      child: Row(children: [
        // Avatar
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(23),
          ),
          child: Center(
            child: Text(
              (u['username'] ?? 'U')
                  .toString()
                  .substring(0, 1)
                  .toUpperCase(),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Infos
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(u['username'] ?? '',
              style: const TextStyle(
                color: kDark, fontWeight: FontWeight.w700,
                fontSize: 14,
              )),
            if (u['email'] != null &&
                u['email'].toString().isNotEmpty)
              Text(u['email'] ?? '',
                style: const TextStyle(
                    color: kGray, fontSize: 12)),
          ],
        )),

        // Badge rôle + action supprimer
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: color.withOpacity(0.3)),
              ),
              child: Text(
                roleLabels[role] ?? role,
                style: TextStyle(
                  color: color, fontSize: 11,
                  fontWeight: FontWeight.w600,
                )),
            ),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: () => _deleteUser(
                  u['id'], u['username']),
              child: const Text("Supprimer",
                style: TextStyle(
                  color: Colors.redAccent,
                  fontSize: 11,
                )),
            ),
          ],
        ),
      ]),
    );
  }

  Widget _AlertCard(Map alert) =>
    Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 8, offset: const Offset(0, 3),
        )],
        border: Border.all(
          color: (alert['color'] as Color).withOpacity(0.2),
        ),
      ),
      child: Row(children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: (alert['color'] as Color).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            alert['icon'] as IconData,
            color: alert['color'] as Color,
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(alert['title'] as String,
              style: const TextStyle(
                color: kDark, fontWeight: FontWeight.w700,
                fontSize: 14,
              )),
            Text(alert['message'] as String,
              style: const TextStyle(
                  color: kGray, fontSize: 12)),
          ],
        )),
        Text(alert['time'] as String,
          style: const TextStyle(
              color: kGray, fontSize: 11)),
      ]),
    );

  Widget _EmptyState(IconData icon, String msg) =>
    Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: kWhite, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 8, offset: const Offset(0, 3),
        )],
      ),
      child: Center(child: Column(children: [
        Icon(icon, color: kGray, size: 48),
        const SizedBox(height: 12),
        Text(msg, style: const TextStyle(
            color: kGray, fontSize: 15)),
      ])),
    );

  Widget _GpsBanner({required VoidCallback onTap}) =>
    GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: kOrange,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(
            color: kOrange.withOpacity(0.3),
            blurRadius: 16, offset: const Offset(0, 6),
          )],
        ),
        child: const Row(children: [
          Icon(Icons.map, color: kWhite, size: 36),
          SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Carte GPS Live",
                style: TextStyle(
                  color: kWhite, fontSize: 16,
                  fontWeight: FontWeight.w700,
                )),
              Text("Suivi en temps réel de la flotte",
                style: TextStyle(
                    color: Colors.white70, fontSize: 12)),
            ],
          ),
          Spacer(),
          Icon(Icons.arrow_forward_ios,
              color: kWhite, size: 16),
        ]),
      ),
    );

  Widget _FormField(
    TextEditingController ctrl,
    String hint,
    IconData icon, {
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) =>
    TextField(
      controller: ctrl,
      obscureText: isPassword,
      keyboardType: keyboardType,
      style: const TextStyle(
          fontSize: 14, color: kDark),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
            color: kGray, fontSize: 13),
        prefixIcon: Icon(icon, color: kGray, size: 20),
        filled: true,
        fillColor: kGrayLight,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 13),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
              color: Colors.grey.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
              color: kOrange, width: 2),
        ),
      ),
    );

  Widget _Footer() =>
    Center(child: Text(
      "© 2026 youssouf Mahdi Houssein Djibouti — TransitTrackAPP",
      style: TextStyle(
        fontSize: 12,
        color: Colors.grey.withOpacity(0.6),
      ),
    ));
}