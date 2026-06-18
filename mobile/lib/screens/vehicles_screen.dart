import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class VehiclesScreen extends StatefulWidget {
  final String token;
  const VehiclesScreen({super.key, required this.token});

  @override
  State<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends State<VehiclesScreen> {
  List    _vehicles = [];
  bool    _loading  = true;
  String? _error;

  // ── Couleurs TransitTrack ───────────────────────────
  static const kOrange      = Color(0xFFFF6B00);
  static const kOrangeLight = Color(0xFFFFF3E0);
  static const kWhite       = Colors.white;
  static const kGray        = Color(0xFF888888);
  static const kGrayLight   = Color(0xFFF5F5F5);
  static const kDark        = Color(0xFF1A1A1A);
  static const kBorder      = Color(0xFFFFCC88);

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
        setState(() { _error = "Erreur chargement"; _loading = false; });
      }
    } catch (e) {
      setState(() { _error = "Serveur inaccessible"; _loading = false; });
    }
  }

  Future<void> _delete(int id, String immat) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kWhite,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "Confirmer suppression",
          style: TextStyle(
              color: kDark, fontWeight: FontWeight.w700),
        ),
        content: Text(
          "Supprimer $immat ?",
          style: const TextStyle(color: kGray),
        ),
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
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text("Supprimer",
                style: TextStyle(color: kWhite)),
          ),
        ],
      ),
    );

    if (ok != true) return;

    try {
      final res = await http.delete(
        Uri.parse('http://localhost:8000/api/vehicles/$id/'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      );
      if (res.statusCode == 204) {
        _snack("$immat supprimé ✓", Colors.green);
        _loadVehicles();
      } else {
        _snack("Erreur suppression", Colors.red);
      }
    } catch (e) {
      _snack("Serveur inaccessible", Colors.red);
    }
  }

  void _openForm({Map? vehicle}) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(24)),
      ),
      builder: (_) => VehicleForm(
        token:   widget.token,
        vehicle: vehicle,
      ),
    );

    if (ok == true) {
      _loadVehicles();
      _snack(
        vehicle == null ? "Véhicule ajouté ✓" : "Véhicule modifié ✓",
        Colors.green,
      );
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kGrayLight,

      // ── Bandeau orange ────────────────────────────
      appBar: AppBar(
        backgroundColor: kOrange,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kWhite),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              width: 34, height: 34,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.directions_car,
                  color: kWhite, size: 20),
            ),
            const SizedBox(width: 10),
            Text(
              "Véhicules (${_vehicles.length})",
              style: const TextStyle(
                color: kWhite,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.refresh,
                  color: kWhite, size: 18),
            ),
            onPressed: _loadVehicles,
          ),
          const SizedBox(width: 8),
        ],
      ),

      // ── Bouton + ──────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: kOrange,
        elevation: 4,
        icon: const Icon(Icons.add, color: kWhite),
        label: const Text("Ajouter",
            style: TextStyle(
                color: kWhite, fontWeight: FontWeight.w600)),
      ),

      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: kOrange),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline,
                color: Colors.redAccent, size: 56),
            const SizedBox(height: 12),
            Text(_error!,
                style: const TextStyle(
                    color: kDark, fontSize: 15)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadVehicles,
              icon: const Icon(Icons.refresh),
              label: const Text("Réessayer"),
              style: ElevatedButton.styleFrom(
                backgroundColor: kOrange,
                foregroundColor: kWhite,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      );
    }

    if (_vehicles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90, height: 90,
              decoration: BoxDecoration(
                color: kOrangeLight,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(Icons.directions_car,
                  color: kOrange, size: 50),
            ),
            const SizedBox(height: 20),
            const Text("Aucun véhicule",
              style: TextStyle(
                color: kDark,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text("Appuyez sur + pour en ajouter",
              style: TextStyle(color: kGray, fontSize: 14)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: const Text("Ajouter un véhicule"),
              style: ElevatedButton.styleFrom(
                backgroundColor: kOrange,
                foregroundColor: kWhite,
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadVehicles,
      color: kOrange,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
        itemCount: _vehicles.length,
        itemBuilder: (_, i) => _VehicleCard(_vehicles[i]),
      ),
    );
  }

  // ── Carte véhicule ──────────────────────────────────
  Widget _VehicleCard(Map v) {
    final tracker = v['tracker'];
    final online  = tracker != null &&
        tracker['is_online'] == true;
    final battery = tracker?['battery'] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: online
              ? kOrange.withOpacity(0.4)
              : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [

            // Icône véhicule
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                color: online
                    ? kOrangeLight
                    : kGrayLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.local_shipping,
                color: online ? kOrange : kGray,
                size: 28,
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
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    "${v['marque'] ?? ''} ${v['modele'] ?? ''}",
                    style: const TextStyle(
                        color: kGray, fontSize: 13),
                  ),
                  if (v['chauffeur'] != null &&
                      v['chauffeur'].toString().isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      "👤 ${v['chauffeur']}",
                      style: const TextStyle(
                          color: kGray, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // Statut online
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: online
                              ? kOrangeLight
                              : kGrayLight,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          online ? "🟢 En ligne" : "⚫ Hors ligne",
                          style: TextStyle(
                            color: online ? kOrange : kGray,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      // Batterie
                      if (tracker != null) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.battery_full,
                          color: battery > 3
                              ? Colors.green
                              : Colors.redAccent,
                          size: 14,
                        ),
                        Text(
                          " $battery/6",
                          style: const TextStyle(
                              color: kGray, fontSize: 11),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Menu ⋮
            PopupMenuButton(
              icon: const Icon(Icons.more_vert, color: kGray),
              color: kWhite,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                    color: Colors.grey.withOpacity(0.2)),
              ),
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(children: [
                    Icon(Icons.edit, color: kOrange, size: 18),
                    SizedBox(width: 10),
                    Text("Modifier",
                        style: TextStyle(color: kDark)),
                  ]),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(children: [
                    Icon(Icons.delete,
                        color: Colors.redAccent, size: 18),
                    SizedBox(width: 10),
                    Text("Supprimer",
                        style: TextStyle(
                            color: Colors.redAccent)),
                  ]),
                ),
              ],
              onSelected: (val) {
                if (val == 'edit') {
                  _openForm(vehicle: v);
                } else if (val == 'delete') {
                  _delete(v['id'], v['immatriculation']);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
// FORMULAIRE — Bottom Sheet
// ═══════════════════════════════════════════════════════
class VehicleForm extends StatefulWidget {
  final String token;
  final Map?   vehicle;
  const VehicleForm({super.key, required this.token, this.vehicle});

  @override
  State<VehicleForm> createState() => _VehicleFormState();
}

class _VehicleFormState extends State<VehicleForm> {
  final _immatCtrl     = TextEditingController();
  final _marqueCtrl    = TextEditingController();
  final _modeleCtrl    = TextEditingController();
  final _chauffeurCtrl = TextEditingController();
  bool    _loading = false;
  String? _error;

  // ── Couleurs ────────────────────────────────────────
  static const kOrange      = Color(0xFFFF6B00);
  static const kOrangeLight = Color(0xFFFFF3E0);
  static const kWhite       = Colors.white;
  static const kGray        = Color(0xFF888888);
  static const kGrayLight   = Color(0xFFF5F5F5);
  static const kDark        = Color(0xFF1A1A1A);
  static const kBorder      = Color(0xFFFFCC88);

  bool get _isEdit => widget.vehicle != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _immatCtrl.text     = widget.vehicle!['immatriculation'] ?? '';
      _marqueCtrl.text    = widget.vehicle!['marque'] ?? '';
      _modeleCtrl.text    = widget.vehicle!['modele'] ?? '';
      _chauffeurCtrl.text = widget.vehicle!['chauffeur'] ?? '';
    }
  }

  @override
  void dispose() {
    _immatCtrl.dispose();
    _marqueCtrl.dispose();
    _modeleCtrl.dispose();
    _chauffeurCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_immatCtrl.text.isEmpty ||
        _marqueCtrl.text.isEmpty ||
        _modeleCtrl.text.isEmpty) {
      setState(() =>
          _error = "Immatriculation, marque et modèle obligatoires");
      return;
    }

    setState(() { _loading = true; _error = null; });

    try {
      final body = jsonEncode({
        'immatriculation': _immatCtrl.text.trim().toUpperCase(),
        'marque':          _marqueCtrl.text.trim(),
        'modele':          _modeleCtrl.text.trim(),
        'chauffeur':       _chauffeurCtrl.text.trim(),
        'is_active':       true,
      });

      final headers = {
        'Authorization': 'Bearer ${widget.token}',
        'Content-Type':  'application/json',
      };

      final res = _isEdit
          ? await http.put(
              Uri.parse('http://localhost:8000/api/vehicles/'
                  '${widget.vehicle!['id']}/'),
              headers: headers,
              body: body,
            )
          : await http.post(
              Uri.parse('http://localhost:8000/api/vehicles/'),
              headers: headers,
              body: body,
            );

      if (res.statusCode == 200 || res.statusCode == 201) {
        if (mounted) Navigator.pop(context, true);
      } else {
        final data = jsonDecode(res.body);
        setState(() {
          _loading = false;
          _error   = data.values.first.toString();
        });
      }
    } catch (e) {
      setState(() {
        _loading = false;
        _error   = "Serveur inaccessible";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24, right: 24, top: 28,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ── Poignée ────────────────────────────────
          Center(
            child: Container(
              width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),

          // ── Titre ──────────────────────────────────
          Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: kOrangeLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _isEdit ? Icons.edit : Icons.add,
                  color: kOrange,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isEdit
                        ? "Modifier le véhicule"
                        : "Nouveau véhicule",
                    style: const TextStyle(
                      color: kDark,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    _isEdit
                        ? "Mettez à jour les informations"
                        : "Remplissez les informations",
                    style: const TextStyle(
                        color: kGray, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ── Erreur ─────────────────────────────────
          if (_error != null)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEEEE),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: Colors.redAccent.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline,
                      color: Colors.redAccent, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_error!,
                        style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 13)),
                  ),
                ],
              ),
            ),

          // ── Champs ─────────────────────────────────
          _buildField(
              _immatCtrl, "Immatriculation *", Icons.badge),
          const SizedBox(height: 12),
          _buildField(
              _marqueCtrl, "Marque *", Icons.directions_car),
          const SizedBox(height: 12),
          _buildField(_modeleCtrl, "Modèle *", Icons.car_repair),
          const SizedBox(height: 12),
          _buildField(
              _chauffeurCtrl, "Chauffeur (optionnel)", Icons.person_outline),
          const SizedBox(height: 24),

          // ── Bouton soumettre ───────────────────────
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _loading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: kOrange,
                foregroundColor: kWhite,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: _loading
                  ? const SizedBox(
                      width: 22, height: 22,
                      child: CircularProgressIndicator(
                          color: kWhite, strokeWidth: 2.5),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _isEdit ? Icons.save : Icons.add_circle_outline,
                          color: kWhite, size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _isEdit
                              ? "Enregistrer"
                              : "Ajouter le véhicule",
                          style: const TextStyle(
                            color: kWhite,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 28),
        ],
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl,
      String label, IconData icon) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(
          fontSize: 14, color: kDark),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: kGray, fontSize: 13),
        prefixIcon: Icon(icon, color: kGray, size: 20),
        filled: true,
        fillColor: kWhite,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: kBorder, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: kOrange, width: 2),
        ),
      ),
    );
  }
}