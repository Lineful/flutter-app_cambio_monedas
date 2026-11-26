import 'package:flutter/material.dart';
import '../modelos/cambio.dart';
import '../modelos/moneda.dart';
import '../modelos/periodo.dart';
import '../servicios/api_servicio.dart';

class ConsultaPantalla extends StatefulWidget {
  const ConsultaPantalla({super.key});

  @override
  State<ConsultaPantalla> createState() => _ConsultaPantallaState();
}

class _ConsultaPantallaState extends State<ConsultaPantalla> {
  final _api = ApiServicio.instancia;
  final _desdeCtrl = TextEditingController(text: '2025-01-01');
  final _hastaCtrl = TextEditingController(text: '2025-01-31');
  final _formato = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  List<Moneda> _monedas = [];
  Moneda? _monedaSeleccionada;
  List<Cambio> _cambios = [];
  bool _cargandoMonedas = true;
  bool _consultando = false;

  @override
  void initState() {
    super.initState();
    _cargarMonedas();
  }

  @override
  void dispose() {
    _desdeCtrl.dispose();
    _hastaCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarMonedas() async {
    try {
      final monedas = await _api.listarMonedas();
      if (!mounted) return;
      setState(() {
        _monedas = monedas;
        _monedaSeleccionada = monedas.isNotEmpty ? monedas.first : null;
        _cargandoMonedas = false;
      });
    } on ApiException catch (e) {
      _manejarError(e);
      if (mounted) setState(() => _cargandoMonedas = false);
    }
  }

  Future<void> _consultar() async {
    final moneda = _monedaSeleccionada;
    if (moneda == null) {
      _mensaje('Selecciona una moneda');
      return;
    }
    final desde = _desdeCtrl.text.trim();
    final hasta = _hastaCtrl.text.trim();

    if (!_fechaValida(desde) || !_fechaValida(hasta)) {
      _mensaje('Las fechas deben tener el formato YYYY-MM-DD');
      return;
    }
    if (DateTime.parse(desde).isAfter(DateTime.parse(hasta))) {
      _mensaje('La fecha "Desde" no puede ser mayor que "Hasta"');
      return;
    }

    setState(() => _consultando = true);
    try {
      final cambios = await _api.listarCambiosPorPeriodo(
          Periodo(idMoneda: moneda.id, desde: desde, hasta: hasta));
      if (!mounted) return;
      setState(() => _cambios = cambios);
      if (cambios.isEmpty) _mensaje('No hay cambios en ese período');
    } on ApiException catch (e) {
      _manejarError(e);
    } finally {
      if (mounted) setState(() => _consultando = false);
    }
  }

  bool _fechaValida(String texto) {
    if (!_formato.hasMatch(texto)) return false;
    final f = DateTime.tryParse(texto);
    if (f == null) return false;
    // descarta fechas inexistentes como 2025-02-31
    final partes = texto.split('-').map(int.parse).toList();
    return f.year == partes[0] && f.month == partes[1] && f.day == partes[2];
  }

  void _manejarError(ApiException e) {
    _mensaje(e.mensaje);
    if (e.sesionInvalida && mounted) {
      _api.cerrarSesion();
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  void _mensaje(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consulta de Cambios de Moneda'),
        titleTextStyle: Theme.of(context).textTheme.titleMedium,
      ),
      body: _cargandoMonedas
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButton<Moneda>(
                    isExpanded: true,
                    value: _monedaSeleccionada,
                    hint: const Text('Selecciona una moneda'),
                    items: _monedas
                        .map((m) => DropdownMenuItem(
                              value: m,
                              child: Text(m.nombre),
                            ))
                        .toList(),
                    onChanged: (m) => setState(() => _monedaSeleccionada = m),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _desdeCtrl,
                    keyboardType: TextInputType.datetime,
                    decoration: const InputDecoration(
                      labelText: 'Desde (YYYY-MM-DD)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _hastaCtrl,
                    keyboardType: TextInputType.datetime,
                    decoration: const InputDecoration(
                      labelText: 'Hasta (YYYY-MM-DD)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: FilledButton.tonal(
                      onPressed: _consultando ? null : _consultar,
                      child: _consultando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Consultar Cambios'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.separated(
                      itemCount: _cambios.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final c = _cambios[i];
                        return ListTile(
                          dense: true,
                          title: Text('Fecha: ${c.fecha}'),
                          subtitle: Text('Valor: ${c.valor}'),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
