import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kurbanlikotomasyonu/Classes/Renkler.dart';

import '/Classes/Kullanicilar.dart';
import '/Classes/Kurbanlar.dart';
import '/Classes/Musteriler.dart';

class FirebaseService {
  // Singleton : Eğer Firestore daha önce oluşturulduysa → onu ver
  // yoksa → bir tane oluştur ve onu ver
  // sonra herkes onu kullansın
  final _db = FirebaseFirestore.instance;

  // ------------------------ MÜŞTERİLER ------------------------

  Future<void> addMusteri(Musteri m) async {
    // Ekleme
    await _db.collection("musteriler").add(m.toMap());
  }

  Stream<List<Musteri>> getMusteriler() {
    // Listeleme
    return _db
        .collection("musteriler")
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Musteri.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<Musteri> getMusteriById(String id) {
    return _db
        .collection("musteriler")
        .doc(id)
        .snapshots()
        .map((doc) => Musteri.fromMap(doc.data()!, doc.id));
  }

  Stream<int> getToplamMusteri() {
    return _db
        .collection("musteriler")
        .where("isActive", isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Future<void> deleteMusteri(String id) async {
    // Silme
    await _db.collection("musteriler").doc(id).delete();
  }

  Future<void> updateMusteri(Musteri m) async {
    // Güncelleme
    await _db.collection("musteriler").doc(m.id).update(m.toMap());
  }

  Future<void> deactivateMusteri(String id) async {
    await _db.collection("musteriler").doc(id).update({"isActive": false});
  }

  Future<void> activateMusteri(String id) async {
    await _db.collection("musteriler").doc(id).update({"isActive": true});
  }

  Future<void> addOdeme(String musteriId, int tutar) async {
    final ref = FirebaseFirestore.instance
        .collection("musteriler")
        .doc(musteriId);

    await ref.update({
      "odemeler": FieldValue.arrayUnion([tutar]),
    });
  }

  Future<void> updateOdemeler(String musteriId, List<int> list) async {
    await FirebaseFirestore.instance
        .collection("musteriler")
        .doc(musteriId)
        .update({"odemeler": list});
  }

  // ------------------------ KURBANLAR ------------------------

  Future<String> addKurban(Kurban k) async {
    var doc = await _db.collection("kurbanlar").add(k.toMap());
    return doc.id; // Kurban ID'yi alıp müşterilere eklemek için
  }

  Stream<List<Kurban>> getKurbanlar() {
    // Listeleme
    return _db
        .collection("kurbanlar")
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => Kurban.fromMap(d.data(), d.id)).toList(),
        );
  }

  Stream<int> getToplamKurban() {
    return _db
        .collection("kurbanlar")
        .where("isActive", isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Future<void> updateKurban(Kurban k) async {
    // Güncelleme
    await _db.collection("kurbanlar").doc(k.id).update(k.toMap());
  }

  Future<void> deleteKurban(String id) async {
    // Silme
    await _db.collection("kurbanlar").doc(id).delete();
  }

  //kurbanı NO'suna göre çekme
  Future<List<Kurban>> getKurbanByNo(String kurbanNo) async {
    var q = await _db
        .collection("kurbanlar")
        .where("kurbanNo", isEqualTo: kurbanNo)
        .get();
    return q.docs.map((d) => Kurban.fromMap(d.data(), d.id)).toList();
  }

  //kurbanı ID'sine göre çekme
  Future<Kurban?> getKurbanById(String id) async {
    var doc = await _db.collection("kurbanlar").doc(id).get();

    if (!doc.exists) return null;

    return Kurban.fromMap(doc.data()!, doc.id);
  }

  Future<void> deactiveKurban(String id) async {
    await _db.collection("kurbanlar").doc(id).update({"isActive": false});
  }

  Future<void> activeKurban(String id) async {
    await _db.collection("kurbanlar").doc(id).update({"isActive": true});
  }

  // ------------------------ KULLANICILAR ------------------------

  Future<void> addKullanici(Kullanici k) async {
    await _db.collection("kullanicilar").doc(k.id).set(k.toMap());
  }

  Future<Kullanici?> getKullaniciById(String uid) async {
    var doc = await _db.collection("kullanicilar").doc(uid).get();

    if (!doc.exists) return null;

    return Kullanici.fromMap(doc.data()!, doc.id);
  }

  Stream<List<Kullanici>> getKullanicilar() {
    return _db
        .collection("kullanicilar")
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => Kullanici.fromMap(d.data(), d.id)).toList(),
        );
  }

  Future<void> deactivateKullanici(String uid) async {
    await _db.collection("kullanicilar").doc(uid).update({"isActive": false});
  }

  Future<void> activateKullanici(String uid) async {
    await _db.collection("kullanicilar").doc(uid).update({"isActive": true});
  }

  Stream<bool> isKullaniciActive(String uid) {
    return _db.collection("kullanicilar").doc(uid).snapshots().map((doc) {
      if (!doc.exists) return false;
      return doc.data()!["isActive"];
    });
  }

  // ------------------------ RENKLER ------------------------

  Future<void> addRenk(int renkValue) async {
    await _db.collection("renkler").add({"renk": renkValue});
  }

  Stream<List<Renk>> getRenkler() {
    // Listeleme
    return _db
        .collection("renkler")
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Renk.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> deleteRenk(String id) async {
    await _db.collection("renkler").doc(id).delete();
  }

  Future<void> updateRenk(Renk r) async {
    await _db.collection("renkler").doc(r.id).update(r.toMap());
  }

  Future<int> getRenkByRenkID(String id) async {
    var Renk = await _db.collection("renkler").doc(id).get();
    return Renk.data()!["renk"];
  }

  // ------------------------ AYARLAR ------------------------

  Future<int> futureGetKgFiyat() async {
    var doc = await _db.collection("ayarlar").doc("genel").get();
    return doc.data()?["kg_fiyat"] ?? 0;
  }

  Stream<int> getKgFiyat() {
    return _db
        .collection("ayarlar")
        .doc("genel")
        .snapshots()
        .map((doc) => doc.data()?["kg_fiyat"] ?? 0);
  }

  Future<void> updateKgFiyat(int yeniFiyat) async {
    await _db.collection("ayarlar").doc("genel").set({
      "kg_fiyat": yeniFiyat,
    }, SetOptions(merge: true));
  }

  Stream<String> getKurbanNo() {
    return _db
        .collection("ayarlar")
        .doc("genel")
        .snapshots()
        .map((doc) => doc.data()?["kurbanNo"] ?? "0");
  }

  Future<String> futureGetKurbanNo() async {
    var doc = await _db.collection("ayarlar").doc("genel").get();
    return doc.data()?["kurbanNo"] ?? "0";
  }

  Future<void> updateKurbanNo(String yeniKurbanNo) async {
    await _db.collection("ayarlar").doc("genel").set({
      "kurbanNo": yeniKurbanNo,
    }, SetOptions(merge: true));
  }
}
