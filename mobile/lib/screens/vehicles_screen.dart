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

  // ── Chargement des véhicules depuis Django ──────────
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

  // ── Supprimer un véhicule ───────────────────────────
  Future<void> _delete(int id, String immat) async {
    // Confirmation avant suppression
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A3A5C),
        title: const Text(
          "Confirmer suppression",
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          "Supprimer $immat ?",
          style: const TextStyle(color: Color(0xFF8AAFCF)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Annuler",
                style: TextStyle(color: Color(0xFF8AAFCF))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent),
            child: const Text("Supprimer",
                style: TextStyle(color: Colors.white)),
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

  // ── Ouvrir formulaire (ajout ou modification) ───────
  void _openForm({Map? vehicle}) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0C2340),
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

  // ── Interface ───────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0C2340),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            const Icon(Icons.directions_car,
                color: Color(0xFF185FA5), size: 20),
            const SizedBox(width: 8),
            Text(
              "Véhicules (${_vehicles.length})",
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadVehicles,
          ),
        ],
      ),

      // Bouton + pour ajouter
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: const Color(0xFF185FA5),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Ajouter",
            style: TextStyle(color: Colors.white)),
      ),

      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // Chargement
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(
            color: Color(0xFF185FA5)),
      );
    }

    // Erreur
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error,
                color: Colors.redAccent, size: 48),
            const SizedBox(height: 12),
            Text(_error!,
                style: const TextStyle(color: Colors.redAccent)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadVehicles,
              icon: const Icon(Icons.refresh),
              label: const Text("Réessayer"),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF185FA5)),
            ),
          ],
        ),
      );
    }

    // Vide
    if (_vehicles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.directions_car,
                color: Color(0xFF8AAFCF), size: 72),
            const SizedBox(height: 16),
            const Text("Aucun véhicule",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text("Appuyez sur + pour en ajouter",
              style: TextStyle(color: Color(0xFF8AAFCF))),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: const Text("Ajouter un véhicule"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF185FA5),
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      );
    }

    // Liste des véhicules
    return RefreshIndicator(
      onRefresh: _loadVehicles,
      color: const Color(0xFF185FA5),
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
        color: const Color(0xFF1A3A5C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: online
              ? const Color(0xFF1D9E75).withOpacity(0.5)
              : Colors.transparent,
          width: 1.5,
        ),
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
                    ? const Color(0xFF1D9E75).withOpacity(0.2)
                    : Colors.grey.withOpacity(0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.local_shipping,
                color: online
                    ? const Color(0xFF1D9E75)
                    : Colors.grey,
                size: 30,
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
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    "${v['marque'] ?? ''} ${v['modele'] ?? ''}",
                    style: const TextStyle(
                        color: Color(0xFF8AAFCF), fontSize: 13),
                  ),
                  if (v['chauffeur'] != null &&
                      v['chauffeur'].toString().isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      "👤 ${v['chauffeur']}",
                      style: const TextStyle(
                          color: Color(0xFF8AAFCF), fontSize: 12),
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
                              ? const Color(0xFF1D9E75).withOpacity(0.2)
                              : Colors.grey.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          online ? "🟢 En ligne" : "⚫ Hors ligne",
                          style: TextStyle(
                            color: online
                                ? const Color(0xFF1D9E75)
                                : Colors.grey,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      // Batterie
                      if (tracker != null) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.battery_full,
                          color: battery > 3
                              ? const Color(0xFF1D9E75)
                              : Colors.redAccent,
                          size: 14,
                        ),
                        Text(
                          " $battery/6",
                          style: const TextStyle(
                              color: Color(0xFF8AAFCF),
                              fontSize: 11),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Menu ⋮
            PopupMenuButton(
              icon: const Icon(Icons.more_vert,
                  color: Color(0xFF8AAFCF)),
              color: const Color(0xFF0C2340),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(children: [
                    Icon(Icons.edit,
                        color: Color(0xFF185FA5), size: 18),
                    SizedBox(width: 10),
                    Text("Modifier",
                        style: TextStyle(color: Colors.white)),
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

  bool get _isEdit => widget.vehicle != null;

  @override
  void initState() {
    super.initState();
    // Si modification — pré-remplir les champs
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
        left: 20, right: 20, top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ── Titre ──────────────────────────────────
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF185FA5).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _isEdit ? Icons.edit : Icons.add,
                  color: const Color(0xFF185FA5),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                _isEdit
                    ? "Modifier le véhicule"
                    : "Nouveau véhicule",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ── Erreur ─────────────────────────────────
          if (_error != null)
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.redAccent),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error,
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
              _chauffeurCtrl, "Chauffeur (optionnel)", Icons.person),
          const SizedBox(height: 24),

          // ── Bouton soumettre ───────────────────────
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _loading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF185FA5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: _loading
                  ? const CircularProgressIndicator(
                      color: Colors.white)
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _isEdit ? Icons.save : Icons.add_circle,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _isEdit
                              ? "Enregistrer"
                              : "Ajouter le véhicule",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl,
      String label, IconData icon) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF8AAFCF)),
        prefixIcon: Icon(icon, color: const Color(0xFF8AAFCF)),
        filled: true,
        fillColor: const Color(0xFF1A3A5C),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
              color: Color(0xFF185FA5), width: 2),
        ),
      ),
    );
  }
}