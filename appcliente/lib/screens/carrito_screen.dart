import 'package:flutter/material.dart';
import '../models/carrito_model.dart';

const _kAccent = Color(0xFFCBEF6F);

class CarritoScreen extends StatefulWidget {
  final CarritoModel carrito;
  const CarritoScreen({super.key, required this.carrito});

  @override
  State<CarritoScreen> createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  final _codigoCtrl = TextEditingController();

  @override
  void dispose() {
    _codigoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ListenableBuilder: solo reconstruye lo que depende del carrito
    return ListenableBuilder(
      listenable: widget.carrito,
      builder: (context, _) {
        final carrito = widget.carrito;
        final items = carrito.items;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'Tu carrito',
              style: TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            actions: [
              _BadgeIcon(count: carrito.totalItems),
            ],
          ),
          body: items.isEmpty
              ? const _CarritoVacio()
              : _CarritoConItems(
                  carrito: carrito,
                  codigoCtrl: _codigoCtrl,
                ),
        );
      },
    );
  }
}

// ── AppBar badge (widget separado → solo se reconstruye cuando cambia) ────
class _BadgeIcon extends StatelessWidget {
  final int count;
  const _BadgeIcon({required this.count});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        const IconButton(
          icon: Icon(Icons.shopping_bag_outlined, color: Colors.black87),
          onPressed: null,
        ),
        if (count > 0)
          Positioned(
            top: 8,
            right: 8,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                    color: Colors.black, shape: BoxShape.circle),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(
                    '$count',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ── Carrito vacío (const constructor → nunca se reconstruye) ─────────────
class _CarritoVacio extends StatelessWidget {
  const _CarritoVacio();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shopping_bag_outlined,
              size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('Tu carrito está vacío',
              style:
                  TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Agrega productos para comenzar',
              style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                  horizontal: 32, vertical: 14),
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8))),
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text('Seguir comprando'),
          ),
        ],
      ),
    );
  }
}

// ── Contenido del carrito con items ──────────────────────────────────────
class _CarritoConItems extends StatelessWidget {
  final CarritoModel carrito;
  final TextEditingController codigoCtrl;

  const _CarritoConItems(
      {required this.carrito, required this.codigoCtrl});

  @override
  Widget build(BuildContext context) {
    final items = carrito.items;

    return ListView(
      // ListView en lugar de SingleChildScrollView+Column para mejor rendimiento
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        // ── Encabezado motivacional ──
        ColoredBox(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '03 / UN PASO MÁS',
                  style: TextStyle(
                      fontSize: 11, color: Colors.grey, letterSpacing: 0.5),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Buenas decisiones\npor delante.',
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                      letterSpacing: -0.5),
                ),
                const SizedBox(height: 4),
                Text(
                  '${carrito.totalItems} artículo${carrito.totalItems != 1 ? 's' : ''} en tu carrito',
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 8),

        // ── Banner verde ──
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _kAccent,
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.black87, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Envío gratis en pedidos mayores a \$50. ¡Vamos a ponerte en marcha!',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // ── Items del carrito (combinados en una sola pasada) ──
        ...List.generate(items.length, (index) {
          final item = items[index];
          return RepaintBoundary(
            child: _ItemCarritoTile(
              item: item,
              index: index,
              carrito: carrito,
            ),
          );
        }),

        const SizedBox(height: 4),

        // ── Código promocional ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 14),
                    child: TextField(
                      controller: codigoCtrl,
                      decoration: const InputDecoration(
                        hintText: '¿Tienes un código promocional?',
                        hintStyle: TextStyle(fontSize: 13),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('Aplicar',
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // ── Resumen ──
        _ResumenCarrito(carrito: carrito),

        const SizedBox(height: 16),

        // ── Botón finalizar ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: _kAccent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8))),
                elevation: 0,
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('¡Compra realizada con éxito!')),
                );
              },
              icon: const Icon(Icons.arrow_forward),
              label: Text(
                'Finalizar compra · \$${carrito.total.toStringAsFixed(2)}',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),
        const _InfoPagoSeguro(),
        const SizedBox(height: 20),
        const _TarjetaDevolucion(),

        Center(
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Seguir comprando',
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Tile de un item del carrito (widget separado con RepaintBoundary) ─────
class _ItemCarritoTile extends StatelessWidget {
  final ItemCarrito item;
  final int index;
  final CarritoModel carrito;

  const _ItemCarritoTile(
      {required this.item,
      required this.index,
      required this.carrito});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // Imagen + info
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.all(Radius.circular(8)),
                    child: Image.network(
                      item.producto.imagenUrl,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      cacheWidth: 160,
                      errorBuilder: (_, _, _) => const SizedBox(
                        width: 80,
                        height: 80,
                        child: Icon(Icons.image_not_supported),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.producto.categoria.toUpperCase(),
                          style: const TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                              letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.producto.nombre,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (item.colorSeleccionado != null)
                          Text(item.colorSeleccionado!,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                        if (item.tallaSeleccionada != null)
                          Text('Talla ${item.tallaSeleccionada}',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                        const SizedBox(height: 6),
                        Text(
                          '\$${item.producto.precio.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Cantidad + eliminar (misma tarjeta)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFD1D5DB)),
                      borderRadius:
                          const BorderRadius.all(Radius.circular(6)),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove, size: 16),
                          onPressed: () => carrito.decrementar(index),
                          constraints: const BoxConstraints(
                              minWidth: 32, minHeight: 32),
                          padding: EdgeInsets.zero,
                        ),
                        Text('${item.cantidad}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14)),
                        IconButton(
                          icon: const Icon(Icons.add, size: 16),
                          onPressed: () => carrito.incrementar(index),
                          constraints: const BoxConstraints(
                              minWidth: 32, minHeight: 32),
                          padding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => carrito.eliminar(index),
                    icon: const Icon(Icons.delete_outline,
                        size: 16, color: Colors.black54),
                    label: const Text('Eliminar',
                        style: TextStyle(
                            color: Colors.black54, fontSize: 13)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Resumen de precios ───────────────────────────────────────────────────
class _ResumenCarrito extends StatelessWidget {
  final CarritoModel carrito;
  const _ResumenCarrito({required this.carrito});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('El resumen',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _fila(
                'Subtotal · ${carrito.totalItems} artículo${carrito.totalItems != 1 ? 's' : ''}',
                '\$${carrito.subtotal.toStringAsFixed(2)}',
              ),
              _fila('Entrega estándar', 'Gratis',
                  colorValor: Colors.green),
              _fila('Impuesto estimado · 8%',
                  '\$${carrito.impuesto.toStringAsFixed(2)}'),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(
                    '\$${carrito.total.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'USD · El impuesto final se confirma en la caja.',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _fila(String label, String valor, {Color? colorValor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
          Text(valor,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: colorValor ?? Colors.black87)),
        ],
      ),
    );
  }
}

// ── Widgets const pequeños ───────────────────────────────────────────────
class _InfoPagoSeguro extends StatelessWidget {
  const _InfoPagoSeguro();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_outline, size: 14, color: Colors.grey),
          SizedBox(width: 6),
          Text('Pago seguro. Sin sorpresas.',
              style: TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}

class _TarjetaDevolucion extends StatelessWidget {
  const _TarjetaDevolucion();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        child: Padding(
          padding: EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.autorenew, size: 20, color: Colors.black54),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Encuentra tu talla sin riesgo.',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      'Devoluciones gratuitas de 30 días. Porque la comodidad es personal.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
