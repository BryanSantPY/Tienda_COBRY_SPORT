import 'package:flutter/material.dart';
import '../producto.dart';

class ItemCarrito {
  final Producto producto;
  int cantidad;
  String? tallaSeleccionada;
  String? colorSeleccionado;

  ItemCarrito({
    required this.producto,
    this.cantidad = 1,
    this.tallaSeleccionada,
    this.colorSeleccionado,
  });
}

class CarritoModel extends ChangeNotifier {
  final List<ItemCarrito> _items = [];

  List<ItemCarrito> get items => List.unmodifiable(_items);

  int get totalItems => _items.fold(0, (sum, item) => sum + item.cantidad);

  double get subtotal =>
      _items.fold(0, (sum, item) => sum + item.producto.precio * item.cantidad);

  double get impuesto => subtotal * 0.08;

  double get total => subtotal + impuesto;

  void agregar(
    Producto producto, {
    int cantidad = 1,
    String? talla,
    String? color,
  }) {
    if (cantidad <= 0) return;
    final idx = _items.indexWhere(
      (i) =>
          i.producto.id == producto.id &&
          i.tallaSeleccionada == talla &&
          i.colorSeleccionado == color,
    );
    if (idx >= 0) {
      _items[idx].cantidad += cantidad;
    } else {
      _items.add(
        ItemCarrito(
          producto: producto,
          cantidad: cantidad,
          tallaSeleccionada: talla,
          colorSeleccionado: color,
        ),
      );
    }
    notifyListeners();
  }

  void incrementar(int index) {
    _items[index].cantidad++;
    notifyListeners();
  }

  void decrementar(int index) {
    if (_items[index].cantidad > 1) {
      _items[index].cantidad--;
    } else {
      _items.removeAt(index);
    }
    notifyListeners();
  }

  void eliminar(int index) {
    _items.removeAt(index);
    notifyListeners();
  }

  void limpiar() {
    _items.clear();
    notifyListeners();
  }
}

