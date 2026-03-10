import 'dart:convert';

class Producto {
  final String title;
  final String brand;
  final String description;
  final double price;
  final String mainImage;
  final List<String> galleryImages;

  Producto({
    required this.title,
    required this.brand,
    required this.description,
    required this.price,
    required this.mainImage,
    required this.galleryImages,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    List<String> gallery = [];
    String mainImg = 'https://via.placeholder.com/150'; // Imagen por defecto

    // Extraemos las imágenes del array de variantes (colores)
    if (json['variants'] != null) {
      // Supabase a veces manda el JSONB como String, si es así, lo decodificamos
      var variantsList = json['variants'] is String
          ? jsonDecode(json['variants'])
          : json['variants'];

      if (variantsList is List && variantsList.isNotEmpty) {
        // La imagen principal será el primer color disponible
        mainImg = variantsList[0]['imageUrl'] ?? mainImg;

        // Llenamos la galería con todos los colores
        for (var variant in variantsList) {
          if (variant['imageUrl'] != null) {
            gallery.add(variant['imageUrl']);
          }
        }
      }
    }

    return Producto(
      title: json['title'] ?? 'Sin título',
      brand: json['brand'] ?? 'Desconocida',
      description: json['description'] ?? 'Sin descripción',
      price: (json['price'] ?? 0).toDouble(),
      mainImage: mainImg,
      galleryImages: gallery.isEmpty ? [mainImg] : gallery,
    );
  }
}
