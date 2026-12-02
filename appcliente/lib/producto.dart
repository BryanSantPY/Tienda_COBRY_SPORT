class Producto {
  final String id;
  final String nombre;
  final String marca;
  final String categoria;
  final double precio;
  final double? precioAnterior;
  final String? etiqueta;
  final String imagenUrl;
  final double rating;
  final int reviews;
  final String talla;
  final String descripcion; // Exigido en el taller
  final int stock;           // Exigido en el taller

  Producto({
    required this.id,
    required this.nombre,
    required this.marca,
    required this.categoria,
    required this.precio,
    this.precioAnterior,
    this.etiqueta,
    required this.imagenUrl,
    required this.rating,
    required this.reviews,
    required this.talla,
    required this.descripcion,
    this.stock = 10,
  });

  bool get disponible => stock > 0;
}

