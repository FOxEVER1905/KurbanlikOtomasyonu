import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kurbanlikotomasyonu/DialogClass/addKurban_dialog.dart';

import '../Classes/Kurbanlar.dart';
import '../Classes/Musteriler.dart';
import '../Firebase/Service.dart';
import '../Pages/update_kurban_page.dart';
import '../Pages/update_musteri_page.dart';

class MusteriDetayDialog extends StatefulWidget {
  final Musteri musteri;

  const MusteriDetayDialog({super.key, required this.musteri});

  @override
  State<MusteriDetayDialog> createState() => _MusteriDetayDialogState();
}

class _MusteriDetayDialogState extends State<MusteriDetayDialog> {
  final FirebaseService _service = FirebaseService();

  int kg_fiyat = 0;

  Future<void> _loadKgFiyat() async {
    int value = await _service.futureGetKgFiyat();
    setState(() {
      kg_fiyat = value;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadKgFiyat();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.musteri;
    String kurbanId;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== BAŞLIK =====
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.brown.shade100,
                    child: Icon(
                      Icons.person,
                      color: Colors.brown.shade900,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "${m.isim} ${m.soyisim}",
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const Divider(height: 30),

              // ===== MÜŞTERİ BİLGİLERİ =====
              _detailRow(Icons.phone, "Telefon", m.telefon),
              _detailRow(
                Icons.attach_money,
                "Toplam Fiyat",
                "${m.toplamFiyat} TL",
              ),
              //Anlık Ödemeleri görebilmek için Streambuilder kullandım
              StreamBuilder<Musteri>(
                stream: _service.getMusteriById(m.id),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }

                  final musteri = snapshot.data!;

                  int toplamOdeme = musteri.odemeler.fold(0, (a, b) => a + b);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _detailRow(
                              Icons.payments,
                              "Ödenen",
                              musteri.odemeler.isEmpty
                                  ? "Yok"
                                  : "${toplamOdeme} TL",
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.info_outline),
                            onPressed: () {
                              _odemeMiniPanel(context);
                            },
                          ),
                        ],
                      ),
                      //ÖDEME BUTONU
                      if (m.isActive)
                        ElevatedButton.icon(
                          icon: const Icon(Icons.add),
                          label: const Text("Ekle"),
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(60, 30),
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            _odemeDialog(
                              context,
                              musteri,
                              toplamOdeme: toplamOdeme,
                            );
                          },
                        ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 20),

              // ===== KURBANLAR =====
              const Text(
                "Kurbanlar",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              if (m.kurbanIDs.isEmpty)
                const Text("Bu müşteriye ait kurban yok")
              else
                Column(
                  children: m.kurbanIDs.map((kurbanId) {
                    return FutureBuilder<Kurban?>(
                      future: _service.getKurbanById(kurbanId),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Padding(
                            padding: EdgeInsets.all(8),
                            child: CircularProgressIndicator(),
                          );
                        }

                        final k = snapshot.data!;
                        return Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            title: Text(
                              "Kurban No: ${k.kurbanNo}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Row(
                              children: [
                                Text("Kg: ${k.kg}  "),
                                Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: Color(k.renk),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                            onTap: () {
                              _kurbanDetayDialog(context, k, m);
                            },
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),

              const SizedBox(height: 15),
              // Kurban Ekleme
              if (m.isActive)
                ElevatedButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text("Ekle"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(60, 30),
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) {
                        return AddKurbanDialog(
                          service: _service,
                          kgFiyat: kg_fiyat,
                          onKurbanAdded: ({required kurban}) async {
                            kurbanId = await _service.addKurban(kurban);
                            setState(() {
                              m.toplamFiyat += kurban.kg * kg_fiyat;
                              m.kurbanIDs.add(kurbanId);
                              _service.updateMusteri(m);
                            });
                          },
                        );
                      },
                    );
                  },
                ),

              const SizedBox(height: 15),

              const Text(
                "Açıklama",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 6),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Text(
                  m.aciklama.isEmpty ? "Açıklama girilmemiş" : m.aciklama,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade800),
                ),
              ),

              const SizedBox(height: 5),

              // ===== BUTONLAR =====
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // SİL
                  OutlinedButton.icon(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    label: const Text(
                      "Sil",
                      style: TextStyle(color: Colors.red),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      bool onay = await showConfirmDialog(
                        context,
                        message: "Bu müşteriyi silmek istediğine emin misin?",
                      );

                      if (!onay) return;

                      if (m.isActive) {
                        for (var id in m.kurbanIDs) {
                          await _service.deactiveKurban(id);
                        }
                        await _service.deactivateMusteri(m.id);
                      } else {
                        for (var id in m.kurbanIDs) {
                          await _service.deleteKurban(id);
                        }
                        await _service.deleteMusteri(m.id);
                      }
                      Navigator.pop(context);
                    },
                  ),

                  // GÜNCELLE
                  if (m.isActive)
                    ElevatedButton.icon(
                      icon: const Icon(Icons.edit),
                      label: const Text("Güncelle"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        final temp = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => UpdateMusteriPage(musteri: m),
                          ),
                        );
                        if (temp != null) {
                          setState(() {
                            final tempM = temp["musteri"] as Musteri;
                            m.isim = tempM.isim;
                            m.soyisim = tempM.soyisim;
                            m.telefon = tempM.telefon;
                            m.aciklama = tempM.aciklama;
                          });
                        }
                      },
                    ),
                  //Geri Yükle
                  if (!m.isActive)
                    ElevatedButton.icon(
                      icon: const Icon(Icons.restore, size: 18),
                      label: const Text("Geri Yükle"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        for (var id in m.kurbanIDs) {
                          _service.activeKurban(id);
                        }
                        if (!m.isActive) _service.activateMusteri(m.id);
                        setState(() {});
                        Navigator.pop(context);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===== KURBAN DETAY =====
  void _kurbanDetayDialog(BuildContext context, Kurban k, Musteri m) {
    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ===== BAŞLIK =====
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: Color(k.renk),
                      child: Text(
                        k.kurbanNo,
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: Colors.brown.shade900,
                          fontFamily: "Roboto",
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Kurban No: ${k.kurbanNo}",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.brown.shade900,
                        ),
                      ),
                    ),
                  ],
                ),

                const Divider(height: 30),

                // ===== DETAYLAR =====
                _detailRow(Icons.scale, "Ağırlık", "${k.kg} Kg"),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Icon(
                      Icons.color_lens,
                      size: 22,
                      color: Colors.brown.shade700,
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "Renk:",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: Color(k.renk),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black12),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                _detailRow(
                  Icons.attach_money,
                  "Fiyat",
                  "${k.kg * kg_fiyat} TL",
                ),

                const SizedBox(height: 25),

                // ===== GÜNCELLE BUTONU =====
                if (k.isActive)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.edit),
                        label: const Text("Güncelle"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          final temp = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  UpdateKurbanPage(kurban: k, musteri: m),
                            ),
                          );

                          if (temp != null) {
                            setState(() {
                              final tempK = temp["kurban"] as Kurban;
                              final tempM = temp["musteri"] as Musteri;
                              k.renk = tempK.renk;
                              k.kg = tempK.kg;
                              k.kurbanNo = tempK.kurbanNo;
                              m.toplamFiyat = tempM.toplamFiyat;
                            });
                          }
                          Navigator.pop(context);
                        },
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.delete),
                        label: const Text("Sil"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          m.kurbanIDs.remove(k.id);
                          m.toplamFiyat -= k.kg * kg_fiyat;
                          if (m.toplamFiyat < 0) m.toplamFiyat = 0;
                          _service.updateMusteri(m);
                          _service.deleteKurban(k.id);
                          setState(() {});
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ===== SATIR WIDGET =====
  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 22, color: Colors.brown.shade700),
          const SizedBox(width: 10),
          Text(
            "$label:",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 6),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }

  Future<bool> showConfirmDialog(
    BuildContext context, {
    String title = "Emin misin?",
    String message = "Silme işlemini yapmak istediğine emin misin?",
  }) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false, // dışarı tıklayınca kapanmaz
          builder: (_) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.orange),
                  const SizedBox(width: 8),
                  Text(title),
                ],
              ),
              content: Text(message, style: const TextStyle(fontSize: 16)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text("Vazgeç"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text("Evet, Eminim"),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  void _odemeDialog(BuildContext context, Musteri m, {int toplamOdeme = 0}) {
    TextEditingController odemeController = TextEditingController();
    final FirebaseService _service = FirebaseService();

    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              // widget’ın gerektiği kadar yer kaplamasını sağlar
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ===== BAŞLIK =====
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.green.shade100,
                      child: const Icon(
                        Icons.payments,
                        color: Colors.green,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        "Ödeme Ekle",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const Divider(height: 30),

                // ===== ÖDEME TUTARI =====
                TextField(
                  controller: odemeController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: "Ödeme Tutarı (TL)",
                    prefixIcon: const Icon(Icons.attach_money),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                // ===== BUTONLAR =====
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("İptal"),
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.check),
                      label: const Text("Kaydet"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () async {
                        int tutar = int.tryParse(odemeController.text) ?? 0;
                        if (tutar <= 0) return;

                        if (toplamOdeme + tutar > m.toplamFiyat) {
                          odemeController.text = (m.toplamFiyat - toplamOdeme)
                              .toString();
                          tutar = int.parse(odemeController.text);
                        }

                        await _service.addOdeme(m.id, tutar);

                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _odemeMiniPanel(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return StreamBuilder<Musteri>(
          stream: _service.getMusteriById(widget.musteri.id),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final m = snapshot.data!;
            return Padding(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      "Ödeme Bilgisi",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),
                    if (m.odemeler.isEmpty ||
                        m.odemeler.length == 1 && m.odemeler[0] == 0)
                      const Text("Ödeme bilgisi yok")
                    else
                      Column(
                        children: m.odemeler.asMap().entries.map((entry) {
                          final index = entry.key;
                          final o = entry.value;

                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (o != 0) Text("$o TL"),
                              if (o != 0)
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                  ),
                                  onPressed: () async {
                                    final yeniListe = List<int>.from(
                                      m.odemeler,
                                    );
                                    yeniListe.removeAt(index);

                                    await _service.updateOdemeler(
                                      m.id,
                                      yeniListe,
                                    );
                                  },

                                  child: const Text("Sil"),
                                ),
                            ],
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
