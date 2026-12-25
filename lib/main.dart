import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GenelKulturApp());
}

const String dbUrl = 'https://firebaseio.com';

class GenelKulturApp extends StatelessWidget {
  const GenelKulturApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Genel Kültür Yarışması',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const AnaSayfa(),
    );
  }
}

const List<Map<String, dynamic>> sorular = [
  {'s': 'Türkiye\'nin yüzölçümü en büyük ili hangisidir?', 'c': ['Ankara', 'Konya', 'Sivas', 'Erzurum'], 'd': 1},
  {'s': 'İstiklal Marşı\'nın bestecisi kimdir?', 'c': ['Mehmet Akif Ersoy', 'Osman Zeki Üngör', 'Cemal Reşit Rey', 'Adnan Saygun'], 'd': 1},
  {'s': 'Güneş sistemindeki en büyük gezegen hangisidir?', 'c': ['Satürn', 'Neptün', 'Jüpiter', 'Uranüs'], 'd': 2},
  {'s': 'Mona Lisa tablosu hangi müzededir?', 'c': ['British Museum', 'Louvre Müzesi', 'Prado Müzesi', 'Vatikan Müzesi'], 'd': 1},
  {'s': 'Periyodik tabloda Au hangi elementtir?', 'c': ['Gümüş', 'Bakır', 'Altın', 'Alüminyum'], 'd': 2},
  {'s': 'Suç ve Ceza romanının yazarı kimdir?', 'c': ['Tolstoy', 'Dostoyevski', 'Çehov', 'Gorki'], 'd': 1},
  {'s': 'Türkiye\'nin en yüksek dağı hangisidir?', 'c': ['Erciyes', 'Kaçkar', 'Ağrı Dağı', 'Uludağ'], 'd': 2},
  {'s': 'İnsan vücudundaki en büyük organ hangisidir?', 'c': ['Karaciğer', 'Akciğer', 'Deri', 'Beyin'], 'd': 2},
  {'s': 'Telefonun icadı kime aittir?', 'c': ['Edison', 'Tesla', 'Graham Bell', 'Marconi'], 'd': 2},
  {'s': 'Dünyanın en uzun nehri hangisidir?', 'c': ['Amazon', 'Nil', 'Yangtze', 'Mississippi'], 'd': 1},
  {'s': 'Hangisi bir iç denizdir?', 'c': ['Ege', 'Karadeniz', 'Marmara', 'Akdeniz'], 'd': 2},
  {'s': 'Nobel Edebiyat Ödülü alan ilk Türk yazar kimdir?', 'c': ['Yaşar Kemal', 'Orhan Pamuk', 'Aziz Nesin', 'Sabahattin Ali'], 'd': 1},
  {'s': 'Futbolda bir takımda sahada kaç oyuncu olur?', 'c': ['9', '10', '11', '12'], 'd': 2},
  {'s': 'Osmanlı Devleti\'nin kurucusu kimdir?', 'c': ['Orhan Gazi', 'Osman Gazi', 'Ertuğrul Gazi', 'I. Murad'], 'd': 1},
  {'s': 'Japonya\'nın başkenti neresidir?', 'c': ['Osaka', 'Kyoto', 'Tokyo', 'Hiroşima'], 'd': 2},
  {'s': 'Kızıl Gezegen olarak bilinen gezegen hangisidir?', 'c': ['Venüs', 'Mars', 'Merkür', 'Jüpiter'], 'd': 1},
  {'s': 'Cumhuriyet kaç yılında ilan edilmiştir?', 'c': ['1920', '1921', '1922', '1923'], 'd': 3},
  {'s': 'Alternatif akımı geliştiren mucit kimdir?', 'c': ['Nikola Tesla', 'Newton', 'Einstein', 'Galileo'], 'd': 0},
  {'s': 'Dünyanın en kalabalık ülkesi hangisidir?', 'c': ['Çin', 'Hindistan', 'ABD', 'Endonezya'], 'd': 1},
  {'s': 'Sinekli Bakkal romanının yazarı kimdir?', 'c': ['Halide Edib Adıvar', 'Reşat Nuri', 'Yakup Kadri', 'Peyami Safa'], 'd': 0},
  {'s': 'Hangisi Türkiye\'nin komşusu değildir?', 'c': ['Bulgaristan', 'Gürcistan', 'Romanya', 'İran'], 'd': 2},
  {'s': 'Bir yılda kaç hafta vardır?', 'c': ['48', '50', '52', '54'], 'd': 2},
  {'s': 'Atatürk\'ün doğum yılı nedir?', 'c': ['1880', '1881', '1882', '1883'], 'd': 1},
  {'s': 'Güneş ışığından sentezlenen vitamin hangisidir?', 'c': ['A', 'B12', 'C', 'D'], 'd': 3},
  {'s': 'İnce Memed romanının yazarı kimdir?', 'c': ['Yaşar Kemal', 'Orhan Kemal', 'Kemal Tahir', 'Fakir Baykurt'], 'd': 0},
  {'s': 'Avrupa ve Asya kıtalarını bağlayan ilimiz hangisidir?', 'c': ['Çanakkale', 'İstanbul', 'İzmir', 'Kocaeli'], 'd': 1},
  {'s': '0 Rh(-) kan grubu kimlere kan verebilir?', 'c': ['Sadece 0', 'Sadece Rh(-)', 'Tüm gruplara', 'Sadece AB'], 'd': 2},
  {'s': 'Dünyanın doğal uydusu nedir?', 'c': ['Güneş', 'Ay', 'Mars', 'Kutup Yıldızı'], 'd': 1},
  {'s': 'Hangi hayvan memeli değildir?', 'c': ['Yarasa', 'Balina', 'Penguen', 'Yunus'], 'd': 2},
  {'s': 'Satrançta kaç kare vardır?', 'c': ['32', '48', '64', '81'], 'd': 2},
  {'s': 'Çalıkuşu romanının başkahramanı kimdir?', 'c': ['Bihter', 'Feride', 'Zehra', 'Nihal'], 'd': 1},
  {'s': 'Türkiye\'nin en büyük gölü hangisidir?', 'c': ['Tuz Gölü', 'Beyşehir Gölü', 'Van Gölü', 'Eğirdir Gölü'], 'd': 2},
  {'s': 'Suyun kimyasal formülü nedir?', 'c': ['CO2', 'H2O', 'O2', 'NaCl'], 'd': 1},
  {'s': 'Olimpiyat halkaları kaç tanedir?', 'c': ['4', '5', '6', '7'], 'd': 1},
  {'s': 'Türkiye\'nin telefon alan kodu nedir?', 'c': ['+44', '+49', '+90', '+33'], 'd': 2},
];

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  final isimCtrl = TextEditingController();

  void basla() {
    final ad = isimCtrl.text.trim();
    if (ad.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen adınızı girin.')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OyunEkrani(ad: ad)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Genel Kültür Yarışması'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.emoji_events, size: 80, color: Colors.amber),
            const SizedBox(height: 16),
            const Text('Bilgini Test Et!', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            TextField(
              controller: isimCtrl,
              decoration: const InputDecoration(labelText: 'Yarışmacı Adınız', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: basla,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              child: const Text('Yarışmaya Başla', style: TextStyle(fontSize: 18)),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LiderlikEkrani())),
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              child: const Text('Liderlik Tablosu'),
            ),
          ],
        ),
      ),
    );
  }
}

class OyunEkrani extends StatefulWidget {
  final String ad;
  const OyunEkrani({super.key, required this.ad});

  @override
  State<OyunEkrani> createState() => _OyunEkraniState();
}

class _OyunEkraniState extends State<OyunEkrani> {
  late List<Map<String, dynamic>> liste;
  int idx = 0;
  int puan = 0;
  int? secilen;
  bool kilit = false;

  @override
  void initState() {
    super.initState();
    final k = List<Map<String, dynamic>>.from(sorular)..shuffle(Random());
    liste = k.take(10).toList();
  }

  void sec(int i) {
    if (kilit) return;
    setState(() {
      secilen = i;
      kilit = true;
      if (i == liste[idx]['d']) puan += 10;
    });
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      if (idx < liste.length - 1) {
        setState(() {
          idx++;
          secilen = null;
          kilit = false;
        });
      } else {
        bitir();
      }
    });
  }

  Future<void> bitir() async {
    try {
      await http.post(
        Uri.parse('$dbUrl/skorlar.json'),
        body: jsonEncode({'isim': widget.ad, 'puan': puan}),
      );
    } catch (_) {}
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Oyun Bitti!'),
        content: Text('${widget.ad}, Puanınız: $puan / 100'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Ana Sayfa'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = liste[idx];
    final secenekler = List<String>.from(s['c']);
    return Scaffold(
      appBar: AppBar(title: Text('Soru ${idx + 1}/10  |  Puan: $puan')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(s['s'], style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 20),
            for (int i = 0; i < secenekler.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ElevatedButton(
                  onPressed: () => sec(i),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: !kilit ? null : (i == s['d'] ? Colors.green : (i == secilen ? Colors.red : null)),
                  ),
                  child: Text(secenekler[i], style: const TextStyle(fontSize: 16)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class LiderlikEkrani extends StatefulWidget {
  const LiderlikEkrani({super.key});

  @override
  State<LiderlikEkrani> createState() => _LiderlikEkraniState();
}

class _LiderlikEkraniState extends State<LiderlikEkrani> {
  List<Map<String, dynamic>> skorlar = [];
  bool yukleniyor = true;

  @override
  void initState() {
    super.initState();
    yukle();
  }

  Future<void> yukle() async {
    try {
      final res = await http.get(Uri.parse('$dbUrl/skorlar.json'));
