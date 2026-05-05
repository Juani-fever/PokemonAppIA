class PokemonPrediction {
  final String nombre;
  final double similitud;

  PokemonPrediction({
    required this.nombre,
    required this.similitud,
  });

  factory PokemonPrediction.fromJson(Map<String, dynamic> json) {
    return PokemonPrediction(
      nombre: json['nombre'],
      similitud: json['similitud'] * 100, // lo pasamos a %
    );
  }
}