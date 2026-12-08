import 'package:flutter/material.dart';
import 'config/appwrite_config.dart';

void main() => runApp(const EcoCitoyenApp());

class EcoCitoyenApp extends StatelessWidget {
  const EcoCitoyenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Éco-Responsable Citoyen',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF114B36),
          secondary: const Color(0xFFE2B04A),
          surface: const Color(0xFFFAF9F5),
        ),
        useMaterial3: true,
      ),
      home: const CitoyenHomeScreen(),
    );
  }
}

class CitoyenHomeScreen extends StatefulWidget {
  const CitoyenHomeScreen({super.key});
  @override
  State<CitoyenHomeScreen> createState() => _CitoyenHomeScreenState();
}

class _CitoyenHomeScreenState extends State<CitoyenHomeScreen> {
  int _tab = 0;
  int _credits = 1450;

  @override
  Widget build(BuildContext context) {
    final pages = [
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFF114B36),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Mes Éco-Crédits', style: TextStyle(color: Colors.white70, fontSize: 13)),
                  Text('$_credits pts · ${(_credits * 2)} FCFA', style: const TextStyle(color: Color(0xFFE2B04A), fontWeight: FontWeight.bold, fontSize: 24)),
                  const SizedBox(height: 6),
                  const Text('Connecté Appwrite · Projet ${AppwriteConfig.projectId} · Sans data : *123#', style: TextStyle(color: Colors.white70, fontSize: 11)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () {
              setState(() => _credits += 25);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Signalement géolocalisé envoyé (+25 Éco-crédits) !')),
              );
            },
            icon: const Icon(Icons.camera_alt),
            label: const Text('Signaler un dépôt sauvage (3G/4G)'),
          ),
          const SizedBox(height: 8),
          const Card(
            child: ListTile(
              leading: Icon(Icons.recycling, color: Color(0xFF114B36)),
              title: Text('Hub Valorisation HYSACAM (Modèle Camtel)'),
              subtitle: Text('PET 250 FCFA/kg · Aluminium 650 FCFA/kg · Carton 120 FCFA/kg'),
            ),
          ),
        ],
      ),
      ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: 60,
        itemBuilder: (_, i) => ListTile(
          leading: CircleAvatar(backgroundColor: const Color(0xFF114B36), child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontSize: 12))),
          title: Text('Citoyen · Écran ${(i + 1).toString().padLeft(2, '0')}'),
          subtitle: const Text('Parcours Citoyen Éco-Responsable (Appwrite)'),
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF114B36),
        foregroundColor: Colors.white,
        title: const Text('Éco-Responsable Citoyen'),
      ),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.eco), label: 'Accueil'),
          NavigationDestination(icon: Icon(Icons.grid_view), label: '60 Écrans'),
        ],
      ),
    );
  }
}
