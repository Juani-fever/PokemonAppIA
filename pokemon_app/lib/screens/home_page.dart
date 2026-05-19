import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  File? imagen;

  bool cargando = false;

  String resultado = "Todavía no analizaste ninguna imagen.";

  // 🔥 CAMBIAR POR LA IP DE TU KHADAS
  final String serverUrl = "http://192.168.1.27:8000/upload";

  // 📷 SACAR FOTO
  Future<void> tomarFoto() async {
    final picker = ImagePicker();

    final picked = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 40,
      maxWidth: 512,
    );

    if (picked != null) {
      setState(() {
        imagen = File(picked.path);
      });
    }
  }

  // 🖼️ ELEGIR DE GALERÍA
  Future<void> elegirImagen() async {
    final picker = ImagePicker();

    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 40,
      maxWidth: 512,
    );

    if (picked != null) {
      setState(() {
        imagen = File(picked.path);
      });
    }
  }

  // 🚀 ENVIAR IMAGEN
  Future<void> enviarImagen() async {
    if (imagen == null) return;

    setState(() {
      cargando = true;
      resultado = "Analizando Pokémon...";
    });

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(serverUrl),
      );

      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          imagen!.path,
        ),
      );

      var response = await request.send();

      final respStr = await response.stream.bytesToString();

      print(respStr);

      if (response.statusCode == 200) {
        final data = jsonDecode(respStr);

        final top = data["predicciones"][0];

        setState(() {
          resultado =
              "Pokémon detectado:\n\n"
              "${top['nombre']}\n\n"
              "Similitud: ${(top['similitud'] * 100).toStringAsFixed(1)}%";
        });
      } else {
        setState(() {
          resultado = "Error del servidor.";
        });
      }
    } catch (e) {
      print(e);

      setState(() {
        resultado = "Error de conexión.";
      });
    }

    setState(() {
      cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.red,
        centerTitle: true,
        title: const Text(
          "Pokédex IA",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // 🖼️ PREVIEW
              Container(
                height: 250,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.red,
                    width: 3,
                  ),
                ),
                child: imagen != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          imagen!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Center(
                        child: Text(
                          "No hay imagen seleccionada",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 18,
                          ),
                        ),
                      ),
              ),

              const SizedBox(height: 30),

              // 📷 BOTONES
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: tomarFoto,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 15,
                      ),
                    ),
                    child: const Text(
                      "Cámara",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),

                  const SizedBox(width: 20),

                  ElevatedButton(
                    onPressed: elegirImagen,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 15,
                      ),
                    ),
                    child: const Text(
                      "Galería",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // 🚀 ANALIZAR
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: cargando ? null : enviarImagen,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan,
                    padding: const EdgeInsets.symmetric(
                      vertical: 18,
                    ),
                  ),
                  child: const Text(
                    "Analizar Pokémon",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // ⏳ LOADING
              if (cargando)
                const CircularProgressIndicator(
                  color: Colors.cyan,
                ),

              const SizedBox(height: 30),

              // 📊 RESULTADO
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.cyan,
                    width: 2,
                  ),
                ),
                child: Text(
                  resultado,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}