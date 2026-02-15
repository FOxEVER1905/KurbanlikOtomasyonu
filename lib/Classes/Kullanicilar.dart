class Kullanici {
  String id;
  String email;
  int rol; // superadmin | admin
  bool isActive;

  Kullanici({
    this.id = "",
    required this.email,
    this.rol = 1,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {"email": email, "rol": rol, "isActive": isActive};
  }

  factory Kullanici.fromMap(Map<String, dynamic> map, String id) {
    return Kullanici(
      id: id,
      email: map["email"] ?? "",
      rol: map["rol"] ?? 1,
      isActive: map["isActive"] ?? true,
    );
  }
}
