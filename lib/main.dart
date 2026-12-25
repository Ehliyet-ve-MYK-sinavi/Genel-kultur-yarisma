import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GenelKulturApp());
}

const String firebaseDbUrl = 'https://firebaseio.com';

class GenelKulturApp extends StatelessWidget {
  const GenelKulturApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Genel Kültür Yarışması',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const AnaSayfa(),
    );
  }
}

class Soru {
  final String soru;
  final List<String> secenekler;
  final int dogruIndex;

  const Soru({
    required this.soru,
    required this.secenekler,
    required this.dogruIndex,
  });
}

const List<Soru> soruHavuzu = [
  Soru(
    soru: 'Türkiye\'nin yüzölçümü bakımından en büyük ili hangisidir?',
    secenekler: ['Ankara', 'Konya', 'Sivas', 'Erzurum'],
    dogruIndex: 1,
  ),
  Soru(
    soru: 'İstiklal Marşı\'nın bestecisi kimdir?',
    secenekler: ['Mehmet Akif Ersoy', 'Osman Zeki Üngör', 'Cemal Reşit Rey', 'Adnan Saygun'],
    dogruIndex: 1,
  ),
  Soru(
    soru: 'Güneş sistemindeki en büyük gezegen hangisidir?',
    secenekler: ['Satürn', 'Neptün', 'Jüpiter', 'Uranüs'],
    dogruIndex: 2,
  ),
  Soru(
    soru: 'Mona Lisa tablosu hangi müzede sergilenmektedir?',
    secenekler: ['British Museum', 'Louvre Müzesi', 'Prado Müzesi', 'Vatikan Müzesi'],
    dogruIndex: 1,
  ),
  Soru(
    soru: 'Periyodik tabloda "Au" sembolü hangi elementi temsil eder?',
    secenekler: ['Gümüş', 'Bakır', 'Altın', 'Alüminyum'],
    dogruIndex: 2,
  ),
  Soru(
    soru: 'Suç ve Ceza romanının yazarı kimdir?',
    secenekler: ['Lev Tolstoy', 'Fyodor Dostoyevski', 'Anton Çehov', 'Maksim Gorki'],
    dogruIndex: 1,
  ),
  Soru(
    soru: 'Türkiye\'nin en yüksek dağı hangisidir?',
    secenekler: ['Erciyes Dağı', 'Kaçkar Dağı', 'Ağrı Dağı', 'Uludağ'],
    dogruIndex: 2,
  ),
  Soru(
    soru: 'İnsan vücudundaki en büyük organ hangisidir?',
    secenekler: ['Karaciğer', 'Akciğer', 'Deri', 'Beyin'],
    dogruIndex: 2,
  ),
  Soru(
    soru: 'Telefonun icadı kime aittir?',
    secenekler: ['Thomas Edison', 'Nikola Tesla', 'Alexander Graham Bell', 'Guglielmo Marconi'],
    dogruIndex: 2,
  ),
  Soru(
    soru: 'Dünyanın en uzun nehri hangisidir?',
    secenekler: ['Amazon', 'Nil', 'Yangtze', 'Mississippi'],
    dogruIndex: 1,
  ),
  Soru(
    soru: 'Hangisi bir iç denizdir?',
    secenekler: ['Ege Denizi', 'Karadeniz', 'Marmara Denizi', 'Akdeniz'],
    dogruIndex: 2,
  ),
  Soru(
    soru: 'Nobel Edebiyat Ödülü alan ilk Türk yazar kimdir?',
    secenekler: ['Yaşar Kemal', 'Orhan Pamuk', 'Aziz Nesin', 'Sabahattin Ali'],
    dogruIndex: 1,
  ),
  Soru(
    soru: 'Bir futbol maçında her takımda sahada kaç oyuncu bulunur?',
    secenekler: ['9', '10', '11', '12'],
    dogruIndex: 2,
  ),
  Soru(
    soru: 'Osmanlı Devleti\'nin kurucusu kimdir?',
    secenekler: ['Orhan Gazi', 'Osman Gazi', 'Ertuğrul Gazi', 'I. Murad'],
    dogruIndex: 1,
  ),
  Soru(
    soru: 'Japonya\'nın başkenti neresidir?',
    secenekler: ['Osaka', 'Kyoto', 'Tokyo', 'Hiroşima'],
    dogruIndex: 2,
  ),
  Soru(
    soru: 'Hangi gezegen "Kızıl Gezegen" olarak bilinir?',
    secenekler: ['Venüs', 'Mars', 'Merkür', 'Jüpiter'],
    dogruIndex: 1,
  ),
  Soru(
    soru: 'Türkiye Cumhuriyeti kaç yılında ilan edilmiştir?',
    secenekler: ['1920', '1921', '1922', '1923'],
    dogruIndex: 3,
  ),
  Soru(
    soru: 'Alternatif akımı geliştiren ünlü mucit kimdir?',
    secenekler: ['Nikola Tesla', 'Isaac Newton', 'Albert Einstein', 'Galileo Galilei'],
    dogruIndex: 0,
  ),
  Soru(
    soru: 'Dünyanın en kalabalık ülkesi hangisidir?',
    secenekler: ['Çin', 'Hindistan', 'ABD', 'Endonezya'],
    dogruIndex: 1,
  ),
  Soru(
    soru: 'Sinekli Bakkal romanının yazarı kimdir?',
    secenekler: ['Halide Edib Adıvar', 'Reşat Nuri Güntekin', 'Yakup Kadri Karaosmanoğlu', 'Peyami Safa'],
    dogruIndex: 0,
  ),
  Soru(
    soru: 'Hangisi Türkiye\'nin komşusu değildir?',
    secenekler: ['Bulgaristan', 'Gürcistan', 'Romanya', 'İran'],
    dogruIndex: 2,
  ),
  Soru(
    soru: 'Bir yılda kaç hafta vardır?',
    secenekler: ['48', '50', '52', '54'],
    dogruIndex: 2,
  ),
  Soru(
    soru: 'Atatürk\'ün doğum yılı nedir?',
    secenekler: ['1880', '1881', '1882', '1883'],
    dogruIndex: 1,
  ),
  Soru(
    soru: 'Hangi vitamin güneş ışığından sentezlenir?',
    secenekler: ['A Vitamini', 'B12 Vitamini', 'C Vitamini', 'D Vitamini'],
    dogruIndex: 3,
  ),
  Soru(
    soru: 'İnce Memed romanının yazarı kimdir?',
    secenekler: ['Yaşar Kemal', 'Orhan Kemal', 'Kemal Tahir', 'Fakir Baykurt'],
    dogruIndex: 0,
  ),
  Soru(
    soru: 'Avrupa ve Asya kıtalarını birbirine bağlayan ilimiz hangisidir?',
    secenekler: ['Çanakkale', 'İstanbul', 'İzmir', 'Kocaeli'],
    dogruIndex: 1,
  ),
  Soru(
    soru: 'Kan grubu "0 Rh(-)" olan bir kişi kimlere kan verebilir?',
    secenekler: ['Sadece 0 grubuna', 'Sadece Rh(-) olanlara', 'Tüm kan gruplarına', 'Sadece AB grubuna'],
    dogruIndex: 2,
  ),
  Soru(
    soru: 'Dünyanın doğal uydusu nedir?',
    secenekler: ['Güneş', 'Ay', 'Mars', 'Kutup Yıldızı'],
    dogruIndex: 1,
  ),
  Soru(
    soru: 'Hangi hayvan memeli değildir?',
    secenekler: ['Yarasa', 'Balina', 'Penguen', 'Yunus'],
    dogruIndex: 2,
  ),
  Soru(
    soru: 'Satrançta kaç kare vardır?',
    secenekler: ['32', '48', '64', '81'],
    dogruIndex: 2,
  ),
  Soru(
    soru: 'Çalıkuşu romanının başkahramanı kimdir?',
    secenekler: ['Bihter', 'Feride', 'Zehra', 'Nihal'],
    dogruIndex: 1,
  ),
  Soru(
    soru: 'Türkiye\'nin en büyük gölü hangisidir?',
    secenekler: ['Tuz Gölü', 'Beyşehir Gölü', 'Van Gölü', 'Eğirdir Gölü'],
    dogruIndex: 2,
  ),
  Soru(
    soru: 'Suyun kimyasal formülü nedir?',
    secenekler: ['CO2', 'H2O', 'O2', 'NaCl'],
    dogruIndex: 1,
  ),
  Soru(
    soru: 'Olimpiyat halkaları kaç tanedir?',
    secenekler: ['4', '5', '6', '7'],
    dogruIndex: 1,
  ),
  Soru(
    soru: 'Dede Korkut Hikayeleri hangi edebi döneme aittir?',
    secenekler: ['Tanzimat', 'Servet-i Fünun', 'Destan Döneminden Halk Hikayesine Geçiş', 'Cumhuriyet'],
    dogruIndex: 2,
  ),
];

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  final TextEditingController _isimController = TextEditingController();

  void _oyunaBasla() {
    final girilen = _isimController.text.trim();
    if (girilen.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen yarışmaya başlamadan önce adınızı girin.')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OyunEkrani(kullaniciAdi: girilen),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Genel Kültür Yarışması'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.leaderboard),
            tooltip: 'Liderlik Tablosu',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LiderlikTablosuEkrani()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.emoji_events, size: 90, color: Colors.amber),
            const SizedBox(height: 16),
            const Text(
              'Bilgini Test Et, Zirveye Çık!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Her oyunda 10 rastgele soru sorulur. Puanın canlı liderlik tablosuna kaydedilir.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _isimController,
              decoration: InputDecoration(
                labelText: 'Yarışmacı Adınız',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _oyunaBasla,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Yarışmaya Başla', style: TextStyle(fontSize: 18)),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LiderlikTablosuEkrani()),
                );
              },
              icon: const Icon(Icons.leaderboard),
              label: const Text('Canlı Liderlik Tablosu'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OyunEkrani extends StatefulWidget {
