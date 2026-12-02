import 'package:flutter/material.dart';
import 'models/carrito_model.dart';
import 'screens/home_screen.dart';

// CarritoModel vive aquí a nivel de State, NO dentro de build(),
// para evitar que se recree en cada rebuild del widget raíz.
void main() {
  runApp(SportDeliveryApp(carrito: CarritoModel()));
}

class SportDeliveryApp extends StatelessWidget {
  final CarritoModel carrito;
  const SportDeliveryApp({super.key, required this.carrito});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'COBRY Sport',
      // Definir colores como constantes para evitar reconstrucción
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF9FAFB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF111827),
          primary: const Color(0xFF111827),
        ),
        // Deshabilitar el splash innecesario en botones para más fluidez
        splashFactory: InkRipple.splashFactory,
        useMaterial3: true,
      ),
      home: HomeScreen(carrito: carrito),
    );
  }
}
