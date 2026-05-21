import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nomController        = TextEditingController();
  final _emailController      = TextEditingController();
  final _usernameController   = TextEditingController();
  final _passwordController   = TextEditingController();
  final _confirmController    = TextEditingController();
  final _entrepriseController = TextEditingController();

  bool _loading      = false;
  bool _showPassword = false;
  String? _error;
  String? _success;

  void _register() async {
    // ── Validation ────────────────────────────────
    if (_nomController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _usernameController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      setState(() => _error = "Tous les champs sont obligatoires");
      return;
    }

    if (_passwordController.text != _confirmController.text) {
      setState(() => _error = "Les mots de passe ne correspondent pas");
      return;
    }

    if (_passwordController.text.length < 6) {
      setState(() => _error = "Mot de passe trop court — minimum 6 caractères");
      return;
    }

    if (!_emailController.text.contains('@')) {
      setState(() => _error = "Email invalide");
      return;
    }

    setState(() {
      _loading = true;
      _error   = null;
      _success = null;
    });

    try {
      // ── Appel API Django ──────────────────────────
      final response = await http.post(
       Uri.parse('http://localhost:8000/api/users/register/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username':   _usernameController.text.trim(),
          'email':      _emailController.text.trim(),
          'password':   _passwordController.text,
          'nom':        _nomController.text.trim(),
          'entreprise': _entrepriseController.text.trim(),
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        setState(() {
          _loading = false;
          _success = "Compte créé avec succès ! Vous pouvez vous connecter.";
        });

        await Future.delayed(const Duration(seconds: 2));

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );
        }
      } else {
        setState(() {
          _loading = false;
          _error   = data['error'] ?? "Erreur lors de l'inscription";
        });
      }
    } catch (e) {
      setState(() {
        _loading = false;
        _error   = "Impossible de contacter le serveur";
      });
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _entrepriseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C2340),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0C2340),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Créer un compte",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [

            // ── Logo ────────────────────────────────
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFF185FA5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.person_add,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "TransitTrack",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const Text(
              "Nouveau compte",
              style: TextStyle(
                color: Color(0xFF8AAFCF),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 28),

            // ── Message succès ───────────────────────
            if (_success != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1D9E75).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF1D9E75)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Color(0xFF1D9E75),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _success!,
                        style: const TextStyle(
                          color: Color(0xFF1D9E75),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // ── Message erreur ───────────────────────
            if (_error != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.redAccent),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error, color: Colors.redAccent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    ),
                  ],
                ),
              ),

            // ── Nom complet ──────────────────────────
            _buildField(
              controller: _nomController,
              label: "Nom complet",
              icon: Icons.person,
            ),
            const SizedBox(height: 14),

            // ── Email ────────────────────────────────
            _buildField(
              controller: _emailController,
              label: "Email",
              icon: Icons.email,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 14),

            // ── Nom d'utilisateur ────────────────────
            _buildField(
              controller: _usernameController,
              label: "Nom d'utilisateur",
              icon: Icons.account_circle,
            ),
            const SizedBox(height: 14),

            // ── Entreprise ───────────────────────────
            _buildField(
              controller: _entrepriseController,
              label: "Entreprise (optionnel)",
              icon: Icons.business,
            ),
            const SizedBox(height: 14),

            // ── Mot de passe ─────────────────────────
            _buildField(
              controller: _passwordController,
              label: "Mot de passe",
              icon: Icons.lock,
              isPassword: true,
            ),
            const SizedBox(height: 14),

            // ── Confirmer mot de passe ───────────────
            _buildField(
              controller: _confirmController,
              label: "Confirmer mot de passe",
              icon: Icons.lock_outline,
              isPassword: true,
            ),
            const SizedBox(height: 28),

            // ── Bouton inscription ───────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : _register,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D9E75),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_add, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            "Créer mon compte",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 20),

            // ── Lien vers login ──────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Déjà un compte ? ",
                  style: TextStyle(color: Color(0xFF8AAFCF)),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Text(
                    "Se connecter",
                    style: TextStyle(
                      color: Color(0xFF185FA5),
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword && !_showPassword,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF8AAFCF)),
        prefixIcon: Icon(icon, color: const Color(0xFF8AAFCF)),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  _showPassword
                      ? Icons.visibility_off
                      : Icons.visibility,
                  color: const Color(0xFF8AAFCF),
                ),
                onPressed: () =>
                    setState(() => _showPassword = !_showPassword),
              )
            : null,
        filled: true,
        fillColor: const Color(0xFF1A3A5C),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFF185FA5),
            width: 2,
          ),
        ),
      ),
    );
  }
}