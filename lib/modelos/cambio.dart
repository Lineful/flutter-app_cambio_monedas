class Cambio {
  final int id;
  final double valor;
  final String fecha; // yyyy-MM-dd

  Cambio({required this.id, required this.valor, required this.fecha});

  factory Cambio.fromJson(Map<String, dynamic> json) => Cambio(
        id: (json['id'] ?? 0) as int,
        valor: ((json['valor'] ?? 0) as num).toDouble(),
        fecha: _fechaATexto(json['fecha']),
      );

  /// Spring puede devolver la fecha como "2025-01-01" o como [2025,1,1].
  static String _fechaATexto(dynamic f) {
    if (f is List && f.length >= 3) {
      final m = f[1].toString().padLeft(2, '0');
      final d = f[2].toString().padLeft(2, '0');
      return '${f[0]}-$m-$d';
    }
    return (f ?? '').toString();
  }
}
