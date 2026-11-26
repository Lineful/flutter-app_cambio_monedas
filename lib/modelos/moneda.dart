class Moneda {
  final int id;
  final String nombre;
  final String sigla;
  final String simbolo;
  final String emisor;

  Moneda({
    required this.id,
    required this.nombre,
    required this.sigla,
    required this.simbolo,
    required this.emisor,
  });

  factory Moneda.fromJson(Map<String, dynamic> json) => Moneda(
        id: (json['id'] ?? 0) as int,
        nombre: (json['nombre'] ?? '') as String,
        sigla: (json['sigla'] ?? '') as String,
        simbolo: (json['simbolo'] ?? '') as String,
        emisor: (json['emisor'] ?? '') as String,
      );

  @override
  bool operator ==(Object other) => other is Moneda && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
