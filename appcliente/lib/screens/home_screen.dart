import 'package:flutter/material.dart';
import '../producto.dart';
import '../catalogo.dart';
import '../models/carrito_model.dart';
import '../screens/detalle_screen_v2.dart';
import '../screens/carrito_screen.dart';

// ─── Constantes de diseño ───────────────────────────────────────────────────
const _kAccent = Color(0xFFCBEF6F);
const _kBg = Color(0xFFF9FAFB);

// Mapa de categorías calculado UNA sola vez (no en cada build/filtro)
const _kCategoriaMap = <String, List<String>>{
  'Carrera': ['Zapatos'],
  'Entrenamiento': ['Artículos Deportivos', 'Camisetas'],
  'Diario': ['Sudaderas', 'Pantalones'],
};

class HomeScreen extends StatefulWidget {
  final CarritoModel carrito;
  const HomeScreen({super.key, required this.carrito});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;
  final _searchCtrl = TextEditingController();
  String _categoriaSeleccionada = 'Carrera';
  String _busqueda = '';

  // Categorías como constante, no como List creada en build
  static const _categorias = ['Carrera', 'Entrenamiento', 'Diario'];

  // Caché de resultados: se recalcula solo cuando cambian filtros
  List<Producto>? _cacheProductos;
  String? _cacheCategoria;
  String? _cacheBusqueda;

  List<Producto> get _productosFiltrados {
    // Devuelve caché si los filtros no cambiaron
    if (_cacheProductos != null &&
        _cacheCategoria == _categoriaSeleccionada &&
        _cacheBusqueda == _busqueda) {
      return _cacheProductos!;
    }
    final busquedaLower = _busqueda.toLowerCase();
    final resultado = productosSportDelivery.where((p) {
      // Filtro por categoría
      final cats = _kCategoriaMap[_categoriaSeleccionada];
      if (cats != null && !cats.contains(p.categoria)) return false;
      // Filtro por texto de búsqueda
      if (busquedaLower.isNotEmpty &&
          !p.nombre.toLowerCase().contains(busquedaLower) &&
          !p.marca.toLowerCase().contains(busquedaLower)) {
        return false;
      }
      return true;
    }).toList();

    _cacheProductos = resultado;
    _cacheCategoria = _categoriaSeleccionada;
    _cacheBusqueda = _busqueda;
    return resultado;
  }

  void _irADetalle(Producto p) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetalleScreenV2(producto: p, carrito: widget.carrito),
      ),
    );
  }

  void _irAlCarrito() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CarritoScreen(carrito: widget.carrito),
      ),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // IndexedStack mantiene el estado de cada tab sin reconstruir todos
    return Scaffold(
      backgroundColor: _kBg,
      body: IndexedStack(
        index: _navIndex,
        children: [
          _buildHome(),
          const _PlaceholderTab(label: 'Explorar', icon: Icons.explore_outlined),
          const _GuardadosTab(),
          const _PlaceholderTab(label: 'Cuenta', icon: Icons.person_outline),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: _navIndex,
        onTap: (i) => setState(() => _navIndex = i),
      ),
    );
  }

  // ─────────── HOME ──────────────────────────────────────────────────────────
  Widget _buildHome() {
    final productos = _productosFiltrados;

    return CustomScrollView(
      // Mantiene la posición de scroll al volver desde detalle
      key: const PageStorageKey('home_scroll'),
      slivers: [
        // ── AppBar (sin reconstruirse cuando cambia el carrito) ──
        SliverAppBar(
          pinned: true,
          backgroundColor: Colors.white,
          elevation: 0.5,
          titleSpacing: 16,
          title: const _LogoTitle(),
          actions: [
            // ListenableBuilder acota el rebuild al ícono del carrito solamente
            ListenableBuilder(
              listenable: widget.carrito,
              builder: (_, _) => _CarritoIconButton(
                count: widget.carrito.totalItems,
                onTap: _irAlCarrito,
              ),
            ),
            const SizedBox(width: 6),
          ],
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Headline (const: nunca se reconstruye) ──
                const _Headline(),
                const SizedBox(height: 16),

                // ── Buscador ──
                _Buscador(
                  controller: _searchCtrl,
                  onChanged: (v) {
                    // Solo llama setState si el texto realmente cambia
                    if (v != _busqueda) setState(() => _busqueda = v);
                  },
                ),
                const SizedBox(height: 16),

                // ── Banner hero (const builder → se reutiliza) ──
                const _HeroBanner(),
                const SizedBox(height: 20),

                const Text(
                  'Encuentra tu próximo movimiento',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),

                // ── Filtros ──
                const Row(
                  children: [
                    Icon(Icons.tune, size: 16, color: Colors.grey),
                    SizedBox(width: 6),
                    Text('Filtros',
                        style: TextStyle(fontSize: 13, color: Colors.black54)),
                  ],
                ),
                const SizedBox(height: 10),

                // SingleChildScrollView con lista de chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categorias.map((cat) {
                      final activo = cat == _categoriaSeleccionada;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _FiltroChip(
                          label: cat,
                          activo: activo,
                          onTap: () {
                            if (!activo) {
                              setState(() {
                                _categoriaSeleccionada = cat;
                                _cacheProductos = null; // invalida caché
                              });
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),

                // Conteo y ordenar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${productos.length} productos · Todos los géneros',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const Row(
                      children: [
                        Text('Ordenar: Destacados',
                            style: TextStyle(fontSize: 12, color: Colors.black54)),
                        Icon(Icons.arrow_downward, size: 14),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
        ),

        // ── Grid de productos con RepaintBoundary por tarjeta ──
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: productos.isEmpty
              ? const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text('Sin resultados',
                          style: TextStyle(color: Colors.grey)),
                    ),
                  ),
                )
              : SliverGrid(
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.60,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 14,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => RepaintBoundary(
                      child: _TarjetaProducto(
                        // Usar key estable para que Flutter recicle el widget
                        key: ValueKey(productos[i].id),
                        producto: productos[i],
                        onTap: () => _irADetalle(productos[i]),
                      ),
                    ),
                    childCount: productos.length,
                    // Mantener vivos los primeros 6 elementos del grid
                    addAutomaticKeepAlives: true,
                  ),
                ),
        ),

        // Panel de producto destacado
        SliverToBoxAdapter(
          child: productos.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: _PanelAgregarCarrito(
                    producto: productos.first,
                    onAgregar: () {
                      widget.carrito.agregar(productos.first);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${productos.first.nombre} agregado'),
                          backgroundColor: Colors.black87,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                )
              : const SizedBox.shrink(),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Widgets extraídos como clases separadas para maximizar reuso de const
// ─────────────────────────────────────────────────────────────────────────────

class _LogoTitle extends StatelessWidget {
  const _LogoTitle();
  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.all(Radius.circular(6)),
          ),
          child: SizedBox(
            width: 32,
            height: 32,
            child: Icon(Icons.sports_basketball, color: Colors.white, size: 18),
          ),
        ),
        SizedBox(width: 10),
        Text(
          'COBRY Sport',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}

class _CarritoIconButton extends StatelessWidget {
  final int count;
  final VoidCallback onTap;
  const _CarritoIconButton({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.shopping_bag_outlined, color: Colors.black87),
          onPressed: onTap,
        ),
        if (count > 0)
          Positioned(
            top: 8,
            right: 8,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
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
      ],
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline();
  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '01 / HECHO PARA TU MOVIMIENTO',
          style: TextStyle(
              fontSize: 11, color: Colors.grey, letterSpacing: 0.5),
        ),
        SizedBox(height: 8),
        Text(
          'Tu ritmo.\nTu lugar.',
          style: TextStyle(
              fontSize: 34, fontWeight: FontWeight.w900, height: 1.1,
              letterSpacing: -1),
        ),
        SizedBox(height: 6),
        Text(
          'Buen equipo. Cada cuerpo. Desde donde empieces.',
          style: TextStyle(fontSize: 14, color: Colors.black54),
        ),
      ],
    );
  }
}

class _Buscador extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const _Buscador({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        border: Border.all(color: const Color(0xFFD1D5DB)),
      ),
      child: SizedBox(
        height: 46,
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          decoration: const InputDecoration(
            hintText: 'Buscar zapatillas, ropa y más',
            hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
            prefixIcon: Icon(Icons.search, size: 20, color: Colors.grey),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    );
  }
}

class _FiltroChip extends StatelessWidget {
  final String label;
  final bool activo;
  final VoidCallback onTap;
  const _FiltroChip(
      {required this.label, required this.activo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: activo ? Colors.black : Colors.white,
          borderRadius: const BorderRadius.all(Radius.circular(20)),
          border: Border.all(
              color: activo ? Colors.black : const Color(0xFFD1D5DB)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (activo) ...[
              const Icon(Icons.check, color: Colors.white, size: 14),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                color: activo ? Colors.white : Colors.black87,
                fontWeight: activo ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Hero Banner: const constructor → Flutter nunca lo recrea ─────────────
class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: Stack(
        children: [
          // cacheWidth limita la memoria de imagen a ~800 px
          Image.network(
            'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800&q=80',
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
            cacheWidth: 800,
            loadingBuilder: (_, child, progress) => progress == null
                ? child
                : Container(
                    height: 200,
                    color: const Color(0xFFE5E7EB),
                    child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  ),
            errorBuilder: (_, _, _) => Container(
              height: 200,
              color: const Color(0xFFE5E7EB),
              child: const Icon(Icons.image, size: 60, color: Colors.grey),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xA6000000)],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'No hay una sola forma de moverse.',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13),
                    ),
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        color: _kAccent,
                        shape: BoxShape.circle,
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(Icons.arrow_outward,
                            size: 14, color: Colors.black),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Panel "Agregar al carrito" ───────────────────────────────────────────
class _PanelAgregarCarrito extends StatelessWidget {
  final Producto producto;
  final VoidCallback onAgregar;
  const _PanelAgregarCarrito(
      {required this.producto, required this.onAgregar});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              child: Image.network(
                producto.imagenUrl,
                width: 48,
                height: 48,
                fit: BoxFit.cover,
                cacheWidth: 96,
                errorBuilder: (_, _, _) =>
                    const Icon(Icons.image, size: 48),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.nombre,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '\$${producto.precio.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: _kAccent,
                foregroundColor: Colors.black,
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8))),
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              onPressed: onAgregar,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Agregar',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Tarjeta de producto (con RepaintBoundary y key estable) ──────────────
class _TarjetaProducto extends StatefulWidget {
  final Producto producto;
  final VoidCallback onTap;
  const _TarjetaProducto(
      {required super.key, required this.producto, required this.onTap});

  @override
  State<_TarjetaProducto> createState() => _TarjetaProductoState();
}

class _TarjetaProductoState extends State<_TarjetaProducto> {
  bool _fav = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.producto;

    return Card(
      elevation: 1.5,
      color: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12))),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen con cacheWidth para ahorrar memoria
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.network(
                      p.imagenUrl,
                      fit: BoxFit.cover,
                      cacheWidth: 300,
                      loadingBuilder: (_, child, progress) =>
                          progress == null
                              ? child
                              : const ColoredBox(
                                  color: Color(0xFFE5E7EB),
                                  child: Center(
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 1.5),
                                    ),
                                  ),
                                ),
                      errorBuilder: (_, _, _) => const Center(
                          child: Icon(Icons.image_not_supported, size: 32)),
                    ),
                  ),
                  if (p.etiqueta != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: p.etiqueta!.contains('%')
                              ? Colors.pink.shade700
                              : Colors.black87,
                          borderRadius:
                              const BorderRadius.all(Radius.circular(4)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          child: Text(
                            p.etiqueta!,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: () => setState(() => _fav = !_fav),
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor:
                            Colors.white.withValues(alpha: 0.9),
                        child: Icon(
                          _fav ? Icons.favorite : Icons.favorite_border,
                          size: 16,
                          color: _fav ? Colors.red : Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Info (sin operaciones costosas en build)
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.categoria.toUpperCase(),
                    style: const TextStyle(
                        fontSize: 10,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    p.nombre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        height: 1.2),
                  ),
                  const SizedBox(height: 4),
                  Text(p.talla,
                      style: const TextStyle(
                          fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        '\$${p.precio.toStringAsFixed(0)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      if (p.precioAnterior != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          '\$${p.precioAnterior!.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Tabs auxiliares ──────────────────────────────────────────────────────
class _GuardadosTab extends StatelessWidget {
  const _GuardadosTab();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Guardados',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.favorite_border, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('Aún no tienes guardados',
                style:
                    TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            Text('Da ♥ a los productos que te gusten',
                style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  final String label;
  final IconData icon;
  const _PlaceholderTab({required this.label, required this.icon});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(label,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// ─── Bottom Navigation Bar ────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.currentIndex, required this.onTap});

  static const _items = [
    BottomNavigationBarItem(
        icon: Icon(Icons.home_outlined),
        activeIcon: Icon(Icons.home),
        label: 'Tienda'),
    BottomNavigationBarItem(
        icon: Icon(Icons.explore_outlined),
        activeIcon: Icon(Icons.explore),
        label: 'Explorar'),
    BottomNavigationBarItem(
        icon: Icon(Icons.favorite_outline),
        activeIcon: Icon(Icons.favorite),
        label: 'Guardados'),
    BottomNavigationBarItem(
        icon: Icon(Icons.person_outline),
        activeIcon: Icon(Icons.person),
        label: 'Cuenta'),
  ];

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.black,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      items: _items,
    );
  }
}
