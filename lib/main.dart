import 'package:flutter/material.dart';
import 'pantallas/login_pantalla.dart';

void main() => runApp(const MonedasApp());

class MonedasApp extends StatelessWidget {
  const MonedasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Monedas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const LoginPantalla(),
    );
  }
}
