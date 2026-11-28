import 'package:flutter/material.dart';

void main() {
  runApp(const NexoApp());
}

class NexoApp extends StatelessWidget {
  const NexoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NEXO',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF102C45),
        fontFamily: 'Roboto',
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icono principal
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.language,
                size: 55,
                color: Color(0xFF102C45),
              ),
            ),

            const SizedBox(height: 25),

            // Nombre de la aplicación
            const Text(
              'NEXO',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 5,
              ),
            ),

            const SizedBox(height: 10),

            // Eslogan
            const Text(
              'TU DINERO. SIN FRONTERAS.',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFFB8D1E2),
                letterSpacing: 2,
              ),
            ),

            const SizedBox(height: 60),

            const Text(
              'PLATA SIN FRONTERAS',
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFFB8D1E2),
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
