import 'package:flutter/material.dart';

class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nasil Oynanir?')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section(context, 'Genel Bakis',
              '4 oyunculu, 2 takimli bir kart oyunudur. '
              'Sen (Guney) ve ortagin (Kuzey) bir takim, Dogu ve Bati rakip takimi olusturur. '
              'Standart 52 kartlik destede her oyuncuya 13 kart dagitilir.'),
          const Divider(color: Colors.white24),
          _section(context, 'Ihale Asamasi',
              '- Dagiticidan sonraki oyuncu baslar.\n'
              '- Her oyuncu sirayla kac el alacagini soyler (min 5, max 13) veya Pas gecer.\n'
              '- Her ihale bir oncekinden yuksek olmalidir.\n'
              '- En yuksek ihaleci takimi koz (trump) tipini secer.\n'
              '- Herkes pas gecerse kartlar yeniden dagitilir.'),
          const Divider(color: Colors.white24),
          _section(context, 'Oyun Asamasi',
              '- Ihaleci lider olarak baslar.\n'
              '- Saat yonunde her oyuncu bir kart oynar.\n'
              '- Ilk oynanan tip takip edilmek ZORUNLUDUR.\n'
              '- Elinde o tip yoksa baska kart (veya koz) oynayabilir.\n'
              '- Koz kartlari diger tipleri yener.\n'
              '- Ayni tip icinde yuksek kart kazanir.\n'
              '- 13 tur oynanir.'),
          const Divider(color: Colors.white24),
          _section(context, 'Puanlama',
              '- Ihaleci takim hedefine ulasirsa: +hedef kadar puan\n'
              '- Ihaleci takim basarisiz olursa: -hedef kadar puan\n'
              '- Rakip takim: aldiklari el sayisi kadar puan\n'
              '- 100 puana ilk ulasan takim maci kazanir.'),
          const Divider(color: Colors.white24),
          _section(context, 'Ipuclari',
              '- Guclu bir elin varsa yuksek ihale yap.\n'
              '- As ve Papaz sayisina gore ihale kararini ver.\n'
              '- Ortargin kazanıyor ise en dusuk kartini oyna.\n'
              '- Kozunu dikkatli kullan, kritik anlarda sakla.\n'
              '- Rakibin kozunu cekmeye calis.'),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, String body) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              )),
          const SizedBox(height: 6),
          Text(body,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white70,
                height: 1.5,
              )),
        ],
      ),
    );
  }
}
