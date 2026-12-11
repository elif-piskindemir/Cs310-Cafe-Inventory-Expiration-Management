
import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'navigation/app_routes.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async{
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const CafeStockApp());
}

class CafeStockApp extends StatelessWidget {
  const CafeStockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CafeStock',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,

      initialRoute: AppRoutes.login,
      routes: AppRoutes.routes,
    );
  }
}
