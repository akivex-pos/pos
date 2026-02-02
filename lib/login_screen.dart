import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'api_service.dart';
import 'services/auth_service.dart';
import 'screens/onboarding/saas_onboarding_screen.dart';
import 'main.dart'; // para kError, kTextSecondary

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _apiService = ApiService();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    debugPrint('[LoginScreen] -> Intentando login para: $email');

    try {
      final response = await _apiService.login(email, password);

      final token = response['token'] as String?;
      final role = response['role']?.toString();
      final username = response['username']?.toString();

      if (token == null || role == null || username == null) {
        throw 'La respuesta del servidor no es válida (faltan campos).';
      }

      if (!mounted) return;

      await Provider.of<AuthService>(context, listen: false).login(
        token: token,
        role: role,
        username: username,
      );
    } catch (e) {
      debugPrint('[LoginScreen] -> ERROR durante el login: $e');
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return InputDecoration(
      labelText: label,
      labelStyle: theme.textTheme.labelMedium?.copyWith(
        color: kTextSecondary,
      ),
      prefixIcon: Icon(icon, color: kTextSecondary),
      suffixIcon: suffix,
      filled: true,
      fillColor: theme.inputDecorationTheme.fillColor,
      border: theme.inputDecorationTheme.border,
      enabledBorder: theme.inputDecorationTheme.enabledBorder,
      focusedBorder: theme.inputDecorationTheme.focusedBorder,
      errorBorder: theme.inputDecorationTheme.errorBorder,
      focusedErrorBorder: theme.inputDecorationTheme.focusedErrorBorder,
      errorStyle: theme.inputDecorationTheme.errorStyle ??
          const TextStyle(
            color: kError,
            fontSize: 12,
          ),
      hintStyle: const TextStyle(color: kTextSecondary),
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ).copyWith(
      errorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: kError, width: 1.4),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: kError, width: 1.6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryBg = Color(0xFF020617);
    const cardBg = Color(0xFF111827);
    const accent = Color(0xFF2563EB);
    const accentSecondary = Color(0xFFF97316);

    return Scaffold(
      backgroundColor: primaryBg,
      body: Center(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 900;

            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isWide)
                  Expanded(
                    flex: 5,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 48,
                        vertical: 32,
                      ),
                      child: _BrandPanel(
                        accent: accent,
                        accentSecondary: accentSecondary,
                      ),
                    ),
                  ),
                Expanded(
                  flex: isWide ? 5 : 10,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24.0),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Card(
                          color: cardBg,
                          elevation: 10,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment:
                                CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color:
                                          accent.withOpacity(0.14),
                                          borderRadius:
                                          BorderRadius.circular(16),
                                        ),
                                        child: const Icon(
                                          Icons.point_of_sale_rounded,
                                          size: 30,
                                          color: accent,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'MicroDato POS',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFF5F5F5),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Inicio de sesión seguro para tu restaurante',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.grey[400],
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 28),
                                  TextFormField(
                                    controller: _emailController,
                                    keyboardType:
                                    TextInputType.emailAddress,
                                    style: const TextStyle(
                                      color: Color(0xFF050505),
                                    ),
                                    decoration: _inputDecoration(
                                      label: 'Correo electrónico',
                                      icon: Icons.email_outlined,
                                    ),
                                    validator: (value) {
                                      final v = value?.trim() ?? '';
                                      if (v.isEmpty) {
                                        return 'El correo es obligatorio';
                                      }
                                      if (!v.contains('@')) {
                                        return 'Correo inválido';
                                      }
                                      return null;
                                    },
                                    onFieldSubmitted: (_) => _login(),
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    controller: _passwordController,
                                    obscureText: _obscurePassword,
                                    style: const TextStyle(
                                      color: Color(0xFF050505),
                                    ),
                                    decoration: _inputDecoration(
                                      label: 'Contraseña',
                                      icon: Icons.lock_outline,
                                      suffix: IconButton(
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons
                                              .visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: kTextSecondary,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _obscurePassword =
                                            !_obscurePassword;
                                          });
                                        },
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null ||
                                          value.isEmpty) {
                                        return 'La contraseña es obligatoria';
                                      }
                                      if (value.length < 4) {
                                        return 'La contraseña es muy corta';
                                      }
                                      return null;
                                    },
                                    onFieldSubmitted: (_) => _login(),
                                  ),
                                  const SizedBox(height: 8),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: () {
                                        // TODO: flujo de recuperación
                                      },
                                      child: const Text(
                                        '¿Olvidaste tu contraseña?',
                                        style: TextStyle(
                                          color: Color(0xFFF5F5F5),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  if (_isLoading)
                                    const Center(
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 8.0,
                                        ),
                                        child: CircularProgressIndicator(
                                          valueColor:
                                          AlwaysStoppedAnimation<Color>(
                                            accent,
                                          ),
                                        ),
                                      ),
                                    )
                                  else
                                    SizedBox(
                                      height: 48,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: accent,
                                          foregroundColor:
                                          const Color(0xFFF5F5F5),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(12),
                                          ),
                                        ),
                                        onPressed: _login,
                                        child: const Text(
                                          'INICIAR SESIÓN',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (_errorMessage != null)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          top: 16.0),
                                      child: Text(
                                        _errorMessage!,
                                        style: const TextStyle(
                                          color: kError,
                                          fontSize: 13,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  const SizedBox(height: 20),
                                  const Divider(color: Colors.white10),
                                  const SizedBox(height: 10),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) =>
                                          const SaasOnboardingScreen(),
                                        ),
                                      );
                                    },
                                    child: const Text(
                                      '¿Eres nuevo? Registra tu empresa aquí',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: accentSecondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel({
    required this.accent,
    required this.accentSecondary,
  });

  final Color accent;
  final Color accentSecondary;

  @override
  Widget build(BuildContext context) {
    const textOnDark = Color(0xFFF5F5F5);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'MicroDato POS SaaS',
          style: TextStyle(
            color: textOnDark,
            fontSize: 30,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Control total sobre tus restaurantes, multiempresa, roles y analítica en tiempo real.',
          style: TextStyle(
            color: Colors.grey[300],
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _FeatureChip(
              icon: Icons.layers_outlined,
              label: 'Multiempresa',
              color: accent,
            ),
            _FeatureChip(
              icon: Icons.admin_panel_settings_outlined,
              label: 'Roles avanzados',
              color: accentSecondary,
            ),
            _FeatureChip(
              icon: Icons.insights_outlined,
              label: 'Reportes en tiempo real',
              color: Colors.tealAccent.shade400,
            ),
          ],
        ),
      ],
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    const textOnDark = Color(0xFFF5F5F5);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.6), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: textOnDark,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
