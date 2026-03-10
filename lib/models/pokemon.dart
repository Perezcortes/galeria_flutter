class Pokemon {
  final String name;
  final String mainImage;
  final List<String> abilities;
  final List<String> galleryImages;

  Pokemon({
    required this.name,
    required this.mainImage,
    required this.abilities,
    required this.galleryImages,
  });

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    // 1. Extraer habilidades
    var abilitiesList = json['abilities'] as List;
    List<String> abilities = abilitiesList
        .map((a) => a['ability']['name'] as String)
        .toList();

    // 2. Extraer imagen principal
    String mainImage =
        json['sprites']['other']['official-artwork']['front_default'] ?? '';

    // 3. Extraer imágenes para la galería
    List<String> gallery = [];
    var sprites = json['sprites'];

    // Agregamos el sprite animado 3D (showdown) si existe
    if (sprites['other']?['showdown']?['front_default'] != null) {
      gallery.add(sprites['other']['showdown']['front_default']);
    }
    // Agregamos los sprites clásicos
    if (sprites['front_default'] != null) gallery.add(sprites['front_default']);
    if (sprites['back_default'] != null) gallery.add(sprites['back_default']);
    if (sprites['front_shiny'] != null) gallery.add(sprites['front_shiny']);
    if (sprites['back_shiny'] != null) gallery.add(sprites['back_shiny']);

    // Si por alguna razón no hay imágenes extra, metemos la principal para que no crashee
    if (gallery.isEmpty) gallery.add(mainImage);

    return Pokemon(
      name: json['name'],
      mainImage: mainImage,
      abilities: abilities,
      galleryImages: gallery,
    );
  }
}
