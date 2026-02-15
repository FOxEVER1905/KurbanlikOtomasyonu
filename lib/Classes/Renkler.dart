class Renk {
  String id;
  int renk;

  Renk({required this.id, required this.renk});

  Map<String, dynamic> toMap() {
    return {"renk": renk};
  }

  // Renkleri kurbana ID üzerinden vermek istersek
  factory Renk.fromMap(Map<String, dynamic> map, String id) {
    return Renk(id: id, renk: map["renk"] ?? 0);
  }
}
