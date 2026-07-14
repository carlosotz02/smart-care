// =====================================================================
// main.dart
// Punto de entrada de la app SmartCare.
// =====================================================================

import 'package:flutter/material.dart';
import 'theme/smartcare_theme.dart';
import 'screens/welcome_screen.dart';
import 'services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.inicializar();
  runApp(const SmartCareApp());
}

class SmartCareApp extends StatelessWidget {
  const SmartCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartCare',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.fondo,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.acento,
          primary: AppColors.acento,
          secondary: AppColors.acento,
        ),
        fontFamily: AppTextStyles.cuerpo.fontFamily,
      ),
      home: const WelcomeScreen(),
    );
  }
}