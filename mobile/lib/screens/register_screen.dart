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

  bool    _loading      = false;
  bool    _showPassword = false;
  String  _selectedRole = 'client';
  String? _error;
  String? _success;

  // ── Sélection entreprise (liste depuis l'API) ───────
  List   _entreprises    = [];
  int?   _selectedEntId;
  bool   _loadingEnt     = false;

  // ── Couleurs TransitTrack ───────────────────────────
  static const kOrange      = Color(0xFFFF6B00);
  static const kOrangeLight = Color(0xFFFFF3E0);
  static const kWhite       = Colors.white;
  static const kGray        = Color(0xFF888888);
  static const kGrayLight   = Color(0xFFF5F5F5);
  static const kBorder      = Color(0xFFFFCC88);
  static const kDark        = Color(0xFF1A1A1A);

  final List<Map<String, dynamic>> _roles = [
    {
      "value": "client",
      "label": "Client",
      "icon":  Icons.person_outline,
      "desc":  "Suivre mes livraisons",
    },
    {
      "value": "conducteur",
      "label": "Conducteur",
      "icon":  Icons.drive_eta_outlined,
      "desc":  "Gérer mes trajets",
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadEntreprises();
  }

  Future<void> _loadEntreprises() async {
    setState(() => _loadingEnt = true);
    try {
      final res = await http.get(
        Uri.parse(
          'http://localhost:8000/api/users/entreprises/'),
      );
      if (res.statusCode == 200) {
        setState(() {
          _entreprises = jsonDecode(res.body);
          _loadingEnt  = false;
        });
      } else {
        setState(() => _loadingEnt = false);
      }
    } catch (e) {
      setState(() => _loadingEnt = false);
    }
  }

  Future<void> _register() async {
    if (_nomController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _usernameController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      setState(() => _error = "Tous les champs obligatoires sont vides");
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

    setState(() { _loading = true; _error = null; _success = null; });

    try {
      final response = await http.post(
        Uri.parse('http://localhost:8000/api/users/register/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username':      _usernameController.text.trim(),
          'email':         _emailController.text.trim(),
          'password':      _passwordController.text,
          'nom':           _nomController.text.trim(),
          'role':          _selectedRole,
          'entreprise_id': _selectedEntId,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        setState(() {
          _loading = false;
          _success = "Compte créé avec succès ! Redirection...";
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
    final w         = MediaQuery.of(context).size.width;
    final cardWidth = w > 600 ? 520.0 : double.infinity;

    return Scaffold(
      backgroundColor: kGrayLight,
      body: SingleChildScrollView(
        child: Column(
          children: [

            // ── Bandeau orange ────────────────────────
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                top:    MediaQuery.of(context).padding.top + 32,
                bottom: 32,
                left:   24,
                right:  24,
              ),
              color: kOrange,
              child: Row(
                children: [
                  // Bouton retour
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: kWhite,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Logo + titre
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: kWhite,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.location_on,
                      color: kOrange,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("TransitTrack",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: kWhite,
                        ),
                      ),
                      Text("Créer un nouveau compte",
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Carte inscription ─────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 24, vertical: 28),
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

                      // ── Titre ───────────────────────
                      const Text("Informations personnelles",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Remplissez les informations ci-dessous",
                        style: TextStyle(
                            fontSize: 13, color: kGray),
                      ),
                      const SizedBox(height: 24),

                      // ── Succès ──────────────────────
                      if (_success != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: Colors.green.withOpacity(0.4)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_outline,
                                  color: Colors.green, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(_success!,
                                  style: const TextStyle(
                                      color: Colors.green,
                                      fontSize: 13)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // ── Erreur ──────────────────────
                      if (_error != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEEEE),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: Colors.redAccent
                                    .withOpacity(0.4)),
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

                      // ── Nom complet ─────────────────
                      _label("Nom complet *"),
                      const SizedBox(height: 8),
                      _field(_nomController,
                          "Ex: Ahmed Hassan", Icons.person_outline),
                      const SizedBox(height: 16),

                      // ── Email ───────────────────────
                      _label("Adresse email *"),
                      const SizedBox(height: 8),
                      _field(_emailController,
                          "Ex: ahmed@hatech.dj",
                          Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress),
                      const SizedBox(height: 16),

                      // ── Username ────────────────────
                      _label("Nom d'utilisateur *"),
                      const SizedBox(height: 8),
                      _field(_usernameController,
                          "Ex: ahmed.hassan",
                          Icons.account_circle_outlined),
                      const SizedBox(height: 16),

                      // ── Entreprise (texte libre) ────
                      _label("Entreprise (optionnel)"),
                      const SizedBox(height: 8),
                      _field(_entrepriseController,
                          "Ex: HATECH Djibouti",
                          Icons.business_outlined),
                      const SizedBox(height: 24),

                      // ── Sélection entreprise (liste) ─
                      _label("Société de transit *"),
                      const SizedBox(height: 8),
                      _loadingEnt
                          ? const Center(child: CircularProgressIndicator(
                              color: kOrange, strokeWidth: 2))
                          : Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 4),
                              decoration: BoxDecoration(
                                color: kWhite,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: kBorder, width: 1.5),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<int>(
                                  value:       _selectedEntId,
                                  isExpanded:  true,
                                  hint: const Text(
                                    "Choisissez votre société",
                                    style: TextStyle(
                                        color: kGray, fontSize: 13),
                                  ),
                                  icon: const Icon(
                                      Icons.keyboard_arrow_down,
                                      color: kOrange),
                                  items: _entreprises
                                      .map<DropdownMenuItem<int>>((e) {
                                    return DropdownMenuItem<int>(
                                      value: e['id'] as int,
                                      child: Row(children: [
                                        const Icon(
                                            Icons.business_outlined,
                                            color: kOrange, size: 18),
                                        const SizedBox(width: 10),
                                        Text(e['nom'] as String,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: kDark,
                                          )),
                                      ]),
                                    );
                                  }).toList(),
                                  onChanged: (val) => setState(
                                      () => _selectedEntId = val),
                                ),
                              ),
                            ),
                      const SizedBox(height: 24),

                      // ── Séparateur ──────────────────
                      Row(
                        children: [
                          Expanded(child: Divider(
                              color: Colors.grey.withOpacity(0.3))),
                          const Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 12),
                            child: Text("Choisissez votre rôle",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1A1A1A),
                              ),
                            ),
                          ),
                          Expanded(child: Divider(
                              color: Colors.grey.withOpacity(0.3))),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // ── Grille des rôles ────────────
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 2.8,
                        children: _roles.map((role) {
                          final selected =
                              _selectedRole == role['value'];
                          return GestureDetector(
                            onTap: () => setState(
                                () => _selectedRole = role['value']),
                            child: AnimatedContainer(
                              duration:
                                  const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color: selected
                                    ? kOrangeLight
                                    : kGrayLight,
                                borderRadius:
                                    BorderRadius.circular(10),
                                border: Border.all(
                                  color: selected
                                      ? kOrange
                                      : Colors.grey
                                          .withOpacity(0.3),
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    role['icon'] as IconData,
                                    color: selected
                                        ? kOrange
                                        : kGray,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        role['label'] as String,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: selected
                                              ? kOrange
                                              : const Color(0xFF1A1A1A),
                                        ),
                                      ),
                                      Text(
                                        role['desc'] as String,
                                        style: const TextStyle(
                                            fontSize: 10,
                                            color: kGray),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),

                      // ── Séparateur ──────────────────
                      Row(
                        children: [
                          Expanded(child: Divider(
                              color: Colors.grey.withOpacity(0.3))),
                          const Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 12),
                            child: Text("Sécurité",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1A1A1A),
                              ),
                            ),
                          ),
                          Expanded(child: Divider(
                              color: Colors.grey.withOpacity(0.3))),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // ── Mot de passe ────────────────
                      _label("Mot de passe *"),
                      const SizedBox(height: 8),
                      _field(
                        _passwordController,
                        "Minimum 6 caractères",
                        Icons.lock_outline,
                        isPassword: true,
                      ),
                      const SizedBox(height: 16),

                      // ── Confirmer mot de passe ──────
                      _label("Confirmer le mot de passe *"),
                      const SizedBox(height: 8),
                      _field(
                        _confirmController,
                        "Retapez votre mot de passe",
                        Icons.lock_outline,
                        isPassword: true,
                      ),
                      const SizedBox(height: 28),

                      // ── Bouton créer ────────────────
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _register,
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
                                    Icon(Icons.person_add_outlined,
                                        color: kWhite, size: 20),
                                    SizedBox(width: 8),
                                    Text(
                                      "Créer mon compte",
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: kWhite,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ── Lien login ──────────────────
                      Center(
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            const Text(
                              "Déjà un compte ? ",
                              style: TextStyle(
                                  color: kGray, fontSize: 13),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: const Text(
                                "Se connecter",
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
                "© 2026 youssouf Mahdi houssein Djibouti — TransitTrack",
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

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Color(0xFF1A1A1A),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String hint,
    IconData icon, {
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword && !_showPassword,
      keyboardType: keyboardType,
      style: const TextStyle(
          fontSize: 14, color: Color(0xFF1A1A1A)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
            color: kGray, fontSize: 13),
        prefixIcon: Icon(icon, color: kGray, size: 20),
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
      ),
    );
  }
}