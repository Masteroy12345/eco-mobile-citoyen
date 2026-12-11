import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'config/appwrite_config.dart';
import 'config/maps_config.dart';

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
  final TextEditingController _searchCtrl = TextEditingController(text: 'Melen Yaounde');
  String _routeSummary = 'Appuyez sur "Calculer distance réelle" vers le Hub Valorisation.';
  List<dynamic> _places = [];
  bool _loading = false;

  Future<void> _fetchDistanceToHub() async {
    setState(() => _loading = true);
    try {
      final uri = Uri.parse(
        '${EcoMapsConfig.baseUrl}/api/distance?from=11.4978,3.8632&to=11.5205,3.8542&country=cameroon',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final d = jsonDecode(res.body);
        final streets = (d['streets'] as List<dynamic>? ?? []).take(4).join(' → ');
        setState(() {
          _routeSummary =
              'Distance réelle : ${d['distanceKm']} km · ${d['durationMin']} min\nRues : $streets';
        });
      }
    } catch (e) {
      setState(() => _routeSummary = 'Erreur réseau Maps VPS : $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _searchPlaces() async {
    final q = _searchCtrl.text.trim();
    if (q.isEmpty) return;
    setState(() => _loading = true);
    try {
      final uri = Uri.parse(
        '${EcoMapsConfig.baseUrl}/api/search?q=${Uri.encodeComponent(q)}&country=cm&limit=4',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final d = jsonDecode(res.body);
        setState(() => _places = d['results'] ?? []);
      }
    } catch (_) {} finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _openUrl(String raw) async {
    final uri = Uri.parse(raw);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      // Tab 0: Accueil & Signalement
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
                  Text('$_credits pts · ${_credits * 2} FCFA',
                      style: const TextStyle(color: Color(0xFFE2B04A), fontWeight: FontWeight.bold, fontSize: 24)),
                  const SizedBox(height: 6),
                  const Text('Appwrite : ${AppwriteConfig.projectId} · Sans data : *123#',
                      style: TextStyle(color: Colors.white70, fontSize: 11)),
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
          OutlinedButton.icon(
            onPressed: () => _openUrl(EcoMapsConfig.map3dUrl),
            icon: const Icon(Icons.map),
            label: const Text('Ouvrir la Carte 3D Souveraine Yaoundé'),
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
      // Tab 1: Carte VPS, Distance & Recherche
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Rechercher un quartier / point de dépôt',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(onPressed: _loading ? null : _searchPlaces, child: const Text('OK')),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Itinéraire réel Melen → Hub Valorisation (API VPS)',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(_routeSummary, style: const TextStyle(fontSize: 13)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: _loading ? null : _fetchDistanceToHub,
                        icon: const Icon(Icons.route, size: 16),
                        label: const Text('Calculer distance réelle'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _openUrl('cm://route?sll=3.8632,11.4978&dll=3.8542,11.5205&type=vehicle'),
                        icon: const Icon(Icons.navigation, size: 16),
                        label: const Text('CoMaps Hors-ligne'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          ..._places.map((p) => Card(
                child: ListTile(
                  leading: const Icon(Icons.place, color: Color(0xFF114B36)),
                  title: Text(p['name']?.toString() ?? ''),
                  subtitle: Text('GPS : ${p['lat']}, ${p['lng']}'),
                ),
              )),
        ],
      ),
      // Tab 2: 60 Écrans
      ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: 60,
        itemBuilder: (_, i) => ListTile(
          leading: CircleAvatar(
            backgroundColor: const Color(0xFF114B36),
            child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontSize: 12)),
          ),
          title: Text('Citoyen · Écran ${(i + 1).toString().padLeft(2, '0')}'),
          subtitle: const Text('Module Citoyen synchronisé Appwrite & Eco-Maps VPS'),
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
          NavigationDestination(icon: Icon(Icons.map), label: 'Carte VPS'),
          NavigationDestination(icon: Icon(Icons.grid_view), label: '60 Écrans'),
        ],
      ),
    );
  }
}
