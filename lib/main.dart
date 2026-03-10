import 'package:flutter/material.dart';
import 'services/service_pokemon.dart';
import 'models/pokemon.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Estado para controlar el modo claro/oscuro
  ThemeMode _themeMode = ThemeMode.light;

  void cambiarTema(ThemeMode mode) {
    setState(() {
      _themeMode = mode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Galería Pokémon',
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: _themeMode,
      home: PokemonScreen(cambiarTema: cambiarTema),
    );
  }
}

class PokemonScreen extends StatefulWidget {
  final Function(ThemeMode) cambiarTema;
  const PokemonScreen({super.key, required this.cambiarTema});

  @override
  State<PokemonScreen> createState() => _PokemonScreenState();
}

class _PokemonScreenState extends State<PokemonScreen> {
  final TextEditingController _controller = TextEditingController();
  final ServicePokemon _servicePokemon = ServicePokemon();

  Future<Pokemon>? _futurePokemon;
  int _indiceGaleria = 0; // Controla qué imagen extra se muestra

  void _buscarPokemon() {
    setState(() {
      _indiceGaleria = 0; // Reiniciamos la galería al buscar uno nuevo
      _futurePokemon = _servicePokemon.fetchPokemon(
        _controller.text.trim().toLowerCase(),
      );
    });
  }

  void _imagenAnterior(int totalImagenes) {
    setState(() {
      // Lógica para que si llega a 0, pase a la última imagen
      _indiceGaleria = (_indiceGaleria - 1 + totalImagenes) % totalImagenes;
    });
  }

  void _imagenSiguiente(int totalImagenes) {
    setState(() {
      // Lógica para que si llega a la última, vuelva a la primera
      _indiceGaleria = (_indiceGaleria + 1) % totalImagenes;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Galería Pokémon"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // --- CAJA DE BÚSQUEDA ---
              TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: "Nombre del Pokémon",
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _buscarPokemon,
                child: const Text("Buscar"),
              ),
              const SizedBox(height: 20),

              _futurePokemon == null
                  ? const Center(child: Text("Ingresar un nombre"))
                  : FutureBuilder<Pokemon>(
                      future: _futurePokemon,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (snapshot.hasError) {
                          return const Center(
                            child: Text(
                              "Pokémon no existe o un error en la API",
                            ),
                          );
                        }

                        final pokemon = snapshot.data!;
                        final totalGaleria = pokemon.galleryImages.length;

                        return Column(
                          children: [
                            // Nombre en mayúsculas
                            Text(
                              pokemon.name.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Imagen Principal
                            Image.network(
                              pokemon.mainImage,
                              height: 180,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 10),

                            // Título de Habilidades
                            const Text(
                              "Habilidades",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Lista de habilidades con estrella
                            Column(
                              children: pokemon.abilities.map((habilidad) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4.0,
                                    horizontal: 40.0,
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.star,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 15),
                                      Text(
                                        habilidad,
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 30),

                            // Galería de Imágenes extra
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                ElevatedButton(
                                  onPressed: () =>
                                      _imagenAnterior(totalGaleria),
                                  child: const Text("<<"),
                                ),
                                Image.network(
                                  pokemon.galleryImages[_indiceGaleria],
                                  height: 120,
                                  fit: BoxFit.contain,
                                ),
                                ElevatedButton(
                                  onPressed: () =>
                                      _imagenSiguiente(totalGaleria),
                                  child: const Text(">>"),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
      // --- BOTONES FLOTANTES (MODO CLARO/OSCURO) ---
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "btnLight",
            onPressed: () => widget.cambiarTema(ThemeMode.light),
            child: const Icon(Icons.wb_sunny),
          ),
          const SizedBox(width: 10),
          FloatingActionButton(
            heroTag: "btnDark",
            onPressed: () => widget.cambiarTema(ThemeMode.dark),
            child: const Icon(Icons.nightlight_round),
          ),
        ],
      ),
    );
  }
}
