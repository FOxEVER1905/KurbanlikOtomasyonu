import 'package:flutter/material.dart';

import '../Classes/Renkler.dart';
import '../Firebase/Service.dart';

class ColorSelector extends StatelessWidget {
  final Color? selectedColor;
  final Function(Color) onColorSelected;

  final FirebaseService _service = FirebaseService();

  ColorSelector({
    super.key,
    required this.selectedColor,
    required this.onColorSelected,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Renk>>(
      stream: _service.getRenkler(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        var renkler = snapshot.data!;

        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: renkler.map((r) {
            Color color = Color(r.renk);

            return GestureDetector(
              // ekrandaki bir widget’ı dokunmaya / tıklamaya / sürüklemeye duyarlı hale getirir.
              onTap: () {
                onColorSelected(color);
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selectedColor == color ? Colors.black : Colors.white,
                    width: 3,
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
