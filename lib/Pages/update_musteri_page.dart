import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kurbanlikotomasyonu/Classes/Musteriler.dart';
import 'package:kurbanlikotomasyonu/Firebase/Service.dart';

class UpdateMusteriPage extends StatefulWidget {
  final Musteri musteri;

  const UpdateMusteriPage({super.key, required this.musteri});

  @override
  State<UpdateMusteriPage> createState() => _UpdateMusteriPageState();
}

class _UpdateMusteriPageState extends State<UpdateMusteriPage> {
  TextEditingController isimController = TextEditingController();
  TextEditingController soyisimController = TextEditingController();
  TextEditingController telefonController = TextEditingController();
  TextEditingController aciklamaController = TextEditingController();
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
    super.initState();

    isimController.text = widget.musteri.isim;
    soyisimController.text = widget.musteri.soyisim;
    telefonController.text = widget.musteri.telefon;
    aciklamaController.text = widget.musteri.aciklama;
    _loadKgFiyat();
  }

  @override
  void dispose() {
    isimController.dispose();
    soyisimController.dispose();
    telefonController.dispose();
    aciklamaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final FirebaseService _service = FirebaseService();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: AppBar(
        title: const Text("Müşteri Güncelleme"),
        centerTitle: true,
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _title("Müşteri Bilgileri"),

            _input("İsim", isimController),
            _input("Soyisim", soyisimController),
            _inputTel("Telefon", telefonController),
            _input("Açıklama", aciklamaController, maxLines: 3),

            const SizedBox(height: 30),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    child: const Text("İptal"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () async {
                      if (isimController.text.isEmpty ||
                          soyisimController.text.isEmpty ||
                          telefonController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Lütfen tüm alanları doldurunuz"),
                          ),
                        );
                      } else {
                        Musteri UpdateMusteri = Musteri(
                          id: widget.musteri.id,
                          isim: isimController.text,
                          soyisim: soyisimController.text,
                          telefon: telefonController.text,
                          toplamFiyat: widget.musteri.toplamFiyat,
                          odemeler: widget.musteri.odemeler,
                          kurbanIDs: widget.musteri.kurbanIDs,
                          aciklama: aciklamaController.text,
                          isActive: widget.musteri.isActive,
                        );
                        _service.updateMusteri(UpdateMusteri);
                        Navigator.pop(context, {"musteri": UpdateMusteri});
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

Widget _inputTel(
  String label,
  TextEditingController _controller, {
  int maxLines = 1,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextField(
      controller: _controller,
      maxLength: 11,
      keyboardType: TextInputType.number,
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
