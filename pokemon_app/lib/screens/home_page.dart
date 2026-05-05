import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import '../models/pokemon_prediction.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  File? imagen;
  List<PokemonPrediction> resultados = [];
  bool cargando = false;

  // 📸 elegir imagen
  Future<void> elegirImagen() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        imagen = File(picked.path);
        resultados = [];
      });
    }
  }

  // 🚀 enviar al backend
  Future<void> enviarImagen() async {
    if (imagen == null) return;

    setState(() {
      cargando = true;
      resultados = [];
    });

    try {
      final res = await ApiService.enviarImagen(imagen!);

      setState(() {
        resultados = res;
        cargando = false;
      });
    } catch (e) {
      print(e);
      setState(() {
        cargando = false;
      });
    }
  }

  // 🧠 obtener imagen online del Pokémon
  String getPokemonImage(String nombre) {
    return "https://img.pokemondb.net/artwork/large/$nombre.jpg";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.red,
        title: const Text("Pokédex IA"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 🟥 pantalla imagen
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.red, width: 3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: imagen != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.file(imagen!, fit: BoxFit.cover),
                    )
                  : const Center(
                      child: Text(
                        "CARGAR IMAGEN",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
            ),

            const SizedBox(height: 20),

            // 🔘 botones
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: elegirImagen,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text("Elegir"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: enviarImagen,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightBlueAccent,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text("Analizar"),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ⏳ loading
            if (cargando)
              const CircularProgressIndicator(
                color: Colors.lightBlueAccent,
              ),

            const SizedBox(height: 20),

            // 🔥 TOP 1
            if (resultados.isNotEmpty)
              Column(
                children: [
                  const Text(
                    "POKÉMON DETECTADO",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Image.network(
                    getPokemonImage(resultados[0].nombre),
                    height: 120,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    resultados[0].nombre.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.lightBlueAccent,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "${resultados[0].similitud.toStringAsFixed(1)}%",
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),

            const SizedBox(height: 15),

            // 📊 lista top 3
            Expanded(
              child: ListView(
                children: resultados.map((p) {
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      border: Border.all(color: Colors.lightBlueAccent),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Image.network(
                          getPokemonImage(p.nombre),
                          height: 50,
                          width: 50,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            p.nombre.toUpperCase(),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        Text(
                          "${p.similitud.toStringAsFixed(1)}%",
                          style: const TextStyle(
                              color: Colors.lightBlueAccent),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}