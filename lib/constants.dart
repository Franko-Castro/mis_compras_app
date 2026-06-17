import 'dart:io';
import 'package:flutter/foundation.dart';

String get baseUrl {
  if (kIsWeb) {
    // Para Laragon / XAMPP corriendo en la misma PC que el navegador (Web)
    return "http://localhost/mis-compras-main";
  } else if (!kIsWeb && Platform.isAndroid) {
    // Para el EMULADOR DE ANDROID (10.0.2.2 apunta al localhost de la PC host)
    return "http://10.0.2.2/mis-compras-main";
  } else {
    // Valor por defecto para otras plataformas (Windows desktop, iOS simulator, etc.)
    return "http://localhost/mis-compras-main";
  }
}