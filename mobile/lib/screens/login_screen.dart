import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'register_screen.dart';
import 'dashboards/super_admin_dashboard.dart';
import 'dashboards/admin_dashboard.dart';
import 'dashboards/gestionnaire_dashboard.dart';
import 'dashboards/conducteur_dashboard.dart';
import 'dashboards/client_dashboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool    _loading      = false;
  bool    _showPassword = false;
  String? _error;

  // ── Couleurs TransitTrack ───────────────────────────
  static const kOrange     = Color(0xFFFF6B00);
  static const kOrangeLight= Color(0xFFFFF3E0);
  static const kWhite      = Colors.white;
  static const kGray       = Color(0xFF888888);
  static const kGrayLight  = Color(0xFFF5F5F5);
  static const kBorder     = Color(0xFFFFCC88);

  Future<void> _login() async {
    if (_usernameController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      setState(() => _error = "Veuillez remplir tous les champs");
      return;
    }
    setState(() { _loading = true; _error = null; });

    try {
      final loginRes = await http.post(
        Uri.parse('http://localhost:8000/api/auth/login/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': _usernameController.text.trim(),
          'password': _passwordController.text,
        }),
      );

      if (loginRes.statusCode != 200) {
        setState(() {
          _loading = false;
          _error   = "Nom d'utilisateur ou mot de passe incorrect";
        });
        return;
      }

      final token = jsonDecode(loginRes.body)['access'] as String;

      final meRes = await http.get(
        Uri.parse('http://localhost:8000/api/users/me/'),
        headers: {'Authorization': 'Bearer $token'},
      );

      String role = 'client';
      if (meRes.statusCode == 200) {
        final userData = jsonDecode(meRes.body);
        role = userData['profile']?['role'] ?? 'client';
      }

      if (!mounted) return;

      Widget dashboard;
      switch (role) {
        case 'super_admin':
          dashboard = SuperAdminDashboard(token: token);
          break;
        case 'admin':
          dashboard = AdminDashboard(token: token);
          break;
        case 'gestionnaire':
          dashboard = GestionnaireDashboard(token: token);
          break;
        case 'conducteur':
          dashboard = ConducteurDashboard(token: token);
          break;
        default:
          dashboard = ClientDashboard(token: token);
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => dashboard),
      );
    } catch (e) {
      setState(() {
        _loading = false;
        _error   = "Impossible de contacter le serveur";
      });
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final cardWidth = w > 600 ? 480.0 : double.infinity;

    return Scaffold(
      backgroundColor: kGrayLight,
      body: SingleChildScrollView(
        child: Column(
          children: [

            // ── Bandeau orange en haut ────────────────
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                top:    MediaQuery.of(context).padding.top + 48,
                bottom: 48,
                left:   24,
                right:  24,
              ),
              color: kOrange,
              child: Column(
                children: [
                  // Logo
                  Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      color: kWhite,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.location_on,
                      color: kOrange,
                      size: 44,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Nom app
                  const Text(
                    "TransitTrack",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: kWhite,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "Suivi GPS de flotte — HATECH",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),

            // ── Carte de connexion ────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 24, vertical: 32),
              child: Center(
                child: Container(
                  width: cardWidth,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: kWhite,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // ── Titre carte ─────────────────
                      const Text(
                        "Connexion",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Connectez-vous à votre espace",
                        style: TextStyle(
                          fontSize: 13,
                          color: kGray,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // ── Erreur ──────────────────────
                      if (_error != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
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
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // ── Label Username ──────────────
                      const Text("Nom d'utilisateur",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildField(
                        controller: _usernameController,
                        hint: "Entrez votre nom d'utilisateur",
                        icon: Icons.person_outline,
                      ),
                      const SizedBox(height: 20),

                      // ── Label Password ──────────────
                      const Text("Mot de passe",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildField(
                        controller: _passwordController,
                        hint: "Entrez votre mot de passe",
                        icon: Icons.lock_outline,
                        isPassword: true,
                      ),
                      const SizedBox(height: 8),

                      // ── Mot de passe oublié ─────────
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {},
                          child: const Text(
                            "Mot de passe oublié ?",
                            style: TextStyle(
                              fontSize: 13,
                              color: kOrange,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // ── Bouton Se connecter ─────────
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kOrange,
                            foregroundColor: kWhite,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _loading
                              ? const SizedBox(
                                  width: 22, height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Se connecter",
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: kWhite,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Icon(Icons.arrow_forward,
                                        color: kWhite, size: 18),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ── Divider ─────────────────────
                      Row(
                        children: [
                          Expanded(child: Divider(
                              color: Colors.grey.withOpacity(0.3))),
                          const Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 12),
                            child: Text("ou",
                              style: TextStyle(
                                  color: kGray, fontSize: 13)),
                          ),
                          Expanded(child: Divider(
                              color: Colors.grey.withOpacity(0.3))),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // ── Lien inscription ────────────
                      Center(
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            const Text(
                              "Pas encore de compte ? ",
                              style: TextStyle(
                                  color: kGray, fontSize: 13),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const RegisterScreen(),
                                ),
                              ),
                              child: const Text(
                                "S'inscrire",
                                style: TextStyle(
                                  color: kOrange,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Footer ───────────────────────────────
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Text(
                "© 2026 youssous MAhdi Houssein Djibouti — TransitTrack",
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.withOpacity(0.6),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword && !_showPassword,
      style: const TextStyle(
        fontSize: 14,
        color: Color(0xFF1A1A1A),
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
            color: kGray, fontSize: 13),
        prefixIcon: Icon(icon,
            color: kGray, size: 20),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  _showPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: kGray,
                  size: 20,
                ),
                onPressed: () => setState(
                    () => _showPassword = !_showPassword),
              )
            : null,
        filled: true,
        fillColor: kWhite,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
              color: kBorder, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
              color: kOrange, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
              color: Colors.redAccent, width: 1.5),
        ),
      ),
    );
  }
}