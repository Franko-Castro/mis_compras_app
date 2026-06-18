import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'constants.dart';

Future<List> obtenerProductos() async {
  // Ahora baseUrl es la raíz, añadimos /php/api/
  final url = Uri.parse("$baseUrl/php/api/obtener_productos.php");
  debugPrint("Solicitando productos a: $url");

  try {
    final response = await http.get(url).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      debugPrint("Respuesta recibida correctamente.");
      return jsonDecode(response.body);
    } else {
      debugPrint("Error del servidor: Código ${response.statusCode}");
      debugPrint("Cuerpo de la respuesta: ${response.body}");
      throw Exception('Error del servidor (${response.statusCode}): ${response.body}');
    }
  } catch (e) {
    debugPrint("Error de conexión o de red: $e");
    throw Exception('No se pudo conectar con el servidor: $e');
  }
}

Future<List> obtenerResenas(int idProducto) async {
  final url = Uri.parse("$baseUrl/php/obtener_resenas.php?id=$idProducto");
  debugPrint("Solicitando reseñas a: $url");

  try {
    final response = await http.get(url).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['exito'] == true) {
        return data['resenas'];
      } else {
        debugPrint("Error al obtener reseñas: ${data['mensaje']}");
        return [];
      }
    } else {
      debugPrint("Error del servidor (Reseñas): Código ${response.statusCode}");
      return [];
    }
  } catch (e) {
    debugPrint("Error de conexión al obtener reseñas: $e");
    return [];
  }
}

Future<Map<String, dynamic>> enviarResena(int idProducto, int idUsuario, int calificacion, String comentario) async {
  final url = Uri.parse("$baseUrl/php/guardar_resena.php");
  try {
    final response = await http.post(
      url,
      body: {
        'id_producto': idProducto.toString(),
        'id_usuario': idUsuario.toString(),
        'calificacion': calificacion.toString(),
        'comentario': comentario,
      },
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return {"exito": false, "mensaje": "Error del servidor (${response.statusCode})"};
  } catch (e) {
    debugPrint("Error al enviar reseña: $e");
    return {"exito": false, "mensaje": "Error de conexión"};
  }
}

Future<Map<String, dynamic>> login(String email, String contrasena) async {
  final url = Uri.parse("$baseUrl/php/api/login.php");
  debugPrint("Intentando login en: $url");

  try {
    final response = await http.post(
      url,
      body: {
        'email': email,
        'contrasena': contrasena,
      },
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data;
    } else {
      return {
        "exito": false,
        "mensaje": "Error del servidor (${response.statusCode})"
      };
    }
  } catch (e) {
    debugPrint("Error de conexión en login: $e");
    return {
      "exito": false,
      "mensaje": "Error de conexión: $e"
    };
  }
}

Future<Map<String, dynamic>> obtenerUsuario(int id) async {
  final url = Uri.parse("$baseUrl/php/obtener_usuario.php?id=$id");
  try {
    final response = await http.get(url).timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return {"exito": false, "mensaje": "Error del servidor"};
  } catch (e) {
    return {"exito": false, "mensaje": "Error de conexión: $e"};
  }
}

Future<Map<String, dynamic>> obtenerProductoDetalle(int id) async {
  final url = Uri.parse("$baseUrl/php/obtener_producto.php?id=$id");
  try {
    final response = await http.get(url).timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return {"exito": false, "mensaje": "Error del servidor"};
  } catch (e) {
    return {"exito": false, "mensaje": "Error de conexión: $e"};
  }
}

Future<List> obtenerVentasVendedor(int id) async {
  final url = Uri.parse("$baseUrl/php/vendedor_obtener_ventas.php?id_vendedor=$id");
  try {
    final response = await http.get(url).timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['ventas'] ?? [];
    }
    return [];
  } catch (e) {
    return [];
  }
}

Future<List> obtenerMisProductos(int id) async {
  final url = Uri.parse("$baseUrl/php/mis_productos.php?id=$id");
  try {
    final response = await http.get(url).timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['productos'] ?? [];
    }
    return [];
  } catch (e) {
    return [];
  }
}
//funcion para registrar un nuevo usuario

Future<Map<String, dynamic>> registrarUsuario(
  String nombre,
  String email,
  String contrasena,
) async {
  final url = Uri.parse("$baseUrl/php/api/registro.php");

  try {
    final response = await http.post(
      url,
      body: {
        'nombre': nombre,
        'email': email,
        'contrasena': contrasena,
      },
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return {
      "exito": false,
      "mensaje": "Error del servidor (${response.statusCode})"
    };
  } catch (e) {
    return {
      "exito": false,
      "mensaje": "Error de conexión: $e"
    };
  }
}