import 'package:flutter/material.dart';
import 'api_service.dart';
import 'producto_detalle.dart';
import 'carrito_page.dart';
import 'carrito.dart';
import 'constants.dart';
import 'login_page.dart';

// ─── Color Palette (matches HTML theme) ──────────────────────────────────────
const kPrimary = Color(0xFF0058BE);
const kPrimaryContainer = Color(0xFF2170E4);
const kOnPrimary = Colors.white;
const kSurface = Color(0xFFF8F9FF);
const kOnSurface = Color(0xFF121C2A);
const kOnSurfaceVariant = Color(0xFF424754);
const kSurfaceLowest = Colors.white;
const kOutlineVariant = Color(0xFFC2C6D6);
const kSurfaceContainerHigh = Color(0xFFDEE9FC);
const kPriceRed = Color(0xFFDC2626);
const kSearchBg = Color(0xFF334155);
const kSearchBtn = Color(0xFF94A3B8);

// ─── Main ────────────────────────────────────────────────────────────────────
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mis Compras',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme:
            ColorScheme.fromSeed(seedColor: kPrimary, primary: kPrimary),
        fontFamily: 'Inter',
      ),
      home: const RootScreen(),
    );
  }
}

// ─── Root Screen (maneja BottomNav) ──────────────────────────────────────────
class RootScreen extends StatefulWidget {
  const RootScreen({super.key});
  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _selectedIndex = 0;

  void _onTabTap(int index) => setState(() => _selectedIndex = index);

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return const HomeScreen();
      case 1:
        return const _PlaceholderScreen(label: 'Explore');
      case 2:
        return const CarritoPage();
      case 3:
        return const LoginPage();
      default:
        return const HomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kSurface,
      body: _buildBody(),
      bottomNavigationBar:
          _BottomNav(selected: _selectedIndex, onTap: _onTabTap),
    );
  }
}

// ─── Bottom Navigation ────────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int selected;
  final void Function(int) onTap;
  const _BottomNav({required this.selected, required this.onTap});

  static const _items = [
    _NavTab(icon: Icons.home_rounded, filledIcon: Icons.home, label: 'Home'),
    _NavTab(
        icon: Icons.explore_outlined,
        filledIcon: Icons.explore,
        label: 'Explore'),
    _NavTab(
        icon: Icons.shopping_cart_outlined,
        filledIcon: Icons.shopping_cart,
        label: 'Cart'),
    _NavTab(
        icon: Icons.person_outline_rounded,
        filledIcon: Icons.person,
        label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      decoration: BoxDecoration(
        color: kSurfaceLowest,
        border: Border(top: BorderSide(color: kOutlineVariant)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, -2))
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(_items.length, (i) {
            final item = _items[i];
            final isActive = selected == i;
            return GestureDetector(
              onTap: () => onTap(i),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                decoration: BoxDecoration(
                  color: isActive
                      ? kPrimaryContainer.withOpacity(0.18)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isActive ? item.filledIcon : item.icon,
                      color: isActive ? kPrimary : kOnSurfaceVariant,
                      size: 24,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isActive ? kPrimary : kOnSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _NavTab {
  final IconData icon;
  final IconData filledIcon;
  final String label;
  const _NavTab(
      {required this.icon, required this.filledIcon, required this.label});
}

// ─── Placeholder ──────────────────────────────────────────────────────────────
class _PlaceholderScreen extends StatelessWidget {
  final String label;
  const _PlaceholderScreen({required this.label});
  @override
  Widget build(BuildContext context) => Scaffold(
      body: Center(
          child: Text(label,
              style: const TextStyle(fontSize: 28, color: kOnSurfaceVariant))));
}

// ─── Search Delegate ──────────────────────────────────────────────────────────
class ProductoSearchDelegate extends SearchDelegate {
  final List productos;
  ProductoSearchDelegate(this.productos);

  @override
  List<Widget>? buildActions(BuildContext context) =>
      [IconButton(icon: const Icon(Icons.clear), onPressed: () => query = '')];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null));

  @override
  Widget buildResults(BuildContext context) => _buildList();
  @override
  Widget buildSuggestions(BuildContext context) => _buildList();

  Widget _buildList() {
    final filtered = productos
        .where((p) => (p['nombre']?.toString().toLowerCase() ?? '')
            .contains(query.toLowerCase()))
        .toList();
    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final p = filtered[index];
        return ListTile(
          leading: Image.network("$baseUrl/imagenes/${p['imagen'] ?? ''}",
              width: 40,
              height: 40,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.image)),
          title: Text(p['nombre'] ?? ''),
          subtitle: Text("\$${p['precio'] ?? ''}"),
          onTap: () {
            close(context, null);
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => ProductoDetalle(producto: p)));
          },
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// HOME SCREEN
// ═══════════════════════════════════════════════════════════════════════════════
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List> _productosFuture;
  List _productosCache = [];
  String? _categoriaSeleccionada;

  final PageController _pageController = PageController();
  final TextEditingController _searchController = TextEditingController();
  int _currentPage = 0;

  // Carrusel data
  final List<Map<String, String>> _slides = [
    {
      'img': 'assets/carrusel/banner1.jpg',
      'titulo': 'No cesitas un local para vender',
      'sub': 'Inicia a vender desde casa'
    },
    {
      'img': 'assets/carrusel/banner2.jpg',
      'titulo': 'Los mejores precios del mercado',
      'sub': 'Tecnología al alcance de todos'
    },
    {
      'img': 'assets/carrusel/banner3.jpg',
      'titulo': 'Envíos rápidos a todo el país',
      'sub': 'Recibe en casa en 24 horas'
    },
  ];

  // Categorías
  final List<Map<String, dynamic>> _cats = [
    {'label': 'Smartphones', 'icon': Icons.smartphone_rounded},
    {'label': 'Laptops', 'icon': Icons.laptop_mac_rounded},
    {'label': 'Frutas y Verduras', 'icon': Icons.eco_rounded},
    {'label': 'Hogar y decoracion', 'icon': Icons.home_work_outlined},
    {'label': 'Carnes y Mariscos', 'icon': Icons.set_meal_rounded},
    {'label': 'Ropa y moda', 'icon': Icons.checkroom_rounded},
    {
      'label': 'Belleza y Cuidado Personal',
      'icon': Icons.face_retouching_natural_rounded
    },
  ];

  @override
  void initState() {
    super.initState();
    _productosFuture = obtenerProductos();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kSurface,
      // ── Fixed Header ──────────────────────────────────────────────────────
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(120),
        child: _buildHeader(context),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero Slider ────────────────────────────────────────────────
            _buildHeroSlider(),
            // ── Welcome + Categories ───────────────────────────────────────
            _buildWelcomeAndCategories(),
            // ── Featured Products ──────────────────────────────────────────
            _buildFeaturedProducts(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // ── barra de encabezado ──────────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return AppBar(
      //degradado azul para el header
      backgroundColor: const Color.fromARGB(255, 0, 89, 190),
      

      
      elevation: 4,
      automaticallyImplyLeading: false,
      flexibleSpace: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),

            // Logo centrado
            Center(
              child: ClipRect(
                child: SizedBox(
                  height: 50,
                  width: 200,
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: Image.asset(
                      'assets/icon/logo.png',
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Barra de búsqueda
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
              child: Container(
                height: 36,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF334155),
                      Color(0xFF4B5563),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    Icon(
                      Icons.search,
                      color: Colors.white.withOpacity(0.6),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                        onSubmitted: (val) => showSearch(
                          context: context,
                          delegate: ProductoSearchDelegate(
                            _productosCache,
                          ),
                          query: val,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Buscar productos...',
                          hintStyle: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => showSearch(
                        context: context,
                        delegate: ProductoSearchDelegate(
                          _productosCache,
                        ),
                        query: _searchController.text,
                      ),
                      child: Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        decoration: const BoxDecoration(
                          color: kSearchBtn,
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(10),
                            bottomRight: Radius.circular(10),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'Buscar',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── carrusel ─────────────────────────────────────────────────────────────
  Widget _buildHeroSlider() {
    return SizedBox(
      height: 280,
      child: Stack(
        children: [
          // PageView
          PageView.builder(
            controller: _pageController,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemCount: _slides.length,
            itemBuilder: (context, index) {
              final slide = _slides[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  // Background image
                  Image.asset(
                    slide['img']!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Image.network(
                      'https://images.unsplash.com/photo-1441986300917-64674bd600d8?q=80&w=2070&auto=format&fit=crop',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Container(color: const Color(0xFF1E3A5F)),
                    ),
                  ),
                  // Dark overlay
                  Container(color: Colors.black.withOpacity(0.30)),
                  // Bottom text card
                  Positioned(
                    left: 16,
                    right: 40,
                    bottom: 16,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.60),
                          borderRadius: BorderRadius.circular(12),
                          border:
                              Border.all(color: Colors.white.withOpacity(0.10)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              slide['titulo']!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Epilogue',
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              slide['sub']!,
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.90),
                                  fontSize: 13),
                            ),
                            const SizedBox(height: 10),
                            // Dots
                            Row(
                              children: List.generate(
                                  _slides.length,
                                  (d) => Container(
                                        margin: const EdgeInsets.only(right: 6),
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: _currentPage == d
                                              ? kPrimaryContainer
                                              : Colors.white.withOpacity(0.4),
                                        ),
                                      )),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          // Left arrow
          Positioned(
            left: 8,
            top: 0,
            bottom: 0,
            child: Center(
              child: _SliderArrow(
                icon: Icons.chevron_left,
                onTap: () => _pageController.previousPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.ease),
              ),
            ),
          ),
          // Right arrow
          Positioned(
            right: 8,
            top: 0,
            bottom: 0,
            child: Center(
              child: _SliderArrow(
                icon: Icons.chevron_right,
                onTap: () => _pageController.nextPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.ease),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── bienvenidos y Categories ─────────────────────────────────────────────────────
  Widget _buildWelcomeAndCategories() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            kPrimary.withOpacity(0.10),
            Colors.transparent,
          ],
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          const Text(
            'Bienvenido a Mis Compras',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Epilogue',
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: kPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Los mejores productos de la región',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: kOnSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 130,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _cats.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final cat = _cats[index];

                return _CategoryBubble(
                  label: cat['label'],
                  icon: cat['icon'],
                  isSelected: _categoriaSeleccionada == cat['label'],
                  onTap: () {
                    setState(() {
                      _categoriaSeleccionada =
                          _categoriaSeleccionada == cat['label']
                              ? null
                              : cat['label'];
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── Featured Products ─────────────────────────────────────────────────────────
  Widget _buildFeaturedProducts() {
    return FutureBuilder<List>(
      future: _productosFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator(color: kPrimary)),
          );
        }
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
                child: Text('Error: ${snapshot.error}',
                    style: const TextStyle(color: kOnSurfaceVariant))),
          );
        }

        _productosCache = snapshot.data ?? [];
        List filtered = _productosCache;

        if (_categoriaSeleccionada != null) {
          final q = _categoriaSeleccionada!.toLowerCase().split(' ').first;
          filtered = _productosCache.where((p) {
            final nombre = (p['nombre'] ?? '').toString().toLowerCase();
            final categoria = (p['categoria'] ?? '').toString().toLowerCase();
            return nombre.contains(q) || categoria.contains(q);
          }).toList();
        }

        if (filtered.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(
                child: Text('No hay productos en esta categoría.',
                    style: TextStyle(color: kOnSurfaceVariant))),
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Productos Destacados',
                    style: TextStyle(
                      fontFamily: 'Epilogue',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: kOnSurface,
                    ),
                  ),
                  const Icon(Icons.trending_up_rounded,
                      color: kPrimary, size: 26),
                ],
              ),
              const SizedBox(height: 16),

              // First product: large card
              _LargeProductCard(producto: filtered[0]),
              const SizedBox(height: 16),

              // Remaining products: 2-col grid
              if (filtered.length > 1)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.80,
                  ),
                  itemCount: filtered.length - 1,
                  itemBuilder: (context, index) =>
                      _SmallProductCard(producto: filtered[index + 1]),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ─── Category Card ────────────────────────────────────────────────────────────
class _CategoryBubble extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryBubble({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 95,
        child: Column(
          children: [
            //animasion de las categorias
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [
                          Color(0xFF3B82F6),
                          Color(0xFF0058BE),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : const LinearGradient(
                        colors: [
                          Colors.white,
                          Color(0xFFF1F5F9),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                boxShadow: [
                  BoxShadow(
                    color: isSelected
                        ? const Color(0xFF3B82F6).withOpacity(0.35)
                        : Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color:
                      isSelected ? Colors.transparent : const Color(0xFFE2E8F0),
                  width: 1,
                ),
              ),
              child: Icon(
                icon,
                size: 30,
                color: isSelected ? Colors.white : kPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: isSelected ? kPrimary : kOnSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Large Product Card ───────────────────────────────────────────────────────
class _LargeProductCard extends StatelessWidget {
  final Map producto;
  const _LargeProductCard({required this.producto});

  @override
  Widget build(BuildContext context) {
    final p = producto;
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => ProductoDetalle(producto: p))),
      child: Container(
        decoration: BoxDecoration(
          color: kSurfaceLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kOutlineVariant),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 6,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Image
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
              child: SizedBox(
                height: 280,
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Image.network(
                    "$baseUrl/imagenes/${p['imagen']}",
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Center(
                        child: Icon(Icons.image,
                            size: 80, color: kOutlineVariant)),
                  ),
                ),
              ),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                children: [
                  Text(
                    p['nombre'] ?? '',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Epilogue',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$${p['precio']}',
                    style: const TextStyle(
                      fontFamily: 'Epilogue',
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: kPriceRed,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ProductoDetalle(producto: p))),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        elevation: 0,
                        textStyle: const TextStyle(
                            fontFamily: 'Epilogue',
                            fontSize: 16,
                            fontWeight: FontWeight.w700),
                      ),
                      child: const Text('Ver más'),
                    ),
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

// ─── Small Product Card ───────────────────────────────────────────────────────
class _SmallProductCard extends StatefulWidget {
  final Map producto;
  const _SmallProductCard({required this.producto});

  @override
  State<_SmallProductCard> createState() => _SmallProductCardState();
}

class _SmallProductCardState extends State<_SmallProductCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.producto;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => ProductoDetalle(producto: p)));
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 130),
        child: Container(
          decoration: BoxDecoration(
            color: kSurfaceLowest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kOutlineVariant),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 4,
                  offset: const Offset(0, 2))
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image
                Expanded(
                  child: Center(
                    child: Image.network(
                      "$baseUrl/imagenes/${p['imagen']}",
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(Icons.image,
                          size: 48, color: kOutlineVariant),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Name
                Text(
                  p['nombre'] ?? '',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: kOnSurface),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // Price
                Text(
                  '\$${p['precio']}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: kPriceRed,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Slider Arrow ─────────────────────────────────────────────────────────────
class _SliderArrow extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _SliderArrow({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.80),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.10), blurRadius: 4)
            ],
          ),
          child: Icon(icon, size: 22, color: kOnSurface),
        ),
      ),
    );
  }
}
