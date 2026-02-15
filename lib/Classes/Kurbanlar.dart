class Kurban {
  String id; // Firestore doc id
  String kurbanNo;
  int renk;
  int kg;
  bool isActive;

  Kurban({
    required this.id,
    required this.kurbanNo,
    required this.renk,
    required this.kg,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {"kurbanNo": kurbanNo, "renk": renk, "kg": kg, "isActive": isActive};
  }

  factory Kurban.fromMap(Map<String, dynamic> map, String id) {
    return Kurban(
      id: id,
      kurbanNo: map["kurbanNo"] ?? "",
      renk: map["renk"] ?? 0,
      kg: map["kg"] ?? 0,
      isActive: map["isActive"] ?? true,
    );
  }
}
