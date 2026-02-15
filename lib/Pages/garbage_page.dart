import 'package:flutter/material.dart';
import 'package:kurbanlikotomasyonu/Classes/Musteriler.dart';
import 'package:kurbanlikotomasyonu/DialogClass/musteriDetay_dialog.dart';
import 'package:kurbanlikotomasyonu/Firebase/Service.dart';

class GarbagePage extends StatefulWidget {
  const GarbagePage({super.key});

  @override
  State<GarbagePage> createState() => _GarbagePageState();
}

class _GarbagePageState extends State<GarbagePage> {
  final TextEditingController _searchController = TextEditingController();
  final FirebaseService _service = FirebaseService();
  List<Musteri> musteriList = [];

  @override
  Widget build(BuildContext context) {
    double genislik = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Çöp Kovası",
          style: TextStyle(fontFamily: "Roboto", color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.grey.shade800,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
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
                onChanged: (_) => setState(() {}),
              ),
            ),

            // BİLGİ KARTI
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: const [
                  Icon(Icons.info_outline, color: Colors.black54),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Buraya taşınan kayıtlar silinmez."
                      " İstediğin zaman geri yükleyebilir "
                      "veya kalıcı olarak silebilirsin.",
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            // ÇÖPTEKİ ÖĞELER
            Expanded(
              child: StreamBuilder<List<Musteri>>(
                stream: _service.getMusteriler(), // FIRESTORE'DAN GELİYOR
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Center(child: CircularProgressIndicator());
                  }

                  musteriList = snapshot.data!;
                  musteriList = musteriList.where((m) => !m.isActive).toList();

                  if (musteriList.isEmpty)
                    return const Center(child: Text("Çöp kutusu boş"));

                  String arama = _searchController.text.toLowerCase();
                  if (arama.isNotEmpty) {
                    musteriList = musteriList
                        .where(
                          (m) =>
                              m.isim.toLowerCase().contains(arama) ||
                              m.soyisim.toLowerCase().contains(arama) ||
                              m.aciklama.toLowerCase().contains(arama),
                        )
                        .toList();
                  }

                  return ListView.builder(
                    itemCount: musteriList.length,
                    // STREAM / DATA GELİNCE DEĞİŞECEK
                    itemBuilder: (context, index) {
                      return DeletedCard(
                        musteriList[index],
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (_) =>
                                MusteriDetayDialog(musteri: musteriList[index]),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget DeletedCard(Musteri m, {required VoidCallback onTap}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      // Card'ı butona çevirdik
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.red.shade100,
            child: const Icon(Icons.delete, color: Colors.red),
          ),
          title: Text(
            "${m.isim} ${m.soyisim}",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          trailing: PopupMenuButton<String>(
            onSelected: (value) {
              if (value == "restore") {
                for (var id in m.kurbanIDs) {
                  _service.activeKurban(id);
                }
                _service.activateMusteri(m.id);
                setState(() {
                  musteriList.remove(m);
                });
              } else if (value == "delete") {
                for (var id in m.kurbanIDs) {
                  _service.deleteKurban(id);
                }
                _service.deleteMusteri(m.id);
                setState(() {
                  musteriList.remove(m);
                });
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: "restore",
                child: Row(
                  children: [
                    Icon(Icons.restore, size: 18),
                    SizedBox(width: 8),
                    Text("Geri Yükle"),
                  ],
                ),
              ),
              PopupMenuItem(
                value: "delete",
                child: Row(
                  children: [
                    Icon(Icons.delete_forever, size: 18, color: Colors.red),
                    SizedBox(width: 8),
                    Text("Kalıcı Sil"),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
