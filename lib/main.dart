import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'viewmodels/marca_viewmodel.dart';
import 'viewmodels/modelo_viewmodel.dart';
import 'viewmodels/cidade_viewmodel.dart';
import 'viewmodels/anuncio_viewmodel.dart';

import 'views/home_page.dart';
import 'views/marcas_page.dart';
import 'views/modelos_page.dart';
import 'views/cidades_page.dart';
import 'views/anuncios_page.dart';
import 'views/busca_page.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => MarcaViewModel(),
        ),
        ChangeNotifierProvider(
          create: (_) => ModeloViewModel(),
        ),
        ChangeNotifierProvider(
          create: (_) => CidadeViewModel(),
        ),
        ChangeNotifierProvider(
          create: (_) => AnuncioViewModel(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Anúncios de Veículos',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
        useMaterial3: true,
      ),

      initialRoute: '/',

      routes: {
        '/': (context) => const HomePage(),
        '/marcas': (context) => const MarcasPage(),
        '/modelos': (context) => const ModelosPage(),
        '/cidades': (context) => const CidadesPage(),
        '/anuncios': (context) => const AnunciosPage(),
        '/busca': (context) => const BuscaPage(),
      },
    );
  }
}