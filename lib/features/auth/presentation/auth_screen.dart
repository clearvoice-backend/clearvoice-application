import 'package:flutter/material.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../home/presentation/home_screen.dart';
import '../data/auth_repository.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _ageController = TextEditingController();
  final _originController = TextEditingController();

  // Valeurs conformes à la contrainte CHECK de la BDD : 'homme' | 'femme' | 'autre'
  String _selectedSex = 'femme';

  final _repo = AuthRepository();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _confirmPasswordController.dispose();
    _ageController.dispose();
    _originController.dispose();
    super.dispose();
  }

  // ─── Actions ───────────────────────────────────────────────────────────────

  Future<void> _handleLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);

    final result = await _repo.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success'] == true) {
      _showSnack(result['message'], isError: false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    } else {
      _showSnack(result['message'], isError: true);
    }
  }

  Future<void> _handleSignUp() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_passwordController.text.trim() !=
        _confirmPasswordController.text.trim()) {
      _showSnack('Les mots de passe ne correspondent pas.', isError: true);
      return;
    }

    final age = int.tryParse(_ageController.text.trim());
    if (age == null || age < 1 || age > 120) {
      _showSnack('Veuillez entrer un âge valide.', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    final result = await _repo.signUp(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      nom: _nameController.text.trim(),
      age: age,
      sexe: _selectedSex,           // déjà 'homme' | 'femme' | 'autre'
      origine: _originController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success'] == true) {
      _showSnack(result['message'], isError: false, duration: 4);
      // Retour vers l'écran de connexion et nettoyage
      setState(() {
        _isLogin = true;
        _nameController.clear();
        _ageController.clear();
        _originController.clear();
        _confirmPasswordController.clear();
        _passwordController.clear();
      });
    } else {
      _showSnack(result['message'], isError: true);
    }
  }

  void _showSnack(String msg, {bool isError = false, int duration = 3}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? const Color(0xFFE53E3E) : const Color(0xFF34A853),
        duration: Duration(seconds: duration),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ─── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),

                  // ── Logo ──────────────────────────────────────────────────
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF34A853), Color(0xFF4FC3F7)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text('🎤', style: TextStyle(fontSize: 24)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'ClearVoice',
                        style: TextStyle(
                          color: Color(0xFF2C3E50),
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Rééducation vocale par IA',
                        style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  // ── Toggle Connexion / Inscription ────────────────────────
                  _buildToggle(),
                  const SizedBox(height: 32),

                  // ── Champs du formulaire ──────────────────────────────────
                  if (_isLogin) ...[
                    _buildField(
                      controller: _emailController,
                      label: 'Email',
                      placeholder: 'Entrez votre email',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: _validateEmail,
                    ),
                    const SizedBox(height: 16),
                    _buildField(
                      controller: _passwordController,
                      label: 'Mot de passe',
                      placeholder: 'Entrez votre mot de passe',
                      icon: Icons.lock_outlined,
                      obscure: _obscurePassword,
                      onToggleObscure: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      validator: _validatePassword,
                    ),
                  ] else ...[
                    _buildField(
                      controller: _nameController,
                      label: 'Nom complet',
                      placeholder: 'Entrez votre nom',
                      icon: Icons.person_outlined,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Nom requis' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildField(
                      controller: _ageController,
                      label: 'Âge',
                      placeholder: 'Entrez votre âge',
                      icon: Icons.cake_outlined,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        if (n == null || n < 1 || n > 120) {
                          return 'Âge invalide';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildField(
                      controller: _originController,
                      label: 'Origine',
                      placeholder: 'Entrez votre origine',
                      icon: Icons.public_outlined,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Origine requise' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildSexDropdown(),
                    const SizedBox(height: 16),
                    _buildField(
                      controller: _emailController,
                      label: 'Email',
                      placeholder: 'Entrez votre email',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: _validateEmail,
                    ),
                    const SizedBox(height: 16),
                    _buildField(
                      controller: _passwordController,
                      label: 'Mot de passe',
                      placeholder: 'Créez un mot de passe (min. 6 caractères)',
                      icon: Icons.lock_outlined,
                      obscure: _obscurePassword,
                      onToggleObscure: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      validator: _validatePassword,
                    ),
                    const SizedBox(height: 16),
                    _buildField(
                      controller: _confirmPasswordController,
                      label: 'Confirmer le mot de passe',
                      placeholder: 'Confirmez votre mot de passe',
                      icon: Icons.lock_outlined,
                      obscure: _obscureConfirmPassword,
                      onToggleObscure: () => setState(() =>
                          _obscureConfirmPassword = !_obscureConfirmPassword),
                      validator: (v) => (v == null || v.isEmpty)
                          ? 'Confirmation requise'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "En créant un compte, vous acceptez nos Conditions d'utilisation et notre Politique de confidentialité.",
                      style: TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // ── Bouton principal ──────────────────────────────────────
                  _buildSubmitButton(),

                  const SizedBox(height: 24),

                  // ── Lien bascule ──────────────────────────────────────────
                  Center(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _isLogin = !_isLogin;
                        _formKey.currentState?.reset();
                      }),
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: _isLogin
                                  ? 'Pas encore de compte ? '
                                  : 'Déjà inscrit ? ',
                              style: const TextStyle(
                                color: Color(0xFF6B7280),
                                fontSize: 12,
                              ),
                            ),
                            TextSpan(
                              text: _isLogin ? 'Inscrivez-vous' : 'Connectez-vous',
                              style: const TextStyle(
                                color: Color(0xFF34A853),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── Widgets helpers ───────────────────────────────────────────────────────

  Widget _buildToggle() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF34A853).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          _toggleTab(label: 'Connexion', selected: _isLogin, onTap: () {
            setState(() { _isLogin = true; _formKey.currentState?.reset(); });
          }),
          _toggleTab(label: 'Inscription', selected: !_isLogin, onTap: () {
            setState(() { _isLogin = false; _formKey.currentState?.reset(); });
          }),
        ],
      ),
    );
  }

  Widget _toggleTab({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    colors: [Color(0xFF34A853), Color(0xFF4FC3F7)],
                  )
                : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF6B7280),
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String placeholder,
    required IconData icon,
    bool obscure = false,
    VoidCallback? onToggleObscure,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        GlassCard(
          padding: EdgeInsets.zero,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: Icon(icon,
                    color: const Color(0xFF34A853).withOpacity(0.6), size: 20),
              ),
              Expanded(
                child: TextFormField(
                  controller: controller,
                  obscureText: obscure,
                  keyboardType: keyboardType,
                  validator: validator,
                  style: const TextStyle(color: Color(0xFF2C3E50), fontSize: 14),
                  decoration: InputDecoration(
                    hintText: placeholder,
                    hintStyle:
                        const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                    border: InputBorder.none,
                    errorBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    errorStyle: const TextStyle(fontSize: 11, height: 0.8),
                  ),
                ),
              ),
              if (onToggleObscure != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: GestureDetector(
                    onTap: onToggleObscure,
                    child: Icon(
                      obscure ? Icons.visibility_off : Icons.visibility,
                      color: const Color(0xFF34A853).withOpacity(0.6),
                      size: 20,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSexDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Sexe',
          style: TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        GlassCard(
          padding: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Icon(Icons.wc_outlined,
                    color: const Color(0xFF34A853).withOpacity(0.6), size: 20),
                const SizedBox(width: 14),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedSex,
                      isExpanded: true,
                      dropdownColor: Colors.white,
                      style: const TextStyle(
                          color: Color(0xFF2C3E50), fontSize: 14),
                      // Valeurs conformes à la contrainte CHECK Supabase
                      items: const [
                        DropdownMenuItem(value: 'femme', child: Text('Femme')),
                        DropdownMenuItem(value: 'homme', child: Text('Homme')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedSex = v);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF34A853), Color(0xFF4FC3F7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF34A853).withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLoading
              ? null
              : (_isLogin ? _handleLogin : _handleSignUp),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    ),
                  )
                : Text(
                    _isLogin ? 'Se connecter' : 'Créer un compte',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
          ),
        ),
      ),
    );
  }

  // ─── Validateurs ──────────────────────────────────────────────────────────

  String? _validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email requis';
    final emailRegex = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(v.trim())) return 'Email invalide';
    return null;
  }

  String? _validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'Mot de passe requis';
    if (!_isLogin && v.length < 6) {
      return 'Minimum 6 caractères';
    }
    return null;
  }
}