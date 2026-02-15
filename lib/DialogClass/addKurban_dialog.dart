import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../Classes/Kurbanlar.dart';
import '../DialogClass/colorSelector_dialog.dart';
import '../Firebase/Service.dart';

class AddKurbanDialog extends StatefulWidget {
  final FirebaseService service;
  final int kgFiyat;
  final Future<void> Function({required Kurban kurban}) onKurbanAdded;

  const AddKurbanDialog({
    super.key,
    required this.service,
    required this.kgFiyat,
    required this.onKurbanAdded,
  });

  @override
  State<AddKurbanDialog> createState() => _AddKurbanDialogState();
}

class _AddKurbanDialogState extends State<AddKurbanDialog> {
  final _kurbanNoController = TextEditingController();
  final _kgController = TextEditingController();
  final FirebaseService _service = FirebaseService();

  String kurbanNo = "0";
  Color? selectedColor = null;

  void _temizle() {
    _kurbanNoController.clear();
    _kgController.clear();
    setState(() => selectedColor = null);
  }

  void _uyari(String mesaj) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mesaj)));
  }

  void initState() {
    super.initState();
    _loadKurbanNo();
  }

  Future<void> _loadKurbanNo() async {
    String value = await _service.futureGetKurbanNo();
    setState(() {
      kurbanNo = value;
      _kurbanNoController.text = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ===== KURBAN NO =====
            FormInputOnlyDigit("Kurban No", _kurbanNoController),
            const SizedBox(height: 15),

            // ===== RENK =====
            const Text(
              "Renk",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            ColorSelector(
              selectedColor: selectedColor,
              onColorSelected: (color) {
                setState(() => selectedColor = color);
              },
            ),

            const SizedBox(height: 15),

            // ===== KG =====
            FormInputOnlyDigit("Kilogram", _kgController),

            const SizedBox(height: 20),

            // ===== BUTONLAR =====
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    _temizle();
                    Navigator.pop(context);
                  },
                  child: const Text("İptal"),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () async {
                    if (_kurbanNoController.text.isEmpty ||
                        _kgController.text.isEmpty ||
                        selectedColor == null) {
                      _uyari("Lütfen tüm alanları doldurunuz");
                      return;
                    }

                    final kurban = Kurban(
                      id: "",
                      kurbanNo: _kurbanNoController.text,
                      renk: selectedColor!.value,
                      kg: int.parse(_kgController.text),
                      isActive: true,
                    );

                    await widget.onKurbanAdded(kurban: kurban);
                    if (int.parse(kurban.kurbanNo) == int.parse(kurbanNo))
                      kurbanNo = (int.parse(kurban.kurbanNo) + 1).toString();
                    await _service.updateKurbanNo(kurbanNo);
                    _temizle();
                    Navigator.pop(context);
                  },
                  child: const Text("Ekle"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget FormInputOnlyDigit(String baslik, TextEditingController controller) {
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
}
