import 'package:flutter/material.dart';
import '../servicios/api_servicio.dart';
import 'consulta_pantalla.dart';

class LoginPantalla extends StatefulWidget {
  const LoginPantalla({super.key});

  @override
  State<LoginPantalla> createState() => _LoginPantallaState();
}

class _LoginPantallaState extends State<LoginPantalla> {
  final _usuarioCtrl = TextEditingController();
  final _claveCtrl = TextEditingController();
  bool _cargando = false;

  @override
  void dispose() {
    _usuarioCtrl.dispose();
    _claveCtrl.dispose();
    super.dispose();
  }

  Future<void> _iniciarSesion() async {
    final usuario = _usuarioCtrl.text.trim();
    final clave = _claveCtrl.text;

    if (usuario.isEmpty || clave.isEmpty) {
      _mensaje('Ingresa usuario y clave');
      return;
    }

    setState(() => _cargando = true);
    try {
      await ApiServicio.instancia.login(usuario, clave);
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ConsultaPantalla()),
      );
    } on ApiException catch (e) {
      _mensaje(e.mensaje);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _mensaje(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _usuarioCtrl,
                decoration: const InputDecoration(labelText: 'Usuario:'),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _claveCtrl,
                decoration: const InputDecoration(labelText: 'Clave:'),
                obscureText: true,
                onSubmitted: (_) => _iniciarSesion(),
              ),
              const SizedBox(height: 24),
              Center(
                child: FilledButton.tonal(
                  onPressed: _cargando ? null : _iniciarSesion,
                  child: _cargando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Iniciar sesión'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
