
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'theme/app_theme.dart';
import 'navigation/app_routes.dart';
import 'providers/cafe_provider.dart';
import 'providers/stock_provider.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';


Future<void> main() async{
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(),
        ),
        ChangeNotifierProvider<CafeProvider>(
          create: (_) => CafeProvider(),
        ),
        ChangeNotifierProxyProvider<CafeProvider, StockProvider>(
          create: (_) => StockProvider(),
          update: (_, cafe, stock) {
            stock!.setCafe(cafe.activeCafeId);
            return stock;
          },
        ),
      ],
      child: const CafeStockApp(),
    ),
  );

}

class CafeStockApp extends StatelessWidget {
  const CafeStockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CafeStock',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,

      initialRoute: AppRoutes.root,
      routes: AppRoutes.routes,
    );
  }
}
