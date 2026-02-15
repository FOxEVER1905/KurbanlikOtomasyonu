import 'package:flutter/material.dart';
import 'package:kurbanlikotomasyonu/Classes/Kurbanlar.dart';
import 'package:kurbanlikotomasyonu/DialogClass/musteriDetay_dialog.dart';

import '../Classes/Musteriler.dart';
import '../Firebase/Service.dart';

class ListePage extends StatefulWidget {
  const ListePage({super.key});

  @override
  State<ListePage> createState() => _ListePageState();
}

class _ListePageState extends State<ListePage> {
  final FirebaseService _service = FirebaseService();
  final TextEditingController _searchController = TextEditingController();

  List<String> kurbaIDList = [];
  int kg_fiyat = 0;

  bool isLoading = false;
  bool hasMore = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadKgFiyat();
  }

  Future<void> _loadKgFiyat() async {
    int value = await _service.futureGetKgFiyat();
    setState(() {
      kg_fiyat = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    double genislik = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Müşteri Listesi"),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),

      body: Column(
        children: [
          // ARAMA ÇUBUĞU
          Padding(
            padding: EdgeInsets.all(genislik * 0.03),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Ara...",
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              // Kullanıcı bir şey yazınca anında listeyi filtreler
              onChanged: (value) async {
                if (value.isEmpty) {
                  setState(() {
                    kurbaIDList = [];
                  });
                  return;
                }
                var kurbanlar = await _service.getKurbanByNo(value);
                setState(() {
                  kurbaIDList = kurbanlar.map((e) => e.id).toList();
                });
              },
            ),
          ),

          // LİSTELEME
          Expanded(
            child: StreamBuilder<List<Musteri>>(
              stream: _service.getMusteriler(), // FIRESTORE'DAN GELİYOR
              builder: (context, snapshot) {
                // Veri bekleniyorsa loading animasyonu gösteriyor.
                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }

                // musteriList = Firestore’dan gelen tüm müşteriler
                var musteriList = snapshot.data!;
                // sadece aktif olan müşteriler gösteriliyor
                musteriList = musteriList.where((m) => m.isActive).toList();

                // ARAMA FİLTRESİ
                String arama = _searchController.text.toLowerCase().trim();

                if (arama.isNotEmpty) {
                  musteriList = musteriList.where((m) {
                    // ===== KALAN HESABI =====
                    int toplamOdeme = m.odemeler.fold(0, (a, b) => a + b);
                    int kalan = m.toplamFiyat - toplamOdeme;
                    if (kalan < 0) kalan = 0;

                    final fullName = "${m.isim} ${m.soyisim}".toLowerCase();
                    final tokens = arama.split(" ");
                    final isimSoyisimVar = tokens.every(
                      (t) => fullName.contains(t),
                    );
                    final aciklamaVar = m.aciklama.toLowerCase().contains(
                      arama,
                    );
                    final kurbanVar =
                        kurbaIDList.isNotEmpty &&
                        m.kurbanIDs.any((id) => kurbaIDList.contains(id));

                    // ===== ÖZEL: KALAN 0 ARAMA =====
                    final kalanSifirArama =
                        (arama == "0" ||
                            arama == "kalan 0" ||
                            arama == "ödendi" ||
                            arama == "borcu yok") &&
                        kalan == 0;

                    return isimSoyisimVar ||
                        aciklamaVar ||
                        kurbanVar ||
                        kalanSifirArama;
                  }).toList();
                }

                return ListView.builder(
                  itemCount: musteriList.length,
                  itemBuilder: (context, index) {
                    var m = musteriList[index];
                    int Kalan = 0;
                    for (var o in m.odemeler) {
                      Kalan += o;
                    }
                    Kalan = m.toplamFiyat - Kalan;
                    if (Kalan < 0) Kalan = 0;

                    return Padding(
                      padding: EdgeInsets.all(genislik * 0.025),
                      child: Material(
                        color: Colors.white,
                        elevation: 1,
                        borderRadius: BorderRadius.circular(15),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(15),
                          onTap: () => showDialog(
                            context: context,
                            builder: (_) => MusteriDetayDialog(musteri: m),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(genislik * 0.035),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // ===== ÜST BİLGİ =====
                                Row(
                                  children: [
                                    Icon(
                                      Icons.person,
                                      size: 40,
                                      color: Colors.brown.shade900,
                                    ),
                                    const SizedBox(width: 15),

                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "${m.isim} ${m.soyisim}",
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.brown.shade900,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text("Tel: ${m.telefon}"),
                                        Text(
                                          "Kalan: $Kalan TL",
                                          style: TextStyle(
                                            color: Colors.red.shade700,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Spacer(),
                                    if (Kalan == 0)
                                      const Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                        size: 40,
                                      ),
                                    SizedBox(width: 10),
                                  ],
                                ),

                                const SizedBox(height: 12),
                                const Divider(),

                                // ===== KURBANLAR =====
                                const Text(
                                  "Kurbanlar",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),

                                FutureBuilder<List<Kurban>>(
                                  future: getKurbanList(m.kurbanIDs),
                                  builder: (context, snapshot) {
                                    if (!snapshot.hasData) {
                                      return const Padding(
                                        padding: EdgeInsets.all(8),
                                        child: CircularProgressIndicator(),
                                      );
                                    }

                                    final kurbanlar = snapshot.data!;

                                    if (kurbanlar.isEmpty) {
                                      return const Text("Kurban bulunamadı");
                                    }

                                    return Column(
                                      children: kurbanlar.map((k) {
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 4,
                                          ),
                                          child: Row(
                                            children: [
                                              Text("Kurban No: ${k.kurbanNo}"),
                                              const SizedBox(width: 10),
                                              Text("Ağırlık: ${k.kg} kg"),
                                              const SizedBox(width: 10),
                                              Text(
                                                "Fiyat: ${k.kg * kg_fiyat} TL",
                                              ),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

Future<List<Kurban>> getKurbanList(List<String> kurbanIDs) async {
  final FirebaseService _service = FirebaseService();
  List<Kurban> kurbanList = [];
  for (var Id in kurbanIDs) {
    Kurban? kurban = await _service.getKurbanById(Id);
    kurbanList.add(kurban!);
  }
  return kurbanList;
}
