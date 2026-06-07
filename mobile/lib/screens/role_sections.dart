import 'package:flutter/material.dart';
import 'vehicles_screen.dart';
import 'map_screen.dart';

// ── Section Super Admin / Admin ─────────────────────────
class _AdminSection extends StatelessWidget {
  final String token;
  final String role;
  const _AdminSection({required this.token, required this.role});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Administration",
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _QuickAction(
              icon:  Icons.directions_car,
              label: "Véhicules",
              color: const Color(0xFF185FA5),
              onTap: () => Navigator.push(context,
                MaterialPageRoute(
                  builder: (_) => VehiclesScreen(token: token),
                )),
            ),
            const SizedBox(width: 10),
            _QuickAction(
              icon:  Icons.map,
              label: "Carte",
              color: const Color(0xFF1D9E75),
              onTap: () => Navigator.push(context,
                MaterialPageRoute(
                  builder: (_) => MapScreen(token: token),
                )),
            ),
            const SizedBox(width: 10),
            _QuickAction(
              icon:  Icons.people,
              label: "Utilisateurs",
              color: const Color(0xFFEF9F27),
              onTap: () {},
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

// ── Section Gestionnaire ────────────────────────────────
class _GestionnaireSection extends StatelessWidget {
  final String token;
  const _GestionnaireSection({required this.token});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Gestion de flotte",
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _QuickAction(
              icon:  Icons.map,
              label: "Carte live",
              color: const Color(0xFF1D9E75),
              onTap: () => Navigator.push(context,
                MaterialPageRoute(
                  builder: (_) => MapScreen(token: token),
                )),
            ),
            const SizedBox(width: 10),
            _QuickAction(
              icon:  Icons.history,
              label: "Historique",
              color: const Color(0xFF185FA5),
              onTap: () {},
            ),
            const SizedBox(width: 10),
            _QuickAction(
              icon:  Icons.notifications,
              label: "Alertes",
              color: const Color(0xFFE24B4A),
              onTap: () {},
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

// ── Section Conducteur ──────────────────────────────────
class _ConducteurSection extends StatelessWidget {
  const _ConducteurSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A3A5C),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: const Color(0xFFEF9F27).withOpacity(0.3)),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(Icons.person, color: Color(0xFFEF9F27)),
              SizedBox(width: 8),
              Text("Mon véhicule",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _InfoChip(label: "Statut", value: "En service",
                  color: Color(0xFF1D9E75)),
              _InfoChip(label: "Vitesse", value: "0 km/h",
                  color: Color(0xFF185FA5)),
              _InfoChip(label: "Trajet", value: "0 km",
                  color: Color(0xFFEF9F27)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Section Client ──────────────────────────────────────
class _ClientSection extends StatelessWidget {
  const _ClientSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A3A5C),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Column(
        children: [
          Row(
            children: [
              Icon(Icons.local_shipping,
                  color: Color(0xFF8AAFCF)),
              SizedBox(width: 8),
              Text("Mes livraisons",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text("Aucune livraison en cours",
            style: TextStyle(color: Color(0xFF8AAFCF)),
          ),
        ],
      ),
    );
  }
}

// ── Widgets utilitaires ─────────────────────────────────
class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String   label;
  final Color    color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 6),
              Text(label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;
  final Color  color;

  const _InfoChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(label,
          style: const TextStyle(
              color: Color(0xFF8AAFCF), fontSize: 11),
        ),
      ],
    );
  }
}