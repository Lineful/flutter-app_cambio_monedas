import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../modelos/cambio.dart';
import '../modelos/moneda.dart';
import '../modelos/periodo.dart';

class ApiException implements Exception {
  final String mensaje;
  final int? codigo;
  ApiException(this.mensaje, {this.codigo});

  bool get sesionInvalida => codigo == 401 || codigo == 403;

  @override
  String toString() => mensaje;
}

class ApiServicio {
  ApiServicio._();
  static final ApiServicio instancia = ApiServicio._();

  String? _token;
  bool get autenticado => _token != null && _token!.isNotEmpty;

  Map<String, String> get _cabeceras => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (autenticado) 'Authorization': 'Bearer $_token',
      };

  Future<http.Response> _enviar(Future<http.Response> Function() peticion) async {
    try {
      return await peticion().timeout(const Duration(seconds: 15));
    } on Exception {
      throw ApiException(
          'No se pudo conectar con el servidor. Verifica que la API esté '
          'encendida en ${ApiConfig.baseUrl}');
    }
  }

  Future<http.Response> _probarRutas(
    List<String> rutas,
    Future<http.Response> Function(Uri) peticion, {
    String sufijo = '',
  }) async {
    http.Response? ultima;
    for (final ruta in rutas) {
      final uri = Uri.parse('${ApiConfig.baseUrl}$ruta$sufijo');
      final resp = await _enviar(() => peticion(uri));
      if (resp.statusCode >= 200 && resp.statusCode < 300) return resp;
      ultima = resp;
    }
    return ultima!;
  }

  Future<void> login(String usuario, String clave) async {
    final sufijo =
        '/${Uri.encodeComponent(usuario)}/${Uri.encodeComponent(clave)}';
    final resp = await _probarRutas(
      ApiConfig.rutasLogin,
      (u) => http.get(u, headers: {'Accept': 'application/json'}),
      sufijo: sufijo,
    );

    if (resp.statusCode != 200) {
      throw ApiException('No se pudo iniciar sesión (error ${resp.statusCode})',
          codigo: resp.statusCode);
    }

    final cuerpo = utf8.decode(resp.bodyBytes).trim();
    String? token;
    try {
      final data = jsonDecode(cuerpo);
      if (data is Map<String, dynamic>) token = data['token'] as String?;
      if (data is String) token = data;
    } catch (_) {
      token = cuerpo;
    }

    if (token == null || token.isEmpty) {
      throw ApiException('Usuario o clave incorrectos');
    }
    _token = token;
  }

  void cerrarSesion() => _token = null;

  Future<List<Moneda>> listarMonedas() async {
    final resp = await _probarRutas(
      ApiConfig.rutasListarMonedas,
      (u) => http.get(u, headers: _cabeceras),
    );
    _validar(resp);
    final lista = jsonDecode(utf8.decode(resp.bodyBytes)) as List<dynamic>;
    return lista.map((e) => Moneda.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Cambio>> listarCambiosPorPeriodo(Periodo periodo) async {
    final cuerpo = jsonEncode(periodo.toJson());
    final resp = await _probarRutas(
      ApiConfig.rutasCambiosPorPeriodo,
      (u) => http.post(u, headers: _cabeceras, body: cuerpo),
    );
    _validar(resp);
    final lista = jsonDecode(utf8.decode(resp.bodyBytes)) as List<dynamic>;
    return lista.map((e) => Cambio.fromJson(e as Map<String, dynamic>)).toList();
  }

  void _validar(http.Response resp) {
    if (resp.statusCode == 401 || resp.statusCode == 403) {
      throw ApiException('La sesión expiró. Inicia sesión de nuevo.',
          codigo: resp.statusCode);
    }
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw ApiException('Error del servidor (${resp.statusCode})',
          codigo: resp.statusCode);
    }
  }
}