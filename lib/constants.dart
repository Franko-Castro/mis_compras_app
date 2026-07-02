import 'dart:io';
import 'package:flutter/foundation.dart';

String get baseUrl {

  if (kIsWeb) {
    return "http://localhost:8080";
  }

  if (Platform.isAndroid) {

    // Emulador Android
    return "http://10.0.2.2:8080";
  }

  if (Platform.isWindows) {
    return "http://localhost:8080";
  }

  // iPhone o teléfono físico
  return "http://192.168.1.XX:8080";
}