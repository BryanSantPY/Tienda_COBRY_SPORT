import 'package:flutter/material.dart';
import '../producto.dart';
import '../models/carrito_model.dart';
import 'carrito_screen.dart';

const _kAccent = Color(0xFFCBEF6F);

class DetalleScreenV2 extends StatefulWidget {
  final Producto producto;
  final CarritoModel carrito;

  const DetalleScreenV2({
    super.key,
    required this.producto,
    required this.carrito,
  });

  @override
  State<DetalleScreenV2> createState() => _DetalleScreenV2State();
}

class _DetalleScreenV2State extends State<DetalleScreenV2> {
  String? _tallaSeleccionada;
  int _colorIndex = 0;
  int _cantidad = 1;
  bool _favorito = false;

  static const _tallas = ['5', '6', '7', '8', '9'];
  static const _colores = [
    Color(0xFFE0DEDA), // Tiza
    Color(0xFF1A1A1A), // Tinta
  ];
  static const _nombresColor = ['Tiza / Tinta', 'Tinta / Negro'];

  void _irAlCarrito() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CarritoScreen(carrito: widget.carrito),
      ),
    );
  }

  void _agregarAlCarrito() {
    if (_tallaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una talla primero')),
      );
      return;
    }

    widget.carrito.agregar(
      widget.producto,
      cantidad: _cantidad,
      talla: _tallaSeleccionada,
      color: _nombresColor[_colorIndex],
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.producto.nombre} agregado al carrito'),
        backgroundColor: Colors.black87,
        action: SnackBarAction(
          label: 'Ver carrito',
          textColor: _kAccent,
          onPressed: _irAlCarrito,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.producto;

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            elevation: 0.5,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'Detalle del producto',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            centerTitle: true,
            actions: [
              ListenableBuilder(
                listenable: widget.carrito,
                builder: (_, _) => _CarritoBadgeButton(
                  count: widget.carrito.totalItems,
                  onPressed: _irAlCarrito,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    p.imagenUrl,
                    fit: BoxFit.cover,
                    cacheWidth: 900,
                    loadingBuilder: (_, child, progress) => progress == null
                        ? child
                        : const ColoredBox(
                            color: Color(0xFFE5E7EB),
                            child: Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                    errorBuilder: (_, _, _) => const ColoredBox(
                      color: Color(0xFFE5E7EB),
                      child: Icon(Icons.image_not_supported, size: 60),
                    ),
                  ),
                  if (p.etiqueta != null)
                    Positioned(
                      top: 80,
                      left: 16,
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.all(Radius.circular(4)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          child: Text(
                            p.etiqueta!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 80,
                    right: 16,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      radius: 18,
                      child: IconButton(
                        icon: Icon(
                          _favorito ? Icons.favorite : Icons.favorite_border,
                          size: 18,
                          color: _favorito ? Colors.red : Colors.black87,
                        ),
                        onPressed: () => setState(() => _favorito = !_favorito),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ),
                  ),
                  const Positioned(
                    bottom: 12,
                    left: 0,
                    right: 0,
                    child: _GaleriaIndicador(),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '02 / ${p.categoria.toUpperCase()}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          p.nombre,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                            height: 1.1,
                          ),
                        ),
                      ),
                      Text(
                        '\$${p.precio.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  Text(
                    p.descripcion.length > 50
                        ? '${p.descripcion.substring(0, 50)}.'
                        : p.descripcion,
                    style: const TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      const Icon(Icons.star, size: 16, color: Colors.amber),
                      Text(
                        ' ${p.rating} / 5 · ',
                        style: const TextStyle(fontSize: 13),
                      ),
                      Text(
                        '${p.reviews} reseñas',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 16),

                  Text(
                    p.descripcion,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'Color: ${_nombresColor[_colorIndex]}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: List.generate(_colores.length, (i) {
                      final seleccionado = i == _colorIndex;
                      return GestureDetector(
                        onTap: () => setState(() => _colorIndex = i),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: _colores[i],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: seleccionado
                                  ? Colors.black
                                  : const Color(0xFFD1D5DB),
                              width: seleccionado ? 2.5 : 1,
                            ),
                          ),
                          child: seleccionado
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.black54,
                                  size: 16,
                                )
                              : null,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Selecciona talla · UK',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text(
                          'Guía de tallas',
                          style: TextStyle(color: Colors.black54, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: _tallas.map((t) {
                      final seleccionada = t == _tallaSeleccionada;
                      return GestureDetector(
                        onTap: () => setState(() => _tallaSeleccionada = t),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          margin: const EdgeInsets.only(right: 8),
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: seleccionada ? Colors.black : Colors.white,
                            border: Border.all(
                              color: seleccionada
                                  ? Colors.black
                                  : const Color(0xFFD1D5DB),
                            ),
                            borderRadius: const BorderRadius.all(
                              Radius.circular(6),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              t,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: seleccionada
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  if (_tallaSeleccionada != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'UK $_tallaSeleccionada seleccionada · Disponible para envío',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),

                  const _BannerEnvio(),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFD1D5DB)),
                          borderRadius: const BorderRadius.all(
                            Radius.circular(8),
                          ),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove, size: 18),
                              onPressed: () {
                                if (_cantidad > 1) {
                                  setState(() => _cantidad--);
                                }
                              },
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            Text(
                              '$_cantidad',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add, size: 18),
                              onPressed: () => setState(() => _cantidad++),
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              padding: EdgeInsets.zero,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),

                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: !p.disponible
                                ? const Color(0xFFE5E7EB)
                                : _kAccent,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(8),
                              ),
                            ),
                            elevation: 0,
                          ),
                          onPressed: !p.disponible ? null : _agregarAlCarrito,
                          icon: const Icon(Icons.add_shopping_cart, size: 18),
                          label: Text(
                            p.disponible
                                ? 'Agregar al carrito · \$${(p.precio * _cantidad).toStringAsFixed(2)}'
                                : 'Agotado',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  const _SeccionExpandible(
                    titulo: 'Detalles y materiales',
                    contenido:
                        '100% poliéster reciclado · Lavable a máquina · Hecho en Portugal. Este producto forma parte de la iniciativa Move to Zero de Nike hacia una economía circular.',
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CarritoBadgeButton extends StatelessWidget {
  final int count;
  final VoidCallback onPressed;
  const _CarritoBadgeButton({required this.count, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.shopping_bag_outlined, color: Colors.black87),
          onPressed: onPressed,
        ),
        if (count > 0)
          Positioned(
            top: 8,
            right: 8,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(
                    '$count',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _GaleriaIndicador extends StatelessWidget {
  const _GaleriaIndicador();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        3,
        (i) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: i == 0 ? 20 : 6,
          height: 4,
          decoration: BoxDecoration(
            color: i == 0 ? Colors.black : Colors.grey.shade400,
            borderRadius: const BorderRadius.all(Radius.circular(2)),
          ),
        ),
      ),
    );
  }
}

class _BannerEnvio extends StatelessWidget {
  const _BannerEnvio();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: Color(0xFFF9FAFB),
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.local_shipping_outlined,
                size: 18, color: Colors.black54),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Envío gratis · Devoluciones gratis en 30 días',
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeccionExpandible extends StatefulWidget {
  final String titulo;
  final String contenido;
  const _SeccionExpandible({required this.titulo, required this.contenido});

  @override
  State<_SeccionExpandible> createState() => _SeccionExpandibleState();
}

class _SeccionExpandibleState extends State<_SeccionExpandible> {
  bool _expandido = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: () => setState(() => _expandido = !_expandido),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.titulo,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                Icon(
                  _expandido ? Icons.remove : Icons.add,
                  size: 20,
                  color: Colors.black87,
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1),
        if (_expandido) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              widget.contenido,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black54,
                height: 1.5,
              ),
            ),
          ),
          const Divider(height: 1),
        ],
      ],
    );
  }
}
