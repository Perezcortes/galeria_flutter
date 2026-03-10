import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'services/service_producto.dart';
import 'models/producto.dart';

Future<void> main() async {
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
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
      title: 'Catálogo Móvil',
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2D5A27),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4FB2E1),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF111110),
        useMaterial3: true,
      ),
      themeMode: _themeMode,
      home: CatalogoScreen(cambiarTema: cambiarTema),
    );
  }
}

class CatalogoScreen extends StatefulWidget {
  final Function(ThemeMode) cambiarTema;
  const CatalogoScreen({super.key, required this.cambiarTema});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  final TextEditingController _controller = TextEditingController();
  final ServiceProducto _serviceProducto = ServiceProducto();

  Future<Producto>? _futureProducto;
  int _indiceGaleria = 0;

  void _buscarProducto() {
    if (_controller.text.trim().isEmpty) return;

    setState(() {
      _indiceGaleria = 0;
      _futureProducto = _serviceProducto.fetchProducto(_controller.text);
    });
  }

  void _imagenAnterior(int totalImagenes) {
    setState(() {
      _indiceGaleria = (_indiceGaleria - 1 + totalImagenes) % totalImagenes;
    });
  }

  void _imagenSiguiente(int totalImagenes) {
    setState(() {
      _indiceGaleria = (_indiceGaleria + 1) % totalImagenes;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Buscador de Equipo",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: isDark
            ? const Color(0xFF1A1A1A)
            : const Color(0xFFFAFAF8),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // --- CAJA DE BÚSQUEDA ---
              TextField(
                controller: _controller,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  labelText: "Busca un señuelo o marca...",
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: _buscarProducto,
                  ),
                ),
                onSubmitted: (_) => _buscarProducto(),
              ),
              const SizedBox(height: 24),

              _futureProducto == null
                  ? const Center(child: Text("Empieza a buscar en el catálogo"))
                  : FutureBuilder<Producto>(
                      future: _futureProducto,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              "${snapshot.error}".replaceAll("Exception: ", ""),
                              style: const TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          );
                        }

                        final producto = snapshot.data!;
                        final totalGaleria = producto.galleryImages.length;

                        return Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          color: isDark
                              ? const Color(0xFF1A1A1A)
                              : Colors.white,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Marca
                                Text(
                                  producto.brand.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 4),

                                // Título
                                Text(
                                  producto.title,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Imagen Principal o Galería
                                Center(
                                  child: Container(
                                    height: 200,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.all(8),
                                    child: Image.network(
                                      producto.galleryImages[_indiceGaleria],
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Controles de Galería (Solo si hay más de 1 color)
                                if (totalGaleria > 1)
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      IconButton(
                                        onPressed: () =>
                                            _imagenAnterior(totalGaleria),
                                        icon: const Icon(Icons.arrow_back_ios),
                                      ),
                                      Text(
                                        "Color ${_indiceGaleria + 1} de $totalGaleria",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () =>
                                            _imagenSiguiente(totalGaleria),
                                        icon: const Icon(
                                          Icons.arrow_forward_ios,
                                        ),
                                      ),
                                    ],
                                  ),

                                const Divider(height: 30),

                                // Precio y Descripción
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      "Precio",
                                      style: TextStyle(fontSize: 16),
                                    ),
                                    Text(
                                      "\$${producto.price.toStringAsFixed(2)}",
                                      style: const TextStyle(
                                        fontSize: 24,
                                        // Corregido: FontWeight.w900 equivale a black
                                        fontWeight: FontWeight.w900,
                                        color: Colors.green,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  producto.description,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),

      //MODO CLARO/OSCURO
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
