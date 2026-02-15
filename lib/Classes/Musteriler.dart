class Musteri {
  String id;
  String isim;
  String soyisim;
  String telefon;
  List<String> kurbanIDs;
  int toplamFiyat;
  List<int> odemeler;
  String aciklama;
  bool isActive;

  Musteri({
    required this.id,
    required this.isim,
    required this.soyisim,
    required this.telefon,
    required this.kurbanIDs,
    required this.odemeler,
    this.toplamFiyat = 0,
    this.isActive = true,
    this.aciklama = "",
  });

  Map<String, dynamic> toMap() {
    return {
      "isim": isim,
      "soyisim": soyisim,
      "telefon": telefon,
      "kurbanIDs": kurbanIDs,
      "toplamFiyat": toplamFiyat,
      "odemeler": odemeler,
      "aciklama": aciklama,
      "isActive": isActive,
    };
  }

  factory Musteri.fromMap(Map<String, dynamic> map, String id) {
    return Musteri(
      id: id,
      isim: map["isim"] ?? "",
      soyisim: map["soyisim"] ?? "",
      telefon: map["telefon"] ?? "",
      kurbanIDs: List<String>.from(map["kurbanIDs"] ?? []),
      odemeler: List<int>.from(map["odemeler"] ?? []),
      toplamFiyat: map["toplamFiyat"] ?? 0,
      aciklama: map["aciklama"] ?? "",
      isActive: map["isActive"] ?? true,
    );
  }
}
