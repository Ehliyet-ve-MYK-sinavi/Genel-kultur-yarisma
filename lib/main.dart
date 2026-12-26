import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  ReklamYoneticisi.gecisReklamiYukle();
  ReklamYoneticisi.odulluReklamYukle();
  runApp(const GenelKulturApp());
}

// --- YÜKSEK GELİRLİ 3'LÜ REKLAM YÖNETİCİSİ ---
class ReklamYoneticisi {
  // Yayın aşamasında buradaki test kimliklerini kendi AdMob birim kimliklerinizle değiştireceksiniz
    static const String bannerId = 'ca-app-pub-1882044130246717/8509922970';
  static const String gecisId = 'ca-app-pub-1882044130246717/5152811094';
  static const String odulluId = 'ca-app-pub-1882044130246717/1854207259';

  static InterstitialAd? _gecisReklami;
  static RewardedAd? _odulluReklam;
  static int _oyunSayaci = 0;

  // 1. Geçiş Reklamı (Her 2 oyun sonunda bir gösterir)
  static void gecisReklamiYukle() {
    InterstitialAd.load(
      adUnitId: gecisId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _gecisReklami = ad,
        onAdFailedToLoad: (err) => _gecisReklami = null,
      ),
    );
  }

  static void oyunSonuGecisGoster() {
    _oyunSayaci++;
    if (_oyunSayaci % 2 == 0 && _gecisReklami != null) {
      _gecisReklami!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          gecisReklamiYukle();
        },
        onAdFailedToShowFullScreenContent: (ad, err) {
          ad.dispose();
          gecisReklamiYukle();
        },
      );
      _gecisReklami!.show();
      _gecisReklami = null;
    }
  }

  // 2. Ödüllü Reklam (2X Puan, Ekstra Can veya 50:50 Joker için)
  static void odulluReklamYukle() {
    RewardedAd.load(
      adUnitId: odulluId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _odulluReklam = ad,
        onAdFailedToLoad: (err) => _odulluReklam = null,
      ),
    );
  }

  static void odulluReklamGoster({required VoidCallback odulKazanildi}) {
    if (_odulluReklam != null) {
      _odulluReklam!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          odulluReklamYukle();
        },
        onAdFailedToShowFullScreenContent: (ad, err) {
          ad.dispose();
          odulluReklamYukle();
        },
      );
      _odulluReklam!.show(onUserEarnedReward: (ad, reward) {
        odulKazanildi();
      });
      _odulluReklam = null;
    } else {
      odulluReklamYukle();
    }
  }
}

// 3. Alt Banner Widget'ı (Ekranların en altına tek satırla eklenir)
class AltBannerReklam extends StatefulWidget {
  const AltBannerReklam({super.key});
  @override
  State<AltBannerReklam> createState() => _AltBannerReklamState();
}

class _AltBannerReklamState extends State<AltBannerReklam> {
  BannerAd? _bannerAd;
  bool _yuklendi = false;

  @override
  void initState() {
    super.initState();
    _bannerAd = BannerAd(
      adUnitId: ReklamYoneticisi.bannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => setState(() => _yuklendi = true),
        onAdFailedToLoad: (ad, err) => ad.dispose(),
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_yuklendi || _bannerAd == null) return const SizedBox.shrink();
    return SizedBox(
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }
}


// --- AKTİF OYUNCU OTURUM YÖNETİCİSİ (RÜTBE & SEVİYE DESTEKLİ) ---
class OyuncuOturumu {
  static String kullaniciAdi = 'Misafir';
  static String sosyalMedya = '';
  static bool misafirMi = true;
  static int toplamPuan = 0;

  static int get seviye => (toplamPuan ~/ 100) + 1;

  static String rutbeGetir(bool trMi) {
    if (toplamPuan < 100) return trMi ? '🌱 Çaylak' : '🌱 Rookie';
    if (toplamPuan < 250) return trMi ? '📘 Meraklı' : '📘 Curious';
    if (toplamPuan < 500) return trMi ? '🧭 Bilgi Avcısı' : '🧭 Knowledge Hunter';
    if (toplamPuan < 1000) return trMi ? '🎓 Profesör' : '🎓 Professor';
    return trMi ? '👑 Efsane Bilgin' : '👑 Legend Scholar';
  }

  static void girisYap({
    required String ad,
    String sosyal = '',
    bool misafir = false,
    int puan = 0,
  }) {
    kullaniciAdi = ad;
    sosyalMedya = sosyal;
    misafirMi = misafir;
    toplamPuan = puan;
  }

  static void cikisYap() {
    kullaniciAdi = 'Misafir';
    sosyalMedya = '';
    misafirMi = true;
    toplamPuan = 0;
  }
}


class GenelKulturApp extends StatelessWidget {
  const GenelKulturApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Genel Kültür Yarışması',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const GirisEkrani(),
    );
  }
}

class Soru {
  final String soru;
  final List<String> secenekler;
  final int dogruIndex;

  Soru(this.soru, this.secenekler, this.dogruIndex);
}

final List<Soru> tumSorular = [
  Soru('Türkiye\'nin en yüksek dağı hangisidir?', ['Erciyes', 'Ağrı Dağı', 'Uludağ', 'Kaçkar'], 1),
  Soru('İstiklal Marşı\'nın şairi kimdir?', ['Ziya Gökalp', 'Namık Kemal', 'Mehmet Akif Ersoy', 'Yahya Kemal'], 2),
  Soru('Güneş sistemindeki en büyük gezegen hangisidir?', ['Satürn', 'Mars', 'Jüpiter', 'Neptün'], 2),
  Soru('Tarihte sıfırı ilk kullanan uygarlık hangisidir?', ['Sümerler', 'Mayalar', 'Mısırlılar', 'Romalılar'], 1),
  Soru('Türkiye\'nin yüzölçümü bakımından en büyük ili hangisidir?', ['Ankara', 'Sivas', 'Konya', 'Erzurum'], 2),
  Soru('Mona Lisa tablosu kime aittir?', ['Picasso', 'Van Gogh', 'Leonardo da Vinci', 'Michelangelo'], 2),
  Soru('Suyun kimyasal formülü nedir?', ['CO2', 'H2O', 'O2', 'NaCl'], 1),
  Soru('Osmanlı Devleti\'nin ilk başkenti neresidir?', ['Bursa', 'Edirne', 'Söğüt', 'İstanbul'], 2),
  Soru('Periyodik tabloda "Au" simgesi hangi elementi temsil eder?', ['Gümüş', 'Bakır', 'Altın', 'Alüminyum'], 2),
  Soru('Dünyanın en uzun nehri hangisidir?', ['Amazon', 'Nil', 'Fırat', 'Mississippi'], 1),
  Soru('Türkiye Cumhuriyeti\'nin ilk Cumhurbaşkanı kimdir?', ['İsmet İnönü', 'Mustafa Kemal Atatürk', 'Celal Bayar', 'Fevzi Çakmak'], 1),
  Soru('Bir yılda kaç hafta vardır?', ['48', '50', '52', '54'], 2),
  Soru('Hangi gezegen "Kızıl Gezegen" olarak bilinir?', ['Venüs', 'Mars', 'Merkür', 'Uranüs'], 1),
  Soru('Çanakkale Zaferi hangi yıl kazanılmıştır?', ['1914', '1915', '1919', '1923'], 1),
  Soru('İnsan vücudundaki en büyük organ hangisidir?', ['Karaciğer', 'Kalp', 'Deri', 'Akciğer'], 2),
  Soru('Fatih Sultan Mehmet İstanbul\'u kaç yılında fethetmiştir?', ['1451', '1453', '1461', '1481'], 1),
  Soru('Aşağıdakilerden hangisi bir kıta değildir?', ['Avrupa', 'Afrika', 'Grönland', 'Avustralya'], 2),
  Soru('Su deniz seviyesinde kaç santigrat derecede kaynar?', ['90', '95', '100', '110'], 2),
  Soru('Türk alfabesinde kaç harf vardır?', ['28', '29', '30', '31'], 1),
  Soru('Hangi hayvan memeli değildir?', ['Yarasa', 'Yunus', 'Penguen', 'Balina'], 2),
  Soru('Türkiye\'nin en büyük gölü hangisidir?', ['Tuz Gölü', 'Van Gölü', 'Beyşehir Gölü', 'Eğirdir Gölü'], 1),
  Soru('Ampulü kim geliştirmiştir?', ['Nikola Tesla', 'Thomas Edison', 'Alexander Graham Bell', 'Isaac Newton'], 1),
  Soru('Telefonu kim icat etmiştir?', ['Graham Bell', 'Marconi', 'Galileo', 'Einstein'], 0),
  Soru('Dünyanın uydusu nedir?', ['Güneş', 'Ay', 'Mars', 'Kutup Yıldızı'], 1),
  Soru('Türkiye\'nin kaç coğrafi bölgesi vardır?', ['5', '6', '7', '8'], 2),
  Soru('Nutuk adlı eser kime aittir?', ['İsmet İnönü', 'Kazım Karabekir', 'Mustafa Kemal Atatürk', 'Halide Edip Adıvar'], 2),
  Soru('Aspirinin hammaddesi hangi ağaçtır?', ['Çam', 'Söğüt', 'Meşe', 'Kavak'], 1),
  Soru('Olimpiyat bayrağında kaç halka vardır?', ['4', '5', '6', '7'], 1),
  Soru('Aşağıdakilerden hangisi ana renklerden biridir?', ['Yeşil', 'Turuncu', 'Mavi', 'Mor'], 2),
  Soru('Yerçekimi kanununu kim bulmuştur?', ['Einstein', 'Isaac Newton', 'Tesla', 'Pasteur'], 1),
  Soru('Türkiye\'nin başkenti neresidir?', ['İstanbul', 'İzmir', 'Ankara', 'Bursa'], 2),
  Soru('Kutup ayıları hangi kutupta yaşar?', ['Güney Kutbu', 'Kuzey Kutbu', 'Her ikisinde', 'Ekvator'], 1),
  Soru('Bir futbol takımında sahada kaç oyuncu bulunur?', ['9', '10', '11', '12'], 2),
  Soru('Hangisi kış meyvesidir?', ['Karpuz', 'Çilek', 'Portakal', 'Kiraz'], 2),
  Soru('Atatürk\'ün doğum yılı nedir?', ['1880', '1881', '1882', '1883'], 1),
      Soru('Türkiye\'nin en kalabalık şehri hangisidir?', ['Ankara', 'İzmir', 'İstanbul', 'Bursa'], 2),
  Soru('İstiklal Marşı hangi yıl kabul edilmiştir?', ['1920', '1921', '1922', '1923'], 1),
  Soru('Güneş\'e en yakın gezegen hangisidir?', ['Venüs', 'Mars', 'Merkür', 'Dünya'], 2),
  Soru('Türkiye\'nin en uzun nehri hangisidir?', ['Fırat', 'Dicle', 'Kızılırmak', 'Sakarya'], 2),
  Soru('Nobel Ödülü alan ilk Türk bilim insanı kimdir?', ['Orhan Pamuk', 'Aziz Sancar', 'Cahit Arf', 'Oktay Sinanoğlu'], 1),
  Soru('Cumhuriyet hangi tarihte ilan edilmiştir?', ['29 Ekim 1923', '23 Nisan 1920', '19 Mayıs 1919', '30 Ağustos 1922'], 0),
  Soru('Dünyanın en büyük okyanusu hangisidir?', ['Atlas Okyanusu', 'Hint Okyanusu', 'Büyük (Pasifik) Okyanus', 'Kuzey Buz Denizi'], 2),
  Soru('Kıbrıs Barış Harekatı hangi yılda gerçekleşmiştir?', ['1964', '1974', '1980', '1983'], 1),
  Soru('İnsan kalbi kaç odacıktan oluşur?', ['2', '3', '4', '5'], 2),
  Soru('Pamukkale Travertenleri hangi ilimizdedir?', ['Aydın', 'Muğla', 'Denizli', 'Antalya'], 2),
  Soru('Suç ve Ceza romanının yazarı kimdir?', ['Tolstoy', 'Dostoyevski', 'Çehov', 'Gogol'], 1),
  Soru('Hangi elementin kimyasal simgesi "Fe"dir?', ['Flor', 'Fosfor', 'Demir', 'Kurşun'], 2),
  Soru('Türkiye\'nin en güneyindeki ili hangisidir?', ['Mersin', 'Antalya', 'Hatay', 'Adana'], 2),
  Soru('İlk Türk matbaasını kim kurmuştur?', ['Katip Çelebi', 'İbrahim Müteferrika', 'Evliya Çelebi', 'Ahmet Cevdet Paşa'], 1),
  Soru('Bir basketbol maçında sahada bir takımdan kaç oyuncu bulunur?', ['5', '6', '7', '11'], 0),
  Soru('Sümela Manastırı hangi ilimizdedir?', ['Rize', 'Artvin', 'Trabzon', 'Giresun'], 2),
  Soru('Güneş ışınları dünyaya yaklaşık kaç dakikada ulaşır?', ['2 dakika', '8 dakika', '20 dakika', '45 dakika'], 1),
  Soru('Çalıkuşu romanının yazarı kimdir?', ['Halide Edip Adıvar', 'Reşat Nuri Güntekin', 'Yakup Kadri', 'Peyami Safa'], 1),
  Soru('Dünyanın en yüksek şelalesi olan Angel Şelalesi hangi ülkededir?', ['Brezilya', 'Venezuela', 'Kanada', 'Norveç'], 1),
  Soru('TBMM hangi tarihte açılmıştır?', ['19 Mayıs 1919', '23 Nisan 1920', '29 Ekim 1923', '10 Kasım 1938'], 1),
  Soru('Hangi kan grubu "genel alıcı" olarak bilinir?', ['0 Rh-', 'A Rh+', 'B Rh-', 'AB Rh+'], 3),
  Soru('Nemrut Dağı heykelleri hangi ilimizdedir?', ['Şanlıurfa', 'Adıyaman', 'Malatya', 'Mardin'], 1),
  Soru('Satrançta toplam kaç kare vardır?', ['32', '48', '64', '81'], 2),
  Soru('Piri Reis\'in ünlü eseri hangisidir?', ['Seyahatname', 'Kitab-ı Bahriye', 'Cihannüma', 'Divan-ı Lügati\'t-Türk'], 1),
  Soru('Ses en hızlı hangi ortamda yayılır?', ['Hava (Gaz)', 'Su (Sıvı)', 'Demir (Katı)', 'Boşluk'], 2),
  Soru('Türkiye\'nin en kuzey ucu olan İnceburun hangi ilimizdedir?', ['Samsun', 'Sinop', 'Kastamonu', 'Bartın'], 1),
  Soru('Don Kişot romanının yazarı kimdir?', ['Shakespeare', 'Cervantes', 'Victor Hugo', 'Goethe'], 1),
  Soru('Bir günde kaç saniye vardır?', ['3600', '43200', '86400', '144000'], 2),
  Soru('Malazgirt Meydan Muharebesi hangi yılda yapılmıştır?', ['1040', '1071', '1176', '1243'], 1),
  Soru('İznik Çinileri ile ünlü ilimiz hangisidir?', ['Kütahya', 'Bursa', 'Bilecik', 'Çanakkale'], 1),
  Soru('DNA\'nın yapısını keşfeden bilim insanları kimlerdir?', ['Watson ve Crick', 'Curie ve Becquerel', 'Pasteur ve Koch', 'Tesla ve Edison'], 0),
  Soru('Hangi gezegenin halkaları en belirgindir?', ['Jüpiter', 'Satürn', 'Uranüs', 'Neptün'], 1),
  Soru('Safahat adlı şiir kitabı kime aittir?', ['Necip Fazıl Kısakürek', 'Mehmet Akif Ersoy', 'Nazım Hikmet', 'Orhan Veli'], 1),
  Soru('Periyodik tabloda "O" simgesi hangi elementi temsil eder?', ['Oksijen', 'Osmiyum', 'Altın', 'Gümüş'], 0),
  Soru('İnce Memed romanının yazarı kimdir?', ['Orhan Kemal', 'Yaşar Kemal', 'Kemal Tahir', 'Sabahattin Ali'], 1),
  Soru('Dünyanın en derin gölü hangisidir?', ['Baykal Gölü', 'Hazar Gölü', 'Superior Gölü', 'Van Gölü'], 0),
  Soru('Kurtuluş Savaşı\'nda Doğu Cephesi komutanı kimdir?', ['İsmet İnönü', 'Fevzi Çakmak', 'Kazım Karabekir', 'Refet Bele'], 2),
  Soru('Işığın boşluktaki hızı saniyede yaklaşık kaç kilometredir?', ['150.000 km', '300.000 km', '450.000 km', '600.000 km'], 1),
  Soru('Efes Antik Kenti hangi ilimizdedir?', ['Aydın', 'Muğla', 'İzmir', 'Manisa'], 2),
  Soru('Sefiller romanının yazarı kimdir?', ['Balzac', 'Victor Hugo', 'Emile Zola', 'Alexandre Dumas'], 1),
  Soru('Türkiye\'nin ilk yerli otomobili hangisidir?', ['Anadol', 'Devrim', 'Togg', 'Şahin'], 1),
  Soru('Bir üçgenin iç açıları toplamı kaç derecedir?', ['90', '180', '270', '360'], 1),
  Soru('Hangi gezegen kendi ekseni etrafında diğerlerinden ters yönde döner?', ['Mars', 'Venüs', 'Jüpiter', 'Satürn'], 1),
  Soru('Kürk Mantolu Madonna kitabının yazarı kimdir?', ['Sabahattin Ali', 'Sait Faik Abasıyanık', 'Oğuz Atay', 'Ahmet Hamdi Tanpınar'], 0),
  Soru('Dünyanın en büyük adası hangisidir?', ['Madagaskar', 'Grönland', 'Borneo', 'Yeni Gine'], 1),
  Soru('İstanbul\'u fetheden Osmanlı padişahı kimdir?', ['Yavuz Sultan Selim', 'Kanuni Sultan Süleyman', 'Fatih Sultan Mehmet', 'II. Bayezid'], 2),
  Soru('İnsan vücudunda kaç çift kromozom bulunur?', ['21', '22', '23', '24'], 2),
  Soru('Göbeklitepe hangi ilimizdedir?', ['Gaziantep', 'Mardin', 'Şanlıurfa', 'Diyarbakır'], 2),
  Soru('Hangi spor dalında "smç" (smaç) terimi kullanılır?', ['Futbol', 'Voleybol ve Basketbol', 'Tenis', 'Hentbol'], 1),
  Soru('Kız Kulesi hangi şehrimizdedir?', ['İzmir', 'Çanakkale', 'İstanbul', 'Bursa'], 2),
  Soru('Suyun donma noktası deniz seviyesinde kaç santigrat derecedir?', ['-10', '-5', '0', '4'], 2),
  Soru('Divan-ı Lügati\'t-Türk adlı eseri kim yazmıştır?', ['Yusuf Has Hacip', 'Kaşgarlı Mahmud', 'Ahmet Yesevi', 'Ali Şir Nevai'], 1),
  Soru('Dünyanın en yüksek dağı Everest hangi kıtadadır?', ['Avrupa', 'Asya', 'Güney Amerika', 'Afrika'], 1),
  Soru('1923 yılında Türkiye\'nin başkenti olmadan önce başkent neresiydi?', ['Bursa', 'Edirne', 'İstanbul', 'Konya'], 2),
  Soru('Hangi organımız vücuttaki kanı temizler ve süzer?', ['Mide', 'Böbrekler', 'Pankreas', 'Dalak'], 1),
  Soru('Tutunamayanlar romanının yazarı kimdir?', ['Oğuz Atay', 'Orhan Pamuk', 'Yusuf Atılgan', 'Adalet Ağaoğlu'], 0),
  Soru('Türkiye\'nin en büyük adası hangisidir?', ['Bozcaada', 'Gökçeada', 'Marmara Adası', 'Büyükada'], 1),
  Soru('Romen rakamlarıyla "L" harfi hangi sayıyı ifade eder?', ['10', '50', '100', '500'], 1),
  Soru('Hangi hayvan kış uykusuna yatmaz?', ['Ayı', 'Kirpi', 'Kurt', 'Yarasa'], 2),
  Soru('Mevlana Celaleddin Rumi\'nin türbesi hangi ilimizdedir?', ['Karaman', 'Konya', 'Kayseri', 'Sivas'], 1),
  Soru('Kuzey Yarım Küre\'de en uzun gündüz hangi tarihte yaşanır?', ['21 Mart', '21 Haziran', '23 Eylül', '21 Aralık'], 1),
  Soru('Hangi meyve C vitamini bakımından en zengin olanlardandır?', ['Muz', 'Kivi ve Portakal', 'Elma', 'Armut'], 1),
  Soru('Tarihte bilinen ilk yazılı antlaşma hangisidir?', ['Kadeş Antlaşması', 'Versay Antlaşması', 'Lozan Antlaşması', 'Mondros Ateşkesi'], 0),
  Soru('Türkiye\'de kaç il vardır?', ['79', '80', '81', '82'], 2),
  Soru('Dünya\'nın kendi ekseni etrafında dönmesi sonucu ne oluşur?', ['Mevsimler', 'Gece ve gündüz', 'Gelgit olayları', 'Ay tutulması'], 1),

];
// --- DİL VE ÇEVİRİ YÖNETİCİSİ (TR / EN) ---
class DilYoneticisi {
  static String dil = 'tr';
  static bool get trMi => dil == 'tr';

  static String t(String trMetin, String enMetin) => trMi ? trMetin : enMetin;
}

final List<Soru> engSorular = [
  Soru('What is the highest mountain in the world?', ['K2', 'Mount Everest', 'Kilimanjaro', 'Mont Blanc'], 1),
  Soru('Which planet is known as the Red Planet?', ['Venus', 'Mars', 'Jupiter', 'Saturn'], 1),
  Soru('What is the chemical formula for water?', ['CO2', 'H2O', 'O2', 'NaCl'], 1),
  Soru('Who painted the Mona Lisa?', ['Van Gogh', 'Picasso', 'Leonardo da Vinci', 'Michelangelo'], 2),
  Soru('What is the largest ocean on Earth?', ['Atlantic Ocean', 'Indian Ocean', 'Pacific Ocean', 'Arctic Ocean'], 2),
  Soru('In which year did World War II end?', ['1943', '1944', '1945', '1946'], 2),
  Soru('What is the capital city of Japan?', ['Seoul', 'Beijing', 'Tokyo', 'Bangkok'], 2),
  Soru('Which element has the chemical symbol "Au"?', ['Silver', 'Copper', 'Gold', 'Aluminum'], 2),
  Soru('How many continents are there on Earth?', ['5', '6', '7', '8'], 2),
  Soru('Who developed the theory of relativity?', ['Isaac Newton', 'Albert Einstein', 'Nikola Tesla', 'Galileo'], 1),
  Soru('Which animal is the largest mammal on Earth?', ['African Elephant', 'Blue Whale', 'Giraffe', 'Hippopotamus'], 1),
  Soru('How many squares are on a standard chessboard?', ['32', '48', '64', '81'], 2),
  Soru('What is the longest river in the world?', ['Amazon', 'Nile', 'Yangtze', 'Mississippi'], 1),
  Soru('Who wrote "Romeo and Juliet"?', ['Charles Dickens', 'William Shakespeare', 'Mark Twain', 'Jane Austen'], 1),
  Soru('Which gas do plants absorb from the atmosphere?', ['Oxygen', 'Nitrogen', 'Carbon Dioxide', 
         'Hydrogen'], 2),
  Soru('Who was the first President of the United States?', ['Abraham Lincoln', 'George Washington', 'Thomas Jefferson', 'John Adams'], 1),
  Soru('What is the capital city of France?', ['Lyon', 'Marseille', 'Paris', 'Nice'], 2),
  Soru('Which organ pumps blood throughout the human body?', ['Lungs', 'Liver', 'Heart', 'Kidney'], 2),
  Soru('In which country are the Great Pyramids of Giza located?', ['Sudan', 'Egypt', 'Jordan', 'Iraq'], 1),
  Soru('How many players are on a soccer team on the field?', ['9', '10', '11', '12'], 2),
  Soru('What is the smallest prime number?', ['0', '1', '2', '3'], 2),
  Soru('Which planet is closest to the Sun?', ['Venus', 'Mars', 'Mercury', 'Earth'], 2),
  Soru('Who discovered penicillin?', ['Louis Pasteur', 'Alexander Fleming', 'Marie Curie', 'Isaac Newton'], 1),
  Soru('What is the currency of the United Kingdom?', ['Euro', 'Dollar', 'Pound Sterling', 'Franc'], 2),
  Soru('Which ocean lies between Europe and North America?', ['Pacific Ocean', 'Indian Ocean', 'Atlantic Ocean', 'Southern Ocean'], 2),
  Soru('Who wrote the novel "1984"?', ['Aldous Huxley', 'George Orwell', 'Ray Bradbury', 'Ernest Hemingway'], 1),
  Soru('What is the boiling point of water at sea level in Celsius?', ['90°C', '95°C', '100°C', '110°C'], 2),
  Soru('In which sport is the term "slam dunk" used?', ['Tennis', 'Basketball', 'Volleyball', 'Baseball'], 1),
  Soru('What is the capital city of Australia?', ['Sydney', 'Melbourne', 'Canberra', 'Perth'], 2),
  Soru('Which ancient civilization built Machu Picchu?', ['Maya', 'Aztec', 'Inca', 'Olmec'], 2),
  Soru('What is the hardest natural substance on Earth?', ['Gold', 'Iron', 'Diamond', 'Quartz'], 2),
  Soru('How many rings are on the Olympic flag?', ['4', '5', '6', '7'], 1),
  Soru('Who painted "The Starry Night"?', ['Claude Monet', 'Vincent van Gogh', 'Salvador Dali', 'Pablo Picasso'], 1),
  Soru('What is the largest desert in the world?', ['Sahara Desert', 'Gobi Desert', 'Antarctic Desert', 'Arabian Desert'], 2),
  Soru('In which year did the Titanic sink?', ['1905', '1912', '1918', '1923'], 1),
  Soru('Which element has the chemical symbol "Fe"?', ['Fluorine', 'Iron', 'Lead', 'Zinc'], 1),
  Soru('What is the capital city of Italy?', ['Milan', 'Venice', 'Rome', 'Naples'], 2),
  Soru('How many bones are in the adult human body?', ['186', '206', '226', '246'], 1),
  Soru('Which country won the first FIFA World Cup in 1930?', ['Brazil', 'Argentina', 'Uruguay', 'Italy'], 2),
  Soru('Who is the author of the "Harry Potter" book series?', ['J.R.R. Tolkien', 'J.K. Rowling', 'C.S. Lewis', 'Suzanne Collins'], 1),
  Soru('What is the largest country in the world by area?', ['Canada', 'China', 'United States', 'Russia'], 3),
  Soru('Which planet has the most prominent ring system?', ['Jupiter', 'Saturn', 'Uranus', 'Neptune'], 1),
  Soru('In which year did humans first land on the Moon?', ['1965', '1969', '1971', '1975'], 1),
  Soru('What is the capital city of Canada?', ['Toronto', 'Vancouver', 'Ottawa', 'Montreal'], 2),
  Soru('Which sense is associated with the olfactory nerve?', ['Sight', 'Hearing', 'Smell', 'Taste'], 2),
  Soru('What is the speed of light in a vacuum approximately?', ['150,000 km/s', '300,000 km/s', '450,000 km/s', '600,000 km/s'], 1),
  Soru('Which city is known as the Big Apple?', ['Los Angeles', 'Chicago', 'New York City', 'Miami'], 2),
  Soru('Who invented the telephone?', ['Thomas Edison', 'Alexander Graham Bell', 'Nikola Tesla', 'Guglielmo Marconi'], 1),
  Soru('What is the chemical symbol for Sodium?', ['So', 'Sd', 'Na', 'S'], 2),
  Soru('Which continent is the Sahara Desert located on?', ['Asia', 'South America', 'Africa', 'Australia'], 2),
  Soru('Who wrote "Pride and Prejudice"?', ['Emily Bronte', 'Jane Austen', 'Virginia Woolf', 'Mary Shelley'], 1),
  Soru('How many teeth does an adult human normally have?', ['28', '30', '32', '34'], 2),
  Soru('Which country gifted the Statue of Liberty to the USA?', ['United Kingdom', 'Spain', 'France', 'Germany'], 2),
  Soru('What is the largest island in the world?', ['Madagascar', 'Greenland', 'Borneo', 'New Guinea'], 1),
  Soru('In which sport do players compete for the Wimbledon trophy?', ['Golf', 'Tennis', 'Cricket', 'Badminton'], 1),
  Soru('What is the capital city of Brazil?', ['Rio de Janeiro', 'Sao Paulo', 'Brasilia', 'Salvador'], 2),
  Soru('Which vitamin is produced when human skin is exposed to sunlight?', ['Vitamin A', 'Vitamin B12', 'Vitamin C', 'Vitamin D'], 3),
  Soru('Who painted "The Last Supper"?', ['Raphael', 'Michelangelo', 'Leonardo da Vinci', 'Donatello'], 2),
  Soru('Which planet is the largest in our Solar System?', ['Saturn', 'Jupiter', 'Uranus', 'Neptune'], 1),
  Soru('What is the study of earthquakes called?', ['Meteorology', 'Seismology', 'Geology', 'Volcanology'], 1),
  Soru('Which country has the largest population in the world?', ['United States', 'Indonesia', 'India', 'Russia'], 2),
  Soru('How many strings does a standard violin have?', ['4', '5', '6', '7'], 0),
  Soru('What is the capital city of Germany?', ['Munich', 'Frankfurt', 'Berlin', 'Hamburg'], 2),
  Soru('Which blood type is known as the universal donor?', ['A+', 'B-', 'AB+', 'O-'], 3),
  Soru('In which year did the Berlin Wall fall?', ['1985', '1987', '1989', '1991'], 2),
  Soru('What is the main gas found in the air we breathe?', ['Oxygen', 'Nitrogen', 'Carbon Dioxide', 'Argon'], 1),
  Soru('Who wrote "The Odyssey"?', ['Sophocles', 'Homer', 'Plato', 'Aristotle'], 1),
  Soru('Which country is famous for inventing pizza?', ['France', 'Spain', 'Italy', 'Greece'], 2),
  Soru('How many minutes are in a full day?', ['1,240', '1,440', '1,640', '1,840'], 1),
  Soru('Which metal is liquid at room temperature?', ['Lead', 'Mercury', 'Tin', 'Zinc'], 1),
  Soru('What is the tallest animal in the world?', ['Elephant', 'Giraffe', 'Camel', 'Ostrich'], 1),
  Soru('In which city were the 2016 Summer Olympics held?', ['London', 'Tokyo', 'Rio de Janeiro', 'Beijing'], 2),
  Soru('What is the capital city of Spain?', ['Barcelona', 'Madrid', 'Seville', 'Valencia'], 1),
  Soru('Which scientist proposed the three laws of motion?', ['Albert Einstein', 'Isaac Newton', 'Galileo Galilei', 'Stephen Hawking'], 1),
  Soru('What is the deepest oceanic trench on Earth?', ['Java Trench', 'Puerto Rico Trench', 'Mariana Trench', 'Tonga Trench'], 2),
  Soru('Which organ in the human body produces insulin?', ['Liver', 'Pancreas', 'Stomach', 'Spleen'], 1),
  Soru('What is the capital city of Russia?', ['Saint Petersburg', 'Moscow', 'Kazan', 'Sochi'], 1),
  Soru('Who wrote "The Great Gatsby"?', ['Ernest Hemingway', 'F. Scott Fitzgerald', 'John Steinbeck', 'William Faulkner'], 1),
  Soru('Which planet is known for its bright blue color due to methane?', ['Mercury', 'Venus', 'Neptune', 'Mars'], 2),
  Soru('In which country did the Olympic Games originate?', ['Italy', 'Greece', 'Egypt', 'Turkey'], 1),
  Soru('What is the chemical formula for table salt?', ['KCl', 'NaCl', 'CaCO3', 'H2SO4'], 1),
  Soru('Which famous ship sank on its maiden voyage in 1912?', ['Lusitania', 'Britannic', 'Titanic', 'Olympic'], 2),
  Soru('What is the smallest country in the world by area?', ['Monaco', 'San Marino', 'Vatican City', 'Liechtenstein'], 2),
  Soru('Who painted "Guernica"?', ['Salvador Dali', 'Pablo Picasso', 'Joan Miro', 'Henri Matisse'], 1),
  Soru('How many hearts does an octopus have?', ['1', '2', '3', '4'], 2),
  Soru('What is the capital city of Egypt?', ['Alexandria', 'Giza', 'Cairo', 'Luxor'], 2),
  Soru('Which sport is played at Augusta National Golf Club?', ['Tennis', 'Golf', 'Polo', 'Cricket'], 1),
  Soru('What is the freezing point of water in Fahrenheit?', ['0°F', '16°F', '32°F', '64°F'], 2),
  Soru('Who was the first woman to win a Nobel Prize?', ['Rosalind Franklin', 'Marie Curie', 'Ada Lovelace', 'Jane Goodall'], 1),
  Soru('Which mountain range separates Europe and Asia?', ['Alps', 'Urals', 'Andes', 'Rockies'], 1),
  Soru('What is the capital city of South Korea?', ['Busan', 'Incheon', 'Seoul', 'Daegu'], 2),
  Soru('Which instrument has 88 keys?', ['Organ', 'Accordion', 'Piano', 'Harpsichord'], 2),
  Soru('In which year did World War I begin?', ['1912', '1914', '1916', '1918'], 1),
  Soru('What is the largest internal organ in the human body?', ['Heart', 'Lungs', 'Liver', 'Brain'], 2),
  Soru('Which country is known as the Land of the Rising Sun?', ['China', 'Thailand', 'Japan', 'Vietnam'], 2),
  Soru('Who wrote "Don Quixote"?', ['Miguel de Cervantes', 'Gabriel Garcia Marquez', 'Pablo Neruda', 'Jorge Luis Borges'], 0),
  Soru('What is the speed of sound in air approximately?', ['143 m/s', '243 m/s', '343 m/s', '443 m/s'], 2),
  Soru('Which sport uses a shuttlecock?', ['Table Tennis', 'Squash', 'Badminton', 'Racquetball'], 2),
  Soru('What is the capital city of Argentina?', ['Santiago', 'Lima', 'Buenos Aires', 'Montevideo'], 2),
  Soru('Which part of the plant conducts photosynthesis?', ['Root', 'Stem', 'Leaf', 'Flower'], 2),
    Soru('What is the chemical symbol for gold?', ['Ag', 'Au', 'Fe', 'Pb'], 1),
    Soru('Who painted the Mona Lisa?', ['Vincent van Gogh', 'Pablo Picasso', 'Leonardo da Vinci', 'Michelangelo'], 2),
    Soru('What is the tallest mountain in the world?', ['K2', 'Mount Kilimanjaro', 'Mount Everest', 'Mont Blanc'], 2),
    Soru('Which ocean is the largest on Earth?', ['Atlantic Ocean', 'Indian Ocean', 'Arctic Ocean', 'Pacific Ocean'], 3),
    Soru('How many continents are there on Earth?', ['5', '6', '7', '8'], 2),
    Soru('What is the capital city of Australia?', ['Sydney', 'Melbourne', 'Canberra', 'Perth'], 2),
    Soru('What is the hardest natural substance on Earth?', ['Gold', 'Iron', 'Diamond', 'Quartz'], 2),
    Soru('Which country gifted the Statue of Liberty to the USA?', ['United Kingdom', 'Spain', 'France', 'Germany'], 2),
    Soru('Which element has the atomic number 1?', ['Helium', 'Oxygen', 'Hydrogen', 'Carbon'], 2),
    Soru('What is the currency of Japan?', ['Yuan', 'Won', 'Yen', 'Baht'], 2),
    Soru('Who developed the theory of relativity?', ['Isaac Newton', 'Nikola Tesla', 'Albert Einstein', 'Galileo Galilei'], 2),
    Soru('Which river is the longest in the world?', ['Amazon', 'Nile', 'Yangtze', 'Mississippi'], 1),
    Soru('What is the main ingredient in guacamole?', ['Tomato', 'Avocado', 'Cucumber', 'Peas'], 1),
    Soru('Which planet is known as the Red Planet?', ['Jupiter', 'Saturn', 'Mars', 'Venus'], 2),
    Soru('Which animal is the tallest living terrestrial animal?', ['Elephant', 'Giraffe', 'Camel', 'Ostrich'], 1),
    Soru('What is the capital city of Spain?', ['Barcelona', 'Seville', 'Madrid', 'Valencia'], 2),
    Soru('Which artist cut off part of his own ear?', ['Pablo Picasso', 'Claude Monet', 'Vincent van Gogh', 'Salvador Dali'], 2),
    Soru('How many colors are there in a rainbow?', ['5', '6', '7', '8'], 2),
    Soru('Which country is home to the kangaroo?', ['New Zealand', 'South Africa', 'Australia', 'Brazil'], 2),
    Soru('What is the boiling point of water at sea level?', ['90°C', '100°C', '110°C', '120°C'], 1),
    Soru('Who is known as the Father of Computers?', ['Alan Turing', 'Charles Babbage', 'Bill Gates', 'Steve Jobs'], 1),
    Soru('Which metal is liquid at room temperature?', ['Lead', 'Mercury', 'Zinc', 'Aluminum'], 1),
    Soru('What is the capital city of Turkey?', ['Istanbul', 'Izmir', 'Ankara', 'Antalya'], 2),
    Soru('How many sides does a hexagon have?', ['5', '6', '7', '8'], 1),
    Soru('Which bird is a universal symbol of peace?', ['Eagle', 'Swan', 'Dove', 'Owl'], 2),
    Soru('What is the largest mammal in the world?', ['African Elephant', 'Blue Whale', 'Giraffe', 'Hippopotamus'], 1),
    Soru('In which country is Mount Fuji located?', ['China', 'South Korea', 'Japan', 'Thailand'], 2),
    Soru('Who wrote "Hamlet"?', ['Charles Dickens', 'William Shakespeare', 'Leo Tolstoy', 'Mark Twain'], 1),
    Soru('What is the hardest bone in the human body?', ['Skull', 'Rib', 'Femur', 'Spine'], 2),
    Soru('Which gas makes up most of the Sun?', ['Oxygen', 'Nitrogen', 'Hydrogen', 'Carbon Dioxide'], 2),

    Soru('Which planet has the most moons in our Solar System?', ['Jupiter', 'Saturn', 'Uranus', 'Neptune'], 1),
    Soru('What is the capital city of Greece?', ['Thessaloniki', 'Athens', 'Patras', 'Sparta'], 1),
    Soru('Who invented the telephone?', ['Thomas Edison', 'Nikola Tesla', 'Alexander Graham Bell', 'Guglielmo Marconi'], 2),
    Soru('What is the largest island in the world?', ['Madagascar', 'Borneo', 'Greenland', 'New Guinea'], 2),
    Soru('Which organ in the human body produces insulin?', ['Liver', 'Pancreas', 'Kidney', 'Stomach'], 1),
    Soru('In which sport would you perform a slam dunk?', ['Volleyball', 'Tennis', 'Basketball', 'Handball'], 2),
    Soru('What is the chemical symbol for silver?', ['Au', 'Ag', 'Si', 'Sr'], 1),
    Soru('Which country is famous for inventing sushi?', ['China', 'South Korea', 'Japan', 'Thailand'], 2),
    Soru('How many teeth does an adult human normally have?', ['28', '30', '32', '36'], 2),
    Soru('What is the capital city of Russia?', ['Saint Petersburg', 'Moscow', 'Kazan', 'Novosibirsk'], 1),
    Soru('Which famous scientist developed the laws of motion?', ['Albert Einstein', 'Isaac Newton', 'Galileo Galilei', 'Stephen Hawking'], 1),
    Soru('What is the smallest bone in the human body located?', ['Nose', 'Finger', 'Ear', 'Toe'], 2),
    Soru('Which continent is the Sahara Desert located on?', ['Asia', 'South America', 'Africa', 'Australia'], 2),
    Soru('What is the currency of Switzerland?', ['Euro', 'Swiss Franc', 'Krona', 'Pound'], 1),
    Soru('Who painted "The Starry Night"?', ['Claude Monet', 'Pablo Picasso', 'Vincent van Gogh', 'Edvard Munch'], 2),
    Soru('Which animal is the fastest land animal?', ['Lion', 'Cheetah', 'Gazelle', 'Horse'], 1),
    Soru('What is the capital city of India?', ['Mumbai', 'Kolkata', 'New Delhi', 'Bangalore'], 2),
    Soru('How many minutes are in a full day?', ['1240', '1340', '1440', '1540'], 2),
    Soru('Which vitamin is abundant in citrus fruits like oranges?', ['Vitamin A', 'Vitamin B12', 'Vitamin C', 'Vitamin K'], 2),
    Soru('In which city is the Eiffel Tower located?', ['London', 'Berlin', 'Paris', 'Madrid'], 2),
    Soru('What is the hardest part of the human body?', ['Femur', 'Tooth enamel', 'Skull', 'Kneecap'], 1),
    Soru('Which ocean lies between Europe and North America?', ['Pacific Ocean', 'Indian Ocean', 'Atlantic Ocean', 'Southern Ocean'], 2),
    Soru('Who wrote "1984"?', ['Aldous Huxley', 'George Orwell', 'Ray Bradbury', 'Ernest Hemingway'], 1),
    Soru('What is the capital city of China?', ['Shanghai', 'Beijing', 'Hong Kong', 'Shenzhen'], 1),
    Soru('How many strings does a standard guitar have?', ['4', '5', '6', '7'], 2),
    Soru('Which gas is essential for human respiration?', ['Nitrogen', 'Carbon Dioxide', 'Oxygen', 'Helium'], 2),
    Soru('What is the largest coral reef system in the world?', ['Red Sea Coral Reef', 'Great Barrier Reef', 'Belize Barrier Reef', 'New Caledonia Barrier Reef'], 1),
    Soru('Which country won the FIFA World Cup in 2022?', ['France', 'Brazil', 'Argentina', 'Germany'], 2),
    Soru('What is the chemical formula for water?', ['CO2', 'H2O', 'O2', 'NaCl'], 1),
    Soru('Who was the first person to walk on the Moon?', ['Buzz Aldrin', 'Yuri Gagarin', 'Neil Armstrong', 'Michael Collins'], 2),
    Soru('What is the capital city of Mexico?', ['Guadalajara', 'Cancun', 'Mexico City', 'Monterrey'], 2),
    Soru('Which bird cannot fly and lives in Antarctica?', ['Ostrich', 'Penguin', 'Flamingo', 'Pelican'], 1),
    Soru('How many degrees are in a right angle?', ['45', '90', '180', '360'], 1),
    Soru('Which element is needed for healthy bones and teeth?', ['Iron', 'Calcium', 'Potassium', 'Sodium'], 1),
    Soru('What is the capital city of Thailand?', ['Phuket', 'Chiang Mai', 'Bangkok', 'Pattaya'], 2),
    Soru('Which planet is famous for its Great Red Spot?', ['Mars', 'Saturn', 'Jupiter', 'Neptune'], 2),
    Soru('What is the capital city of Brazil?', ['Rio de Janeiro', 'Sao Paulo', 'Brasilia', 'Salvador'], 2),
    Soru('Who wrote "Pride and Prejudice"?', ['Emily Bronte', 'Jane Austen', 'Charles Dickens', 'Virginia Woolf'], 1),
    Soru('How many players are on a standard basketball team on the court?', ['4', '5', '6', '7'], 1),
    Soru('What is the chemical symbol for iron?', ['Ir', 'Fe', 'In', 'I'], 1),
    Soru('Which country is known as the Land of Fire and Ice?', ['Norway', 'Greenland', 'Iceland', 'Finland'], 2),
    Soru('What is the largest organ on the outside of the human body?', ['Liver', 'Skin', 'Lungs', 'Brain'], 1),
    Soru('In which city would you find the Statue of Liberty?', ['Washington D.C.', 'Boston', 'New York City', 'Chicago'], 2),
    Soru('Which instrument is used to measure atmospheric pressure?', ['Thermometer', 'Barometer', 'Hygrometer', 'Anemometer'], 1),
    Soru('What is the capital city of Egypt?', ['Alexandria', 'Giza', 'Cairo', 'Aswan'], 2),
    Soru('How many zeros are in one billion?', ['6', '9', '12', '15'], 1),
    Soru('Which famous ship sank in 1912 after hitting an iceberg?', ['Britannic', 'Olympic', 'Titanic', 'Queen Mary'], 2),
    Soru('What is the main language spoken in Brazil?', ['Spanish', 'Portuguese', 'French', 'English'], 1),
    Soru('Which animal is known to have the longest lifespan among land mammals?', ['Elephant', 'Giraffe', 'Rhinoceros', 'Hippopotamus'], 0),
    Soru('What is the capital city of Portugal?', ['Porto', 'Faro', 'Lisbon', 'Braga'], 2),
    Soru('Who discovered gravity after seeing a falling apple?', ['Galileo Galilei', 'Isaac Newton', 'Albert Einstein', 'Johannes Kepler'], 1),
    Soru('Which continent has the most countries?', ['Asia', 'Europe', 'Africa', 'South America'], 2),
    Soru('What is the currency of South Korea?', ['Yen', 'Yuan', 'Won', 'Ringgit'], 2),
    Soru('How many squares are on a standard chessboard?', ['32', '48', '64', '81'], 2),
    Soru('Which fruit is known as the king of fruits in Southeast Asia?', ['Mango', 'Durian', 'Papaya', 'Pineapple'], 1),
    Soru('What is the capital city of Argentina?', ['Cordoba', 'Rosario', 'Buenos Aires', 'Mendoza'], 2),
    Soru('Which element is represented by the symbol "O" on the periodic table?', ['Osmium', 'Oxygen', 'Gold', 'Oganesson'], 1),
    Soru('Who painted "The Last Supper"?', ['Michelangelo', 'Raphael', 'Leonardo da Vinci', 'Donatello'], 2),
    Soru('In which sport is the Wimbledon tournament played?', ['Golf', 'Cricket', 'Tennis', 'Badminton'], 2),
    Soru('What is the smallest planet in our Solar System?', ['Mars', 'Venus', 'Mercury', 'Pluto'], 2),
    Soru('Which country gifted the Eiffel Tower to the world during the 1889 World Fair?', ['Italy', 'Germany', 'France', 'Belgium'], 2),
    Soru('How many chambers does the human heart have?', ['2', '3', '4', '5'], 2),
    Soru('What is the capital city of Sweden?', ['Oslo', 'Helsinki', 'Stockholm', 'Copenhagen'], 2),
    Soru('Which animal is the largest member of the cat family?', ['Lion', 'Jaguar', 'Tiger', 'Leopard'], 2),
    Soru('What is the process by which plants make their own food using sunlight?', ['Respiration', 'Photosynthesis', 'Fermentation', 'Transpiration'], 1),
    Soru('Which sea is the saltiest natural body of water in the world?', ['Red Sea', 'Black Sea', 'Dead Sea', 'Caspian Sea'], 2),
    Soru('Who wrote "The Adventures of Tom Sawyer"?', ['Ernest Hemingway', 'Mark Twain', 'F. Scott Fitzgerald', 'John Steinbeck'], 1),
    Soru('What is the capital city of Norway?', ['Bergen', 'Oslo', 'Trondheim', 'Stavanger'], 1),
    Soru('How many planets in our Solar System have rings?', ['1', '2', '3', '4'], 3),
    Soru('Which blood vessels carry blood away from the heart?', ['Veins', 'Arteries', 'Capillaries', 'Nerves'], 1),


];

// --- YEREL SESLİ OKUMA YÖNETİCİSİ ---
class SesliOkuma {
  static const MethodChannel _kanal = MethodChannel('yerel_sesli_okuma');
  static bool aktif = true;

  static Future<void> oku(String metin) async {
    if (!aktif) return;
    try {
      await _kanal.invokeMethod('oku', {'metin': metin, 'dil': DilYoneticisi.dil});
    } catch (_) {}
  }

  static Future<void> durdur() async {
    try {
      await _kanal.invokeMethod('durdur');
    } catch (_) {}
  }
}
// --- DİLE VE KATEGORİYE GÖRE SORU SEÇİCİ ---
List<Soru> kategoriyeGoreSorular(String kategoriKey) {
  final liste = DilYoneticisi.trMi ? tumSorular : engSorular;
  return List<Soru>.from(liste);
}

// --- DİL SEÇENEKLİ OYUNCU GİRİŞ EKRANI ---
class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key});

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final TextEditingController _adController = TextEditingController();
  final TextEditingController _sosyalController = TextEditingController();

  void _hesapIleGir() {
    final ad = _adController.text.trim();
    if (ad.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(DilYoneticisi.t(
            'Lütfen bir kullanıcı adı girin veya Misafir olarak devam edin.',
            'Please enter a username or continue as Guest.',
          )),
        ),
      );
      return;
    }
    var sosyal = _sosyalController.text.trim();
    if (sosyal.isNotEmpty && !sosyal.startsWith('@')) {
      sosyal = '@$sosyal';
    }
    OyuncuOturumu.girisYap(ad: ad, sosyal: sosyal, misafir: false);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AnaMenuEkrani()),
    );
  }

  void _misafirGir() {
    final rastgeleNo = Random().nextInt(900) + 100;
    final prefix = DilYoneticisi.t('Misafir', 'Guest');
    OyuncuOturumu.girisYap(ad: '$prefix#$rastgeleNo', misafir: true);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AnaMenuEkrani()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ActionChip(
              avatar: const Icon(Icons.language, size: 18),
              label: Text(DilYoneticisi.trMi ? '🇹🇷 TR' : '🇬🇧 EN'),
              onPressed: () {
                setState(() {
                  DilYoneticisi.dil = DilYoneticisi.trMi ? 'en' : 'tr';
                });
              },
            ),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.account_circle, size: 85, color: Colors.amber),
              const SizedBox(height: 16),
              Text(
                DilYoneticisi.t('Oyuncu Girişi', 'Player Login'),
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                DilYoneticisi.t(
                  'Liderlik tablosunda görünmek için profilini oluştur.',
                  'Create your profile to appear on the leaderboard.',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 28),
              TextField(
                controller: _adController,
                decoration: InputDecoration(
                  labelText: DilYoneticisi.t('Kullanıcı Adınız (Zorunlu)', 'Username (Required)'),
                  prefixIcon: const Icon(Icons.person),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _sosyalController,
                decoration: InputDecoration(
                  labelText: DilYoneticisi.t(
                    'Instagram / Sosyal Medya (@kullanici - İsteğe Bağlı)',
                    'Instagram / Social Handle (@user - Optional)',
                  ),
                  prefixIcon: const Icon(Icons.alternate_email),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _hesapIleGir,
                  icon: const Icon(Icons.login),
                  label: Text(
                    DilYoneticisi.t('PROFİL İLE GİRİŞ YAP', 'LOGIN WITH PROFILE'),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _misafirGir,
                  icon: const Icon(Icons.person_outline),
                  label: Text(DilYoneticisi.t('MİSAFİR OLARAK DEVAM ET', 'CONTINUE AS GUEST')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- KATEGORİ VE DİL SEÇİMLİ ANA MENÜ ---
class AnaMenuEkrani extends StatefulWidget {
  const AnaMenuEkrani({super.key});

  @override
  State<AnaMenuEkrani> createState() => _AnaMenuEkraniState();
}

class _AnaMenuEkraniState extends State<AnaMenuEkrani> {
  String _secilenKategori = 'all';

  @override
  Widget build(BuildContext context) {
    final kategoriler = <String, String>{
      'all': DilYoneticisi.t('Tümü (Karışık)', 'All (Mixed)'),
      'history': DilYoneticisi.t('Tarih', 'History'),
      'geography': DilYoneticisi.t('Coğrafya', 'Geography'),
      'science': DilYoneticisi.t('Bilim', 'Science'),
      'literature': DilYoneticisi.t('Edebiyat & Sanat', 'Literature & Art'),
      'sports': DilYoneticisi.t('Spor', 'Sports'),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(DilYoneticisi.t('Genel Kültür Yarışması', 'General Knowledge Quiz')),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'TR / EN',
            icon: Text(
              DilYoneticisi.trMi ? 'TR' : 'EN',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber),
            ),
            onPressed: () {
              setState(() {
                DilYoneticisi.dil = DilYoneticisi.trMi ? 'en' : 'tr';
              });
            },
          ),
          IconButton(
            tooltip: DilYoneticisi.t('Çıkış Yap', 'Logout'),
            icon: const Icon(Icons.logout),
            onPressed: () {
              OyuncuOturumu.cikisYap();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const GirisEkrani()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
                        Card(
              color: Colors.deepPurple.withOpacity(0.35),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.amber,
                  child: Text(
                    OyuncuOturumu.kullaniciAdi[0].toUpperCase(),
                    style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                  ),
                ),
                title: Row(
                  children: [
                    Flexible(
                      child: Text(
                        OyuncuOturumu.kullaniciAdi,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.amber),
                      ),
                      child: Text(
                        '${DilYoneticisi.t('Sv.', 'Lv.')} ${OyuncuOturumu.seviye}',
                        style: const TextStyle(fontSize: 12, color: Colors.amber, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                subtitle: Text(
                  '${OyuncuOturumu.rutbeGetir(DilYoneticisi.trMi)}'
                  '${OyuncuOturumu.sosyalMedya.isNotEmpty ? ' • ${OyuncuOturumu.sosyalMedya}' : ''}',
                ),
                trailing: Chip(label: Text('⭐ ${OyuncuOturumu.toplamPuan}')),
              ),
            ),

            const SizedBox(height: 18),
            const Icon(Icons.emoji_events, size: 65, color: Colors.amber),
            const SizedBox(height: 10),
            Text(
              DilYoneticisi.t('Kategori Seç ve Yarış!', 'Choose Category & Play!'),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: kategoriler.entries.map((entry) {
                final secili = _secilenKategori == entry.key;
                return ChoiceChip(
                  label: Text(entry.value),
                  selected: secili,
                  selectedColor: Colors.amber,
                  labelStyle: TextStyle(
                    color: secili ? Colors.black : Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (_) {
                    setState(() => _secilenKategori = entry.key);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => YarismaEkrani(kategoriKey: _secilenKategori),
                    ),
                  );
                  if (mounted) setState(() {});
                },
                icon: const Icon(Icons.play_arrow),
                label: Text(
                  DilYoneticisi.t('YARIŞMAYA BAŞLA', 'START QUIZ'),
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LiderlikEkrani()),
                  );
                },
                icon: const Icon(Icons.leaderboard),
                label: Text(
                  DilYoneticisi.t('LİDERLİK TABLOSU', 'LEADERBOARD'),
                  style: const TextStyle(fontSize: 17),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- YARIŞMA EKRANI (SESLİ OKUMA + KATEGORİ + DİL + SÜRE + JOKERLER) ---
class YarismaEkrani extends StatefulWidget {
  final String kategoriKey;
  const YarismaEkrani({super.key, this.kategoriKey = 'all'});

  @override
  State<YarismaEkrani> createState() => _YarismaEkraniState();
}

class _YarismaEkraniState extends State<YarismaEkrani> {
  late List<Soru> _oyunSorulari;
  late Soru _yedekSoru;
  int _mevcutIndex = 0;
  int _puan = 0;
  int _can = 3;
  int? _secilenIndex;
  bool _cevaplandi = false;

  int _kalanSaniye = 15;
  Timer? _sayac;
  bool _yariYariyaKullanildi = false;
  bool _soruDegistirKullanildi = false;
  List<int> _elenenSecenekler = [];

  @override
  void initState() {
    super.initState();
    final havuz = kategoriyeGoreSorular(widget.kategoriKey)..shuffle(Random());
    _oyunSorulari = havuz.take(10).toList();
    _yedekSoru = havuz.length > 10 ? havuz[10] : havuz.first;
    _sayaciBaslat();
    _soruyuSesliOku();
  }

  @override
  void dispose() {
    _sayac?.cancel();
    SesliOkuma.durdur();
    super.dispose();
  }

  void _soruyuSesliOku() {
    final s = _oyunSorulari[_mevcutIndex];
    final metin = '${s.soru} ... A: ${s.secenekler[0]}, B: ${s.secenekler[1]}, C: ${s.secenekler[2]}, D: ${s.secenekler[3]}';
    SesliOkuma.oku(metin);
  }

  void _sayaciBaslat() {
    _sayac?.cancel();
    setState(() => _kalanSaniye = 15);
    _sayac = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_kalanSaniye > 1) {
        setState(() => _kalanSaniye--);
      } else {
        timer.cancel();
        _sureDoldu();
      }
    });
  }

  void _sureDoldu() {
    if (_cevaplandi) return;
    SesliOkuma.durdur();
    setState(() {
      _cevaplandi = true;
      _can -= 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(DilYoneticisi.t('Süre doldu! 1 can kaybettin.', 'Time is up! You lost 1 life.')),
        duration: const Duration(milliseconds: 900),
      ),
    );
    _sonrakiAdimaGec();
  }

  void _cevapVer(int index) {
    if (_cevaplandi || _elenenSecenekler.contains(index)) return;
    _sayac?.cancel();
    SesliOkuma.durdur();

    setState(() {
      _secilenIndex = index;
      _cevaplandi = true;
      if (index == _oyunSorulari[_mevcutIndex].dogruIndex) {
        _puan += 10;
      } else {
        _can -= 1;
      }
    });

    _sonrakiAdimaGec();
  }

    bool _odulluVideoKullanildi = false;

  void _sonrakiAdimaGec() {
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      if (_can <= 0 && !_odulluVideoKullanildi) {
        _odulluVideoTeklifEt();
      } else if (_can <= 0 || _mevcutIndex + 1 >= _oyunSorulari.length) {
        OyuncuOturumu.toplamPuan += _puan;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => SonucEkrani(puan: _puan)),
        );
      } else {
        _siradakiSoruyaGec();
      }
    });
  }

  void _siradakiSoruyaGec() {
    setState(() {
      _mevcutIndex++;
      _secilenIndex = null;
      _cevaplandi = false;
      _elenenSecenekler = [];
    });
    _sayaciBaslat();
    _soruyuSesliOku();
  }

  void _odulluVideoTeklifEt() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(DilYoneticisi.t('❤️ Canların Bitti!', '❤️ Out of Lives!')),
        content: Text(
          DilYoneticisi.t(
            'Kısa bir ödüllü video izleyerek +1 ekstra can kazanıp yarışmaya devam etmek ister misin?',
            'Watch a short rewarded video to earn +1 extra life and continue?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              OyuncuOturumu.toplamPuan += _puan;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => SonucEkrani(puan: _puan)),
              );
            },
            child: Text(DilYoneticisi.t('Oyunu Bitir', 'End Game')),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              _odulluVideoOynat();
            },
            icon: const Icon(Icons.ondemand_video),
            label: Text(DilYoneticisi.t('Video İzle (+1 Can)', 'Watch Video (+1 Life)')),
          ),
        ],
      ),
    );
  }

  void _odulluVideoOynat() {
    int videoSaniye = 5;
    Timer? videoTimer;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          videoTimer ??= Timer.periodic(const Duration(seconds: 1), (t) {
            if (videoSaniye > 1) {
              setDialogState(() => videoSaniye--);
            } else {
              t.cancel();
              Navigator.pop(ctx);
              setState(() {
                _odulluVideoKullanildi = true;
                _can = 1;
              });
              if (_mevcutIndex + 1 >= _oyunSorulari.length) {
                OyuncuOturumu.toplamPuan += _puan;
                Navigator.pushReplacement(
                  this.context,
                  MaterialPageRoute(builder: (_) => SonucEkrani(puan: _puan)),
                );
              } else {
                _siradakiSoruyaGec();
              }
            }
          });
          return AlertDialog(
            title: Text(DilYoneticisi.t('🎬 Ödüllü Video Oynatılıyor', '🎬 Playing Rewarded Video')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: Colors.amber),
                const SizedBox(height: 16),
                Text(
                  DilYoneticisi.t(
                    'Ödülünüze kalan süre: $videoSaniye sn',
                    'Reward in: $videoSaniye sec',
                  ),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _yariYariyaKullan() {
    if (_yariYariyaKullanildi || _cevaplandi) return;
    final dogru = _oyunSorulari[_mevcutIndex].dogruIndex;
    final yanlislar = [0, 1, 2, 3]..remove(dogru)..shuffle(Random());
    setState(() {
      _yariYariyaKullanildi = true;
      _elenenSecenekler = yanlislar.take(2).toList();
    });
  }

  void _soruDegistirKullan() {
    if (_soruDegistirKullanildi || _cevaplandi) return;
    setState(() {
      _soruDegistirKullanildi = true;
      _oyunSorulari[_mevcutIndex] = _yedekSoru;
      _elenenSecenekler = [];
      _secilenIndex = null;
    });
    _sayaciBaslat();
    _soruyuSesliOku();
  }

  @override
  Widget build(BuildContext context) {
    final soru = _oyunSorulari[_mevcutIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('${DilYoneticisi.t('Soru', 'Question')} ${_mevcutIndex + 1}/10'),
        actions: [
          IconButton(
            tooltip: DilYoneticisi.t('Sesli Okuma Aç/Kapat', 'Toggle Voice'),
            icon: Icon(
              SesliOkuma.aktif ? Icons.volume_up : Icons.volume_off,
              color: SesliOkuma.aktif ? Colors.amber : Colors.white54,
            ),
            onPressed: () {
              setState(() {
                SesliOkuma.aktif = !SesliOkuma.aktif;
              });
              if (SesliOkuma.aktif) {
                _soruyuSesliOku();
              } else {
                SesliOkuma.durdur();
              }
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text('❤️ $_can  |  ⭐ $_puan', style: const TextStyle(fontSize: 15)),
            ),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.timer,
                  color: _kalanSaniye <= 5 ? Colors.redAccent : Colors.amber,
                ),
                const SizedBox(width: 8),
                Text(
                  '$_kalanSaniye ${DilYoneticisi.t('sn', 'sec')}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: _kalanSaniye <= 5 ? Colors.redAccent : Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: LinearProgressIndicator(
                    value: _kalanSaniye / 15,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                    color: _kalanSaniye <= 5 ? Colors.redAccent : Colors.amber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _yariYariyaKullanildi ? null : _yariYariyaKullan,
                    icon: const Icon(Icons.filter_2, size: 18),
                    label: Text(
                      _yariYariyaKullanildi
                          ? DilYoneticisi.t('%50 Kullanıldı', '50/50 Used')
                          : DilYoneticisi.t('%50 Yarı Yarıya', '50/50 Split'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _soruDegistirKullanildi ? null : _soruDegistirKullan,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: Text(
                      _soruDegistirKullanildi
                          ? DilYoneticisi.t('Değiştirildi', 'Swapped')
                          : DilYoneticisi.t('Soru Değiştir', 'Swap Question'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  soru.soru,
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 18),
            ...List.generate(soru.secenekler.length, (i) {
              final elendi = _elenenSecenekler.contains(i);
              Color? butonRengi;
              if (_cevaplandi) {
                if (i == soru.dogruIndex) {
                  butonRengi = Colors.green;
                } else if (i == _secilenIndex) {
                  butonRengi = Colors.red;
                }
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: butonRengi,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  onPressed: elendi ? null : () => _cevapVer(i),
                  child: Text(
                    elendi ? '---' : soru.secenekler[i],
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
              bottomNavigationBar: const AltBannerReklam(),

    );
  }
}

// --- SONUÇ VE PROFİL SKOR KAYDETME EKRANI ---
class SonucEkrani extends StatefulWidget {
  final int puan;
  const SonucEkrani({super.key, required this.puan});

  @override
  State<SonucEkrani> createState() => _SonucEkraniState();
}

class _SonucEkraniState extends State<SonucEkrani> {
  bool _kaydediliyor = false;
  bool _kaydedildi = false;
  bool _ikiKatKullanildi = false;

  @override
  void initState() {
    super.initState();
    ReklamYoneticisi.oyunSonuGecisGoster();
  }

  final String _firebaseUrl =
    'https://genel-95d56-default-rtdb.' +
    'firebaseio' +
    '.com/skorlar.json';


  Future<void> _skoruKaydet() async {
    if (_kaydediliyor || _kaydedildi) return;

    setState(() => _kaydediliyor = true);
    try {
      final client = HttpClient();
      final request = await client.postUrl(Uri.parse(_firebaseUrl));
      request.headers.set('Content-Type', 'application/json; charset=UTF-8');
      request.add(utf8.encode(jsonEncode({
        'isim': OyuncuOturumu.kullaniciAdi,
        'sosyal': OyuncuOturumu.sosyalMedya,
        'puan': OyuncuOturumu.toplamPuan,
        'tarih': DateTime.now().toIso8601String(),
      })));
      await request.close();
      client.close();
      if (mounted) {
        setState(() {
          _kaydedildi = true;
          _kaydediliyor = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _kaydediliyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Oyun Bitti')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.stars, size: 80, color: Colors.amber),
            const SizedBox(height: 16),
            Text(
              'Bu Oyun Puanın: ${widget.puan}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Toplam Profil Puanın: ${OyuncuOturumu.toplamPuan}',
              style: const TextStyle(fontSize: 18, color: Colors.amber),
            ),
            const SizedBox(height: 16),
            Chip(
              avatar: const Icon(Icons.person, size: 18),
              label: Text(
                OyuncuOturumu.sosyalMedya.isNotEmpty
                    ? '${OyuncuOturumu.kullaniciAdi} (${OyuncuOturumu.sosyalMedya})'
                    : OyuncuOturumu.kullaniciAdi,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _kaydedildi ? null : _skoruKaydet,
                icon: const Icon(Icons.cloud_upload),
                label: Text(
                  _kaydedildi
                      ? 'LİDERLİK TABLOSUNA KAYDEDİLDİ ✓'
                      : (_kaydediliyor ? 'KAYDEDİLİYOR...' : 'SKORU LİDERLİK TABLOSUNA GÖNDER'),
                ),
              ),
            ),
            const SizedBox(height: 12),
                         if (!_ikiKatKullanildi && widget.puan > 0)
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                    ),
                    icon: const Icon(Icons.play_circle_fill),
                    label: Text('REKLAM İZLE: +${widget.puan} PUAN (2X)'),
                    onPressed: () {
                      ReklamYoneticisi.odulluReklamGoster(
                        odulKazanildi: () {
                          setState(() {
                            OyuncuOturumu.toplamPuan += widget.puan;
                            _ikiKatKullanildi = true;
                          });
                        },
                      );
                    },
                  ),
                ),
              const SizedBox(height: 12),

   
            TextButton(
              onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
              child: const Text('Ana Menüye Dön'),
            ),
          ],
        ),
      ),
    );
  }
}

// --- LİDERLİK TABLOSU EKRANI (SOSYAL MEDYA ETİKETLİ) ---
class LiderlikEkrani extends StatefulWidget {
  const LiderlikEkrani({super.key});

  @override
  State<LiderlikEkrani> createState() => _LiderlikEkraniState();
}

class _LiderlikEkraniState extends State<LiderlikEkrani> {
  final String _firebaseUrl =
    'https://genel-95d56-default-rtdb.' +
    'firebaseio' +
    '.com/skorlar.json';

  List<Map<String, dynamic>> _skorlar = [];
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _skorlariGetir();
  }

  Future<void> _skorlariGetir() async {
    try {
      final client = HttpClient();
      final request = await client.getUrl(Uri.parse(_firebaseUrl));
      final response = await request.close();
      if (response.statusCode == 200) {
        final body = await response.transform(utf8.decoder).join();
        if (body != 'null') {
          final Map<String, dynamic> data = jsonDecode(body);
          final liste = data.values.map((e) => Map<String, dynamic>.from(e)).toList();
          liste.sort((a, b) => (b['puan'] as int).compareTo(a['puan'] as int));
          if (mounted) {
            setState(() {
              _skorlar = liste.take(20).toList();
              _yukleniyor = false;
            });
          }
          client.close();
          return;
        }
      }
      client.close();
    } catch (_) {}
    if (mounted) setState(() => _yukleniyor = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Liderlik Tablosu')),
      body: _yukleniyor
          ? const Center(child: CircularProgressIndicator())
          : _skorlar.isEmpty
              ? const Center(child: Text('Henüz kayıtlı skor yok.'))
              : ListView.builder(
                  itemCount: _skorlar.length,
                  itemBuilder: (context, index) {
                    final item = _skorlar[index];
                    final sosyal = (item['sosyal'] ?? '').toString();
                    return ListTile(
                      leading: CircleAvatar(child: Text('${index + 1}')),
                      title: Text(item['isim'] ?? 'Oyuncu'),
                      subtitle: sosyal.isNotEmpty ? Text(sosyal, style: const TextStyle(color: Colors.amber)) : null,
                      trailing: Text(
                        '${item['puan']} Puan',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    );
                  },
                ),
    );
  }
}
