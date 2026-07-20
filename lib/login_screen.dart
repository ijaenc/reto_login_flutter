import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'home_screen.dart';
import 'login_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final formKey = GlobalKey<FormState>();

  final correoController = TextEditingController();
  final claveController = TextEditingController();
  final confirmarClaveController = TextEditingController();

  bool camposLlenos = false;

  @override
  void initState() {
    super.initState();

    correoController.addListener(revisarCampos);
    claveController.addListener(revisarCampos);
  }

  void revisarCampos() {
    final completos =
        correoController.text.trim().isNotEmpty &&
        claveController.text.isNotEmpty;

    if (camposLlenos != completos) {
      setState(() {
        camposLlenos = completos;
      });
    }
  }

  bool correoUddValido(String correo) {
    final expresionRegular = RegExp(
      r'^[a-zA-Z0-9._%+-]+@udd\.cl$',
      caseSensitive: false,
    );

    return expresionRegular.hasMatch(correo);
  }

  Future<void> iniciarSesion() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final provider = context.read<LoginProvider>();

    provider.cambiarCargando(true);

    await Future.delayed(
      const Duration(seconds: 1),
    );

    provider.guardarCorreo(
      correoController.text.trim(),
    );

    provider.cambiarCargando(false);

    if (!mounted) {
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const HomeScreen(),
      ),
    );
  }

  @override
  void dispose() {
    correoController.removeListener(revisarCampos);
    claveController.removeListener(revisarCampos);

    correoController.dispose();
    claveController.dispose();
    confirmarClaveController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LoginProvider>();

    return Scaffold(
      backgroundColor: Colors.indigo.shade50,
      appBar: AppBar(
        title: const Text('Iniciar sesión'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: 420,
            child: Card(
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircleAvatar(
                        radius: 42,
                        backgroundColor: Colors.indigo,
                        child: Icon(
                          Icons.lock,
                          size: 45,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 20),

                      const Text(
                        'Bienvenido',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),

                      const Text(
                        'Ingresa con tu correo institucional UDD',
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 28),

                      TextFormField(
                        controller: correoController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Correo UDD',
                          hintText: 'nombre.apellido@udd.cl',
                          prefixIcon: Icon(Icons.email),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          final correo = value?.trim() ?? '';

                          if (correo.isEmpty) {
                            return 'Ingresa tu correo';
                          }

                          if (!correoUddValido(correo)) {
                            return 'Debes usar un correo válido terminado en @udd.cl';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: claveController,
                        obscureText: !provider.verClave,
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: const Icon(Icons.lock),
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            onPressed: () {
                              context
                                  .read<LoginProvider>()
                                  .cambiarVisibilidadClave();
                            },
                            icon: Icon(
                              provider.verClave
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Ingresa una contraseña';
                          }

                          if (value.length < 6) {
                            return 'Debe tener al menos 6 caracteres';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: confirmarClaveController,
                        obscureText: !provider.verClave,
                        decoration: const InputDecoration(
                          labelText: 'Confirmar contraseña',
                          prefixIcon: Icon(Icons.lock_outline),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Confirma tu contraseña';
                          }

                          if (value != claveController.text) {
                            return 'Las contraseñas no coinciden';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: camposLlenos && !provider.cargando
                              ? iniciarSesion
                              : null,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                            backgroundColor: Colors.indigo,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey.shade400,
                            disabledForegroundColor: Colors.white70,
                          ),
                          child: provider.cargando
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Entrar',
                                  style: TextStyle(
                                    fontSize: 16,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
