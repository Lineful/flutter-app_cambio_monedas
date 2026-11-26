import 'package:flutter/foundation.dart';

class ApiConfig {
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  static const List<String> rutasLogin = [
    '/api/usuarios/validar',
    '/api/usuarios/login',
  ];
  static const List<String> rutasListarMonedas = [
    '/api/monedas/listar',
    '/api/monedas',
  ];
  static const List<String> rutasCambiosPorPeriodo = [
    '/api/monedas/listarporperiodo',
    '/api/monedas/cambiosporperiodo',
  ];
}
