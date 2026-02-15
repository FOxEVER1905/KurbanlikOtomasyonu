import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kurbanlikotomasyonu/Classes/Kurbanlar.dart';
import 'package:kurbanlikotomasyonu/Classes/Musteriler.dart';
import 'package:kurbanlikotomasyonu/DialogClass/addKurban_dialog.dart';
import 'package:kurbanlikotomasyonu/Firebase/Service.dart';

class AddPage extends StatefulWidget {
  const AddPage({super.key});

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  final TextEditingController _AdiController = TextEditingController();
  final TextEditingController _SoyadiController = TextEditingController();
  final TextEditingController _TelefonController = TextEditingController();
  final TextEditingController _ToplamFiyatController = TextEditingController();
  final TextEditingController _OdenenFiyatController = TextEditingController();
  final TextEditingController _AciklamaController = TextEditingController();

  final FirebaseService _service = FirebaseService();

  Color? selectedColor; // Renk seçici

  List<int> odemeler = []; // Yapılan ödemelererin listesi
  List<String> kurbanIDsList = []; // Müşterinin aldığı kurban ID listesi
  List<Kurban> kurbanlar = []; // Müşterinin aldığı kurbanlar listesi

  int kg_fiyat = 0;
  int toplam = 0;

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
        title: const Text(
          "Müşteri Ekleme",
          style: TextStyle(fontFamily: "Roboto"),
        ),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(genislik * 0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Input alanları
              FormInput("Müşteri Adı", _AdiController),
              SizedBox(height: 15),

              FormInput("Müşteri Soyadı", _SoyadiController),
              SizedBox(height: 15),

              FormInputOnlyDigit("Telefon", _TelefonController, maxLenght: 11),
              SizedBox(height: 25),

              // Kurban Ekleme Butonu
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: _ButtonStyle(Colors.green.shade700),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) {
                        return AddKurbanDialog(
                          service: _service,
                          kgFiyat: kg_fiyat,
                          onKurbanAdded: ({required kurban}) async {
                            setState(() {
                              kurbanlar.add(kurban);
                              toplam += kurban.kg * kg_fiyat;
                              _ToplamFiyatController.text = toplam.toString();
                            });
                          },
                        );
                      },
                    );
                  },
                  child: const Text(
                    "Kurban Ekle",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: "Roboto",
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 15),

              ListView.builder(
                // Listedeki eleman sayısı
                itemCount: kurbanlar.length,
                // Liste görünümünü ayarlar
                shrinkWrap: true,
                // Scroll işlemini engeller
                physics: NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  // Her bir elemanın görünümüni belirler
                  final kurban = kurbanlar[index];

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          // RENK GÖSTERGESİ
                          Container(
                            width: 45,
                            height: 45,
                            decoration: BoxDecoration(
                              color: Color(kurban.renk),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black12),
                            ),
                          ),

                          const SizedBox(width: 15),

                          // BİLGİLER
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Kurban No: ${kurban.kurbanNo}",
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Ağırlık: ${kurban.kg} kg",
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // SİL BUTONU
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              // Kurban nesnesi silinir ve toplam güncellenir
                              toplam -= kurban.kg * kg_fiyat;
                              _ToplamFiyatController.text = toplam.toString();
                              setState(() {
                                kurbanlar.removeAt(index);
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              FormInputOnlyDigit("Toplam Fiyat", _ToplamFiyatController),
              SizedBox(height: 15),

              FormInputOnlyDigit("Ödenen Fiyat", _OdenenFiyatController),
              SizedBox(height: 15),

              FormInput("Açıklama", _AciklamaController),
              SizedBox(height: 25),

              // EKLE BUTONU
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: _ButtonStyle(Colors.green.shade700),
                  onPressed: () async {
                    if (_AdiController.text.isEmpty ||
                        _SoyadiController.text.isEmpty ||
                        _TelefonController.text.isEmpty ||
                        _ToplamFiyatController.text.isEmpty ||
                        kurbanlar.isEmpty) {
                      _uyariGoster("Lütfen tüm alanları doldurunuz");
                      return;
                    }
                    for (var kurban in kurbanlar) {
                      // Yeni kurban eklediğimiz zaman ID'si dönüyor
                      String KurbanID = await _service.addKurban(kurban);
                      //Dönen ID'yi buraya ekliyoruz
                      kurbanIDsList.add(KurbanID);
                    }

                    // Anlık yapılan ödeme Ödemeler listeye eklenir
                    if (_OdenenFiyatController.text.isEmpty ||
                        int.parse(_OdenenFiyatController.text) < 0 ||
                        _OdenenFiyatController.text.contains("-") ||
                        _OdenenFiyatController.text.contains(".")) {
                      _OdenenFiyatController.text = "0";
                    } else if (int.parse(_OdenenFiyatController.text) >
                        int.parse(_ToplamFiyatController.text)) {
                      _OdenenFiyatController.text = _ToplamFiyatController.text;
                    }

                    odemeler.add(int.parse(_OdenenFiyatController.text));

                    Musteri musteri = Musteri(
                      id: "",
                      isim: _AdiController.text,
                      soyisim: _SoyadiController.text,
                      telefon: _TelefonController.text,
                      toplamFiyat: int.parse(_ToplamFiyatController.text),
                      odemeler: odemeler,
                      kurbanIDs: kurbanIDsList,
                      aciklama: _AciklamaController.text,
                      isActive: true,
                    );

                    await _service.addMusteri(musteri);
                    Navigator.pop(context);
                  },
                  child: const Text(
                    "Ekle",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: "Roboto",
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget FormInput(String baslik, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          baslik,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: "Roboto",
          ),
        ),
        SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: baslik,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.green, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget FormInputOnlyDigit(
    String baslik,
    TextEditingController controller, {
    int? maxLenght,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          baslik,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: "Roboto",
          ),
        ),
        SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLength: maxLenght,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: baslik,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.green, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  ButtonStyle _ButtonStyle(Color color) {
    return ElevatedButton.styleFrom(
      backgroundColor: color,
      padding: EdgeInsets.symmetric(vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    );
  } // ButonStyle

  void _uyariGoster(String mesaj) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mesaj),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  } // Uyarı mesajı
}
