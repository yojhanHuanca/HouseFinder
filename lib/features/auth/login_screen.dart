import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/house_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController(text: 'comprador@housefinder.demo');
  final _password = TextEditingController(text: 'Compra2026!');
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HouseProvider>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 25, 24, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: AppColors.forest,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.home_work_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 27),
                  const Text(
                    'Tu próximo hogar\nempieza aquí.',
                    style: TextStyle(
                      fontSize: 34,
                      height: 1.12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Encuentra un lugar que se sienta como tuyo.',
                    style: TextStyle(fontSize: 15, color: AppColors.muted),
                  ),
                  const SizedBox(height: 29),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      prefixIcon: Icon(Icons.alternate_email),
                    ),
                  ),
                  const SizedBox(height: 13),
                  TextField(
                    controller: _password,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => _obscure = !_obscure),
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  if (provider.error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        provider.error!,
                        style: const TextStyle(color: AppColors.danger),
                      ),
                    ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      onPressed: provider.loading
                          ? null
                          : () => _signIn(context, _email.text, _password.text),
                      child: provider.loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Ingresar',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                    ),
                  ),
                  Center(
                    child: TextButton.icon(
                      onPressed: () => _openRegistration(context),
                      icon: const Icon(
                        Icons.person_add_alt_1_outlined,
                        size: 18,
                      ),
                      label: const Text(
                        'Crear cuenta de comprador o anunciante',
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'Acceso de demostración',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _demoButton(
                    context,
                    'Comprador',
                    'comprador@housefinder.demo',
                    'Compra2026!',
                    Icons.search_rounded,
                  ),
                  const SizedBox(height: 9),
                  _demoButton(
                    context,
                    'Anunciante',
                    'anunciante@housefinder.demo',
                    'Publica2026!',
                    Icons.apartment_rounded,
                  ),
                  const SizedBox(height: 9),
                  _demoButton(
                    context,
                    'Administrador',
                    'admin@housefinder.demo',
                    'Admin2026!',
                    Icons.admin_panel_settings_outlined,
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: AppColors.sage,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 18,
                          color: AppColors.forest,
                        ),
                        SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            'Contenido de demostración: los anuncios e imágenes son referenciales y no ofertas verificadas.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.forest,
                              height: 1.4,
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
      ),
    );
  }

  Widget _demoButton(
    BuildContext context,
    String label,
    String email,
    String pass,
    IconData icon,
  ) => OutlinedButton.icon(
    onPressed: () => _signIn(context, email, pass),
    icon: Icon(icon, size: 18),
    label: Text('Entrar como $label'),
    style: OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(46),
      foregroundColor: AppColors.forest,
      side: const BorderSide(color: AppColors.border),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 15),
    ),
  );

  Future<void> _signIn(
    BuildContext context,
    String email,
    String password,
  ) async {
    final ok = await context.read<HouseProvider>().signIn(email, password);
    if (!context.mounted) return;
    if (ok) FocusScope.of(context).unfocus();
  }

  Future<void> _openRegistration(BuildContext context) async {
    final name = TextEditingController();
    final email = TextEditingController();
    final password = TextEditingController();
    var role = 'buyer';
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Crear cuenta'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nombre completo',
                  ),
                ),
                const SizedBox(height: 9),
                TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Correo'),
                ),
                const SizedBox(height: 9),
                TextField(
                  controller: password,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Contraseña (8 caracteres mínimo)',
                  ),
                ),
                const SizedBox(height: 9),
                DropdownButtonFormField<String>(
                  initialValue: role,
                  decoration: const InputDecoration(
                    labelText: 'Tipo de cuenta',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'buyer',
                      child: Text('Comprador / inquilino'),
                    ),
                    DropdownMenuItem(
                      value: 'advertiser',
                      child: Text('Anunciante'),
                    ),
                  ],
                  onChanged: (value) => setState(() => role = value ?? 'buyer'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Crear cuenta'),
            ),
          ],
        ),
      ),
    );
    if (result == true && context.mounted) {
      final ok = await context.read<HouseProvider>().signUp(
        name: name.text,
        email: email.text,
        password: password.text,
        role: role,
      );
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.read<HouseProvider>().error ??
                  'No se pudo crear la cuenta.',
            ),
          ),
        );
      }
    }
    name.dispose();
    email.dispose();
    password.dispose();
  }
}
