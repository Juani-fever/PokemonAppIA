import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/pokemon_prediction.dart';

class ApiService {
  static const String baseUrl = "http://192.168.1.27:8000"; // ⚠️ tu IP

  static Future<List<PokemonPrediction>> enviarImagen(File imagen) async {
    var uri = Uri.parse("$baseUrl/upload");

    var request = http.MultipartRequest("POST", uri);

    request.files.add(
      await http.MultipartFile.fromPath('file', imagen.path),
    );

    var response = await request.send();

    if (response.statusCode == 200) {
      final respStr = await response.stream.bytesToString();
      final data = jsonDecode(respStr);

      List preds = data['predicciones'];

      return preds
          .map((e) => PokemonPrediction.fromJson(e))
          .toList();
    } else {
      throw Exception("Error del servidor");
    }
  }
}