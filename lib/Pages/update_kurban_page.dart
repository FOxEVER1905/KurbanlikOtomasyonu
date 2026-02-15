import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kurbanlikotomasyonu/Classes/Kurbanlar.dart';
import 'package:kurbanlikotomasyonu/Classes/Musteriler.dart';
import 'package:kurbanlikotomasyonu/DialogClass/colorSelector_dialog.dart';
import 'package:kurbanlikotomasyonu/Firebase/Service.dart';

class UpdateKurbanPage extends StatefulWidget {
  final Kurban kurban;
  final Musteri musteri;

  const UpdateKurbanPage({
    super.key,
    required this.kurban,
    required this.musteri,
  });

  @override
  State<UpdateKurbanPage> createState() => _UpdateKurbanPageState();
}

class _UpdateKurbanPageState extends State<UpdateKurbanPage> {
  final FirebaseService _service = FirebaseService();

  Color? selectedColor;
  int kg_fiyat = 0;

  Future<void> _loadKgFiyat() async {
    int value = await _service.futureGetKgFiyat();
    setState(() {
      kg_fiyat = value;
    });
  }

  TextEditingController kurbanNoController = TextEditingController();
  TextEditingController kgController = TextEditingController();
  TextEditingController renkController = TextEditingController();

  @override
  void initState() {
    super.initState();
    kurbanNoController.text = widget.kurban.kurbanNo;
    kgController.text = widget.kurban.kg.toString();
    renkController.text = widget.kurban.renk.toString();
    selectedColor = Color(widget.kurban.renk);
    _loadKgFiyat();
  }

  @override
  void dispose() {
    kurbanNoController.dispose();
    kgController.dispose();
    renkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final FirebaseService _service = FirebaseService();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: AppBar(
        title: const Text("Kurbanlık Güncelleme"),
        automaticallyImplyLeading: false,
        centerTitle: true,
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _title("Kurbanlık Bilgileri"),

            _input("Kurban No", kurbanNoController),
            // Renklerin gösterildiği dialog
            ColorSelector(
              selectedColor: selectedColor,
              onColorSelected: (color) {
                setState(() {
                  selectedColor = color;
                });
              },
            ),
            const SizedBox(height: 20),
            _input("Kilogram", kgController),

            const SizedBox(height: 30),

            Row(
              children: [
                Expanded(
                  // iptal butonu
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text("İptal"),
                  ),
                ),
                const SizedBox(width: 12),
                // Ekle butonu
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      if (kurbanNoController.text.isEmpty ||
                          kgController.text.isEmpty ||
                          selectedColor == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Lütfen tüm alanları doldurunuz"),
                          ),
                        );
                      } else {
                        Kurban UpdateKurban = Kurban(
                          id: widget.kurban.id,
                          kurbanNo: kurbanNoController.text,
                          kg: int.parse(kgController.text),
                          renk: selectedColor!.value,
                          isActive: widget.kurban.isActive,
                        );
                        Musteri UpdateMusteri = Musteri(
                          id: widget.musteri.id,
                          isim: widget.musteri.isim,
                          soyisim: widget.musteri.soyisim,
                          telefon: widget.musteri.telefon,
                          toplamFiyat:
                              (widget.musteri.toplamFiyat -
                                  (widget.kurban.kg * kg_fiyat)) +
                              (UpdateKurban.kg * kg_fiyat),
                          odemeler: widget.musteri.odemeler,
                          kurbanIDs: widget.musteri.kurbanIDs,
                          aciklama: widget.musteri.aciklama,
                          isActive: widget.musteri.isActive,
                        );
                        _service.updateMusteri(UpdateMusteri);
                        _service.updateKurban(UpdateKurban);
                        Navigator.pop(context, {
                          "kurban": UpdateKurban,
                          "musteri": UpdateMusteri,
                        });
                      }
                    },
                    child: const Text("Kaydet"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _title(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _input(
    String label,
    TextEditingController _controller, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: _controller,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
