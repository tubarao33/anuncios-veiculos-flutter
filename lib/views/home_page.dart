import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Anúncios de Veículos'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(
            Icons.directions_car,
            size: 100,
            color: Colors.blue,
          ),
          const SizedBox(height: 15),
          const Text(
            'Gerenciamento de Veículos',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 25),

          menu(context, 'Marcas',
              Icons.branding_watermark, '/marcas'),

          menu(context, 'Modelos',
              Icons.directions_car, '/modelos'),

          menu(context, 'Cidades',
              Icons.location_city, '/cidades'),

          menu(context, 'Anúncios',
              Icons.campaign, '/anuncios'),

          menu(context, 'Buscar Veículos',
              Icons.search, '/busca'),
        ],
      ),
    );
  }

  Widget menu(
      BuildContext context,
      String titulo,
      IconData icone,
      String rota,
      ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          icone,
          color: Colors.blue,
          size: 30,
        ),
        title: Text(
          titulo,
          style: const TextStyle(fontSize: 18),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.pushNamed(context, rota);
        },
      ),
    );
  }
}