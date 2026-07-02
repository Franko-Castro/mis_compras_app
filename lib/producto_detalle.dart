import 'package:flutter/material.dart';
import 'carrito.dart';
import 'constants.dart';
import 'api_service.dart';

import 'dart:ui';

class ProductoDetalle extends StatefulWidget {
  final Map producto;

  const ProductoDetalle({super.key, required this.producto});

  @override
  State<ProductoDetalle> createState() => _ProductoDetalleState();
}

class _ProductoDetalleState extends State<ProductoDetalle> {
  late Future<List> _resenasFuture;
  late Future<Map<String, dynamic>> _vendedorFuture;
  late Future<Map<String, dynamic>> _productoFuture;
  String _currentImage = '';

  @override
  void initState() {
    super.initState();
    int idProducto =
        int.tryParse(widget.producto['id_producto'].toString()) ?? 0;
    int idVendedor =
        int.tryParse(widget.producto['id_vendedor'].toString()) ?? 0;
    _currentImage = widget.producto['imagen']?.toString() ?? '';
    _resenasFuture = obtenerResenas(idProducto);
    _vendedorFuture = obtenerUsuario(idVendedor);
    _productoFuture = obtenerProductoDetalle(idProducto);
  }

  void _mostrarDialogoResena() {
    int rating = 5;
    TextEditingController comentarioController = TextEditingController();

    showDialog(
        context: context,
        builder: (context) {
          return StatefulBuilder(builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: Colors.white.withOpacity(0.95),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              title: const Text("Calificar Producto",
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Color(0xFF1E5CA3))),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("¿Cuántas estrellas le das?"),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        icon: Icon(
                          index < rating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 36,
                        ),
                        onPressed: () {
                          setStateDialog(() {
                            rating = index + 1;
                          });
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: comentarioController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: "Escribe tu opinión aquí...",
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancelar",
                      style: TextStyle(
                          color: Colors.grey, fontWeight: FontWeight.bold)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    int idUsuario =
                        1; // Por defecto 1 (Usuario invitado / cliente)
                    int idProducto = int.tryParse(
                            widget.producto['id_producto'].toString()) ??
                        0;

                    var res = await enviarResena(idProducto, idUsuario, rating,
                        comentarioController.text);
                    if (!mounted) return;
                    if (res['exito'] == true) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text("¡Reseña guardada!"),
                          backgroundColor: Colors.green));
                      setState(() {
                        _resenasFuture = obtenerResenas(idProducto);
                      });
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(res['mensaje'] ?? "Error"),
                          backgroundColor: Colors.red));
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6B00),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Enviar",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          });
        });
  }

  Widget _buildGlassCard({required Widget child, EdgeInsetsGeometry? padding}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: padding ?? const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.75),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = "$baseUrl/imagenes/$_currentImage";
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.8),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black87, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Fondo Desenfocado (Blurred Background)
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Image.network(
                imageUrl,
                key: ValueKey(imageUrl),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Container(color: Colors.grey[200]),
              ),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(color: Colors.white.withOpacity(0.2)),
            ),
          ),
          // Contenido desplazable
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Imagen Hero (Hero Image)
                  _buildGlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: AspectRatio(
                            aspectRatio: 4 / 3,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: Image.network(
                                imageUrl,
                                key: ValueKey(imageUrl),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                    Icons.image,
                                    size: 50,
                                    color: Colors.grey),
                              ),
                            ),
                          ),
                        ),
                        // Miniaturas (Thumbnails)
                        FutureBuilder<Map<String, dynamic>>(
                            future: _productoFuture,
                            builder: (context, snapshot) {
                              if (!snapshot.hasData ||
                                  snapshot.data!['exito'] != true)
                                return const SizedBox.shrink();

                              var prod = snapshot.data!['producto'];
                              List extra = prod['imagenes_extra'] ?? [];

                              List<String> allImages = [prod['imagen']];
                              for (var e in extra) {
                                if (e != null &&
                                    e.toString().trim().isNotEmpty) {
                                  allImages.add(e.toString());
                                }
                              }

                              if (allImages.length <= 1)
                                return const SizedBox.shrink();

                              return Container(
                                margin: const EdgeInsets.only(top: 16),
                                height: 64,
                                child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: allImages.length,
                                    itemBuilder: (context, index) {
                                      String img = allImages[index];
                                      bool isSelected = img == _currentImage;
                                      return GestureDetector(
                                        onTap: () =>
                                            setState(() => _currentImage = img),
                                        child: Container(
                                          width: 80,
                                          margin:
                                              const EdgeInsets.only(right: 12),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: Border.all(
                                              color: isSelected
                                                  ? const Color(0xFFFF6B00)
                                                  : Colors.transparent,
                                              width: 2,
                                            ),
                                          ),
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            child: Image.network(
                                              "$baseUrl/imagenes/$img",
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  const Icon(Icons.image,
                                                      color: Colors.grey),
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                              );
                            }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Título y Precio (Title and Price)
                  _buildGlassCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.producto['nombre'] ?? '',
                          style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E5CA3)),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '\$${widget.producto['precio']}',
                          style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E5CA3)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Vendedor y Descripción (Seller and Description)
                  _buildGlassCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Seller Info
                        FutureBuilder<Map<String, dynamic>>(
                            future: _vendedorFuture,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                    child: CircularProgressIndicator());
                              }

                              String nombreVendedor = "Tienda Local";
                              String urlFoto =
                                  "https://ui-avatars.com/api/?name=Tienda&background=random";
                              bool verificado = false;

                              if (snapshot.hasData &&
                                  snapshot.data!['exito'] == true &&
                                  snapshot.data!['usuario'] != null) {
                                var usuario = snapshot.data!['usuario'];
                                nombreVendedor =
                                    usuario['nombre'] ?? "Vendedor";
                                verificado = usuario['verificado'] == 1 ||
                                    usuario['verificado'] == '1';

                                if (usuario['foto_perfil'] != null &&
                                    usuario['foto_perfil']
                                        .toString()
                                        .isNotEmpty) {
                                  urlFoto =
                                      "$baseUrl/php/imagen.php?tipo=perfil&file=${usuario['foto_perfil']}";
                                } else {
                                  urlFoto =
                                      "https://ui-avatars.com/api/?name=${Uri.encodeComponent(nombreVendedor)}&background=random";
                                }
                              }

                              return Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: Colors.white, width: 2),
                                      image: DecorationImage(
                                        image: NetworkImage(urlFoto),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (verificado)
                                          Row(
                                            children: const [
                                              Text("Vendedor Verificado",
                                                  style: TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.black54)),
                                              SizedBox(width: 4),
                                              Icon(Icons.verified,
                                                  size: 14, color: Colors.blue),
                                            ],
                                          )
                                        else
                                          const Text("Vendedor",
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.black54)),
                                        Text(nombreVendedor,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16)),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.favorite_border,
                                      color: Colors.pink, size: 28),
                                ],
                              );
                            }),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Divider(color: Colors.black12),
                        ),
                        // Description
                        const Text("Descripción",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.black87)),
                        const SizedBox(height: 8),
                        Text(
                          widget.producto['descripcion'] ??
                              "Este producto no tiene descripción.",
                          style: const TextStyle(
                              fontSize: 14, color: Colors.black87, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Reseñas (Reviews)
                  _buildGlassCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Opiniones",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 18)),
                            TextButton.icon(
                              onPressed: _mostrarDialogoResena,
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              label: const Text("Opinar",
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              style: TextButton.styleFrom(
                                  foregroundColor: const Color(0xFFFF6B00)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        FutureBuilder<List>(
                          future: _resenasFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting)
                              return const Center(
                                  child: CircularProgressIndicator());
                            if (!snapshot.hasData || snapshot.data!.isEmpty) {
                              return const Text("No hay opiniones aún.",
                                  style: TextStyle(color: Colors.black54));
                            }
                            return ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: snapshot.data!.length,
                              separatorBuilder: (context, index) => const Divider(
                                color: Colors.black12,
                                height: 32,
                              ),
                              itemBuilder: (context, index) {
                                final resena = snapshot.data![index];
                                final int rating = int.tryParse(resena['calificacion']?.toString() ?? '5') ?? 5;
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundImage: NetworkImage(
                                        "https://ui-avatars.com/api/?name=${Uri.encodeComponent(resena['nombre'] ?? '?')}&background=random"
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(resena['nombre'] ?? '',
                                                  style: const TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 14)),
                                              Row(
                                                children: List.generate(5, (starIndex) {
                                                  return Icon(
                                                    starIndex < rating ? Icons.star : Icons.star_border,
                                                    color: Colors.amber,
                                                    size: 14,
                                                  );
                                                }),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Text(resena['comentario'] ?? '',
                                              style: const TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.black87,
                                                  height: 1.4)),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Barra inferior fija (Sticky Bottom Nav)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.6),
                    border: Border(
                        top: BorderSide(color: Colors.white.withOpacity(0.4))),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            carrito.add(widget.producto);
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text("Agregado al carrito")));
                          },
                          icon: const Icon(Icons.shopping_cart_outlined),
                          label: const Text("Agregar al carrito",
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(0xFFFF6B00), // flower-orange
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                            elevation: 5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 4,
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                            elevation: 5,
                          ),
                          child: const Text("Comprar ahora",
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
