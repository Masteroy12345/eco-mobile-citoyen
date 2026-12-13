import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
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
        scaffoldBackgroundColor: const Color(0xFFF7F8F4),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF114B36),
          secondary: const Color(0xFFDDA63A),
          surface: const Color(0xFFF7F8F4),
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
  int _credits = 240;
  String _etaText = 'Demain · 07:00 – 10:00 · Point de Melen';

  Future<void> _openUrl(String raw) async {
    final uri = Uri.parse(raw);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _checkRealRoute() async {
    try {
      final res = await http
          .get(Uri.parse('${EcoMapsConfig.baseUrl}/api/distance?from=11.4978,3.8632&to=11.5205,3.8542&country=cameroon'))
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final d = jsonDecode(res.body);
        setState(() => _etaText = 'Hub Valorisation : ${d['distanceKm']} km · ${d['durationMin']} min (route réelle)');
      }
    } catch (_) {}
  }

  void _reportIncident() {
    setState(() => _credits += 25);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Color(0xFF114B36),
        content: Text('Signalement EC-0249 enregistré (+25 éco-crédits) !'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _tab == 0 ? _buildHomeFigma() : _buildSecondaryTab(),
      ),
      bottomNavigationBar: _buildFigmaBottomBar(),
    );
  }

  // Pixel-perfect match to Figma 9:46 (Mobile citoyen · 08 Accueil)
  Widget _buildHomeFigma() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
      children: [
        // Header: Gold MN avatar + Bonjour, Marie + Bell with red dot
        Row(
          children: [
            const CircleAvatar(
              radius: 22,
              backgroundColor: Color(0xFFDDA63A),
              child: Text('MN', style: TextStyle(color: Color(0xFF142820), fontWeight: FontWeight.w800, fontSize: 14)),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bonjour, Marie', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF142820))),
                  SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF5D6F66)),
                      SizedBox(width: 3),
                      Text('Melen, Yaoundé', style: TextStyle(fontSize: 12.5, color: Color(0xFF5D6F66))),
                    ],
                  ),
                ],
              ),
            ),
            Stack(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFE5EBE7)),
                  ),
                  child: const Icon(Icons.notifications_none, color: Color(0xFF142820), size: 22),
                ),
                Positioned(
                  right: 9,
                  top: 9,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(color: Color(0xFFD94A38), shape: BoxShape.circle),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Hero Card (Dark Green Gradient + Gold CTA)
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xFF0E3E2B), Color(0xFF156143)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.22),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Text('En 30 secondes', style: TextStyle(color: Color(0xFFDDA63A), fontSize: 11.5, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(
                    child: Text('Un problème\nde propreté ?',
                        style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, height: 1.15)),
                  ),
                  Container(
                    width: 72,
                    height: 72,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.10),
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset('assets/images/bottle_hero_figma.png', fit: BoxFit.contain),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text('Signalez un bac plein ou un dépôt sauvage.',
                  style: TextStyle(color: Color(0xFFD2E5DC), fontSize: 13)),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _reportIncident,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDDA63A),
                    foregroundColor: const Color(0xFF142820),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.warning_amber_rounded, size: 20),
                  label: const Text('Faire un signalement', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 4 Quick Action Square Tiles
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _quickTile(Icons.location_on_outlined, 'Carte', const Color(0xFFF0F5F2), () => _openUrl(EcoMapsConfig.map3dUrl)),
            _quickTile(Icons.local_shipping_outlined, 'Collecte', const Color(0xFFF0F5F2), _checkRealRoute),
            _quickTile(Icons.credit_card_outlined, 'Crédits', const Color(0xFFFDF5E2), () => setState(() => _tab = 3)),
            _quickTile(Icons.verified_user_outlined, 'Aide', const Color(0xFFF0F5F2), () => setState(() => _tab = 4)),
          ],
        ),
        const SizedBox(height: 16),

        // Card 1: Prochaine collecte
        _infoCard(
          icon: Icons.local_shipping_outlined,
          title: 'Prochaine collecte',
          subtitle: _etaText,
          borderColor: const Color(0xFFE5EBE7),
          bgColor: Colors.white,
          onTap: _checkRealRoute,
        ),
        const SizedBox(height: 12),

        // Card 2: 240 éco-crédits (Gold Border + Warm Cream)
        _infoCard(
          icon: Icons.credit_card_outlined,
          title: '$_credits éco-crédits',
          subtitle: 'Échangez 100 crédits contre une recharge de 500 FCFA',
          borderColor: const Color(0xFFE5B85C),
          bgColor: const Color(0xFFFDF9EC),
          onTap: () => setState(() => _tab = 3),
        ),
        const SizedBox(height: 12),

        // Card 3: EC-0248 Dépôt sauvage [En cours]
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE5EBE7)),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: Color(0xFFEEF4F0),
                child: Icon(Icons.warning_amber_rounded, color: Color(0xFF114B36), size: 20),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('EC-0248 · Dépôt sauvage', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF142820))),
                    SizedBox(height: 2),
                    Text('Melen, face au marché', style: TextStyle(fontSize: 12.5, color: Color(0xFF63756C))),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: const Color(0xFFE6F4EC), borderRadius: BorderRadius.circular(99)),
                child: const Text('En cours', style: TextStyle(color: Color(0xFF157347), fontWeight: FontWeight.w700, fontSize: 11.5)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _quickTile(IconData icon, String label, Color bg, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 78,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: const Color(0xFF142820), size: 22),
            ),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF142820))),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({required IconData icon, required String title, required String subtitle, required Color borderColor, required Color bgColor, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(18), border: Border.all(color: borderColor)),
        child: Row(
          children: [
            CircleAvatar(radius: 20, backgroundColor: const Color(0xFFEEF4F0), child: Icon(icon, color: const Color(0xFF114B36), size: 20)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: Color(0xFF142820))),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 12.5, color: Color(0xFF63756C))),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward, color: Color(0xFF142820), size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildSecondaryTab() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(_tab == 1 ? 'Carte Souveraine Yaoundé' : _tab == 3 ? 'Collecte & Éco-Crédits' : 'Mon Profil & 60 Écrans',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => _openUrl(EcoMapsConfig.map3dUrl),
          icon: const Icon(Icons.map),
          label: const Text('Ouvrir la Carte 3D Live (VPS)'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _openUrl('cm://route?sll=3.8632,11.4978&dll=3.8542,11.5205&type=vehicle'),
          icon: const Icon(Icons.navigation),
          label: const Text('Guidage Hors-Ligne CoMaps'),
        ),
      ],
    );
  }

  // Exact 5-tab Bottom Bar from Figma 9:46 with elevated gold Signaler button
  Widget _buildFigmaBottomBar() {
    return Container(
      height: 76,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5EBE7))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navBtn(0, Icons.eco_outlined, 'Accueil'),
          _navBtn(1, Icons.location_on_outlined, 'Carte'),
          GestureDetector(
            onTap: _reportIncident,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(color: Color(0xFFDDA63A), shape: BoxShape.circle),
                  child: const Icon(Icons.warning_amber_rounded, color: Color(0xFF142820), size: 22),
                ),
                const SizedBox(height: 3),
                const Text('Signaler', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF142820))),
              ],
            ),
          ),
          _navBtn(3, Icons.local_shipping_outlined, 'Collecte'),
          _navBtn(4, Icons.person_outline, 'Profil'),
        ],
      ),
    );
  }

  Widget _navBtn(int idx, IconData icon, String label) {
    final active = _tab == idx;
    final col = active ? const Color(0xFF114B36) : const Color(0xFF63756C);
    return GestureDetector(
      onTap: () => setState(() => _tab = idx),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: col, size: 23),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: active ? FontWeight.w800 : FontWeight.w500, color: col)),
        ],
      ),
    );
  }
}
