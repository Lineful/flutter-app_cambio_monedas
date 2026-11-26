/// Equivalente al PeriodoDto de Java.
class Periodo {
  final int idMoneda;
  final String desde; // yyyy-MM-dd
  final String hasta; // yyyy-MM-dd

  Periodo({required this.idMoneda, required this.desde, required this.hasta});

  Map<String, dynamic> toJson() => {
        'idMoneda': idMoneda,
        'desde': desde,
        'hasta': hasta,
      };
}
