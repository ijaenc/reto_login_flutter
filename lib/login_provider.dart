import 'package:flutter/material.dart';

class LoginProvider extends ChangeNotifier {
  bool verClave = false;
  bool cargando = false;
  String correo = '';

  void cambiarVisibilidadClave() {
    verClave = !verClave;
    notifyListeners();
  }

  void cambiarCargando(bool valor) {
    cargando = valor;
    notifyListeners();
  }

  void guardarCorreo(String valor) {
    correo = valor;
    notifyListeners();
  }
}