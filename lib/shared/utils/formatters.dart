/// Utilitários de formatação para os indicadores da corrida.
class Formatters {
  Formatters._();

  /// Formata uma duração como `HH:MM:SS`.
  static String duration(Duration d) {
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  /// Formata um ritmo (pace) como `m'ss"` (minutos por km).
  /// Retorna `--'--"` quando não há ritmo válido.
  static String pace(Duration pace) {
    if (pace == Duration.zero || pace.inMinutes > 59) {
      return "--'--\"";
    }
    final minutes = pace.inMinutes;
    final seconds = (pace.inSeconds % 60).toString().padLeft(2, '0');
    return "$minutes'$seconds\"";
  }

  /// Distância em km com 2 casas decimais.
  static String distanceKm(double meters) => (meters / 1000).toStringAsFixed(2);

  /// Velocidade em km/h com 1 casa decimal.
  static String speedKmh(double kmh) => kmh.toStringAsFixed(1);
}
