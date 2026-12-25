import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_mobile_ads/google_mobile_ads.dart';

const String firebaseUrl = "https://genel-95d56-default-rtdb.firebaseio.com";
const String bannerAdUnitId = "ca-app-pub-3940256099942544/6300978111";

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MobileAds.instance.initialize();
  runApp(const GenelKulturApp());
}

class GenelKulturApp extends StatelessWidget {
  const GenelKulturApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Genel Kültür Yarışma Uygulaması',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const AnaSayfa(),
    );
  }
}

class SoruModel {
  final String soru;
  final String cevap;
  final String kategori;

  SoruModel({required this.soru, required this.cevap, required this.kategori});
}

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  final TextEditingController _isimController = TextEditingController();
  String _kullaniciAdi = "Yarışmacı";
  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBanner();
  }

  void _loadBanner() {
    _bannerAd = BannerAd(
      adUnitId: bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) {
            setState(() {
              _isBannerLoaded = true;
            });
          }
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _isimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF311B92), Color(0xFF512DA8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.emoji_events, size: 90, color: Colors.amber),
                      const SizedBox(height: 16),
                      const Text(
                        "GENEL KÜLTÜR\nYARIŞMA UYGULAMASI",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 32),
                      TextField(
                        controller: _isimController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: "Yarışmacı Adını Gir...",
                          hintStyle: const TextStyle(color: Colors.white70),
                          prefixIcon: const Icon(Icons.person, color: Colors.amber),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.15),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            setState(() {
                              if (_isimController.text.trim().isNotEmpty) {
                                _kullaniciAdi = _isimController.text.trim();
                              }
                            });
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => OyunEkrani(kullaniciAdi: _kullaniciAdi),
                              ),
                            );
                          },
                          icon: const Icon(Icons.play_arrow, size: 28),
                          label: const Text(
                            "YARIŞMAYA BAŞLA",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.black87,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LiderlikTablosuEkrani(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.leaderboard, color: Colors.amber),
                          label: const Text(
                            "CANLI LİDERLİK TABLOSU",
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.amber, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_isBannerLoaded && _bannerAd != null)
                SizedBox(
                  width: _bannerAd!.size.width.toDouble(),
                  height: _bannerAd!.size.height.toDouble(),
                  child: AdWidget(ad: _bannerAd!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class LiderlikTablosuEkrani extends StatefulWidget {
  const LiderlikTablosuEkrani({super.key});

  @override
  State<LiderlikTablosuEkrani> createState() => _LiderlikTablosuEkraniState();
}

class _LiderlikTablosuEkraniState extends State<LiderlikTablosuEkrani> {
  List<Map<String, dynamic>> _skorlar = [];
  bool _yukleniyor = true;
  String? _hataMesaji;

  @override
  void initState() {
    super.initState();
    _skorlariGetir();
  }

  Future<void> _skorlariGetir() async {
    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
    });

    try {
      final response = await http.get(Uri.parse('$firebaseUrl/skorlar.json'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data is Map<String, dynamic>) {
          List<Map<String, dynamic>> geciciListe = [];
          data.forEach((key, value) {
            geciciListe.add({
              'isim': value['isim'] ?? 'Yarışmacı',
              'puan': value['puan'] ?? 0,
            });
          });
          geciciListe.sort((a, b) => (b['puan'] as int).compareTo(a['puan'] as int));
          setState(() {
            _skorlar = geciciListe.take(20).toList();
            _yukleniyor = false;
          });
        } else {
          setState(() {
            _skorlar = [];
            _yukleniyor = false;
          });
        }
      } else {
        setState(() {
          _hataMesaji = "Bağlantı hatası: ${response.statusCode}";
          _yukleniyor = false;
        });
      }
    } catch (e) {
      setState(() {
        _hataMesaji = "Skorlar yüklenemedi. İnternet bağlantını kontrol et.";
        _yukleniyor = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E5F5),
      appBar: AppBar(
        title: const Text("Canlı Liderlik Tablosu"),
        backgroundColor: const Color(0xFF4527A0),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _skorlariGetir,
          ),
        ],
      ),
      body: _yukleniyor
          ? const Center(child: CircularProgressIndicator())
          : _hataMesaji != null
              ? Center(child: Padding(padding: const EdgeInsets.all(20), child: Text(_hataMesaji!, textAlign: TextAlign.center)))
              : _skorlar.isEmpty
                  ? const Center(child: Text("Henüz kayıtlı skor yok. İlk rekoru sen kır!"))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
