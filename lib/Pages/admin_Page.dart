import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kurbanlikotomasyonu/Classes/Kullanicilar.dart';
import 'package:kurbanlikotomasyonu/Firebase/Service.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

TextEditingController _kgController = TextEditingController();
TextEditingController _kurbanNoController = TextEditingController();

final FirebaseService _service = FirebaseService();

bool _loading = true;

class _AdminPageState extends State<AdminPage> {
  @override
  @override
  void initState() {
    super.initState();
    _loadKgFiyat();
  }

  Future<void> _loadKgFiyat() async {
    final fiyat = await _service.getKgFiyat();
    setState(() {
      _kgController.text = fiyat.toString();
      _loading = false;
    });
  }

  Future<void> _loadKurbanNo() async {
    final KurbanNo = await _service.futureGetKurbanNo();
    setState(() {
      _kurbanNoController.text = KurbanNo.toString();
      _loading = false;
    });
  }

  Widget build(BuildContext context) {
    var ekran = MediaQuery.of(context);
    double genislik = ekran.size.width;
    double yukseklik = ekran.size.height;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Paneli"),
        centerTitle: true,
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                StreamBuilder<int>(
                  stream: _service.getKgFiyat(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return CircularProgressIndicator();
                    }

                    _kgController.text = snapshot.data!.toString();

                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.all(genislik * 0.05),

                        child: TextField(
                          controller: _kgController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            labelText: "Kg Fiyat",
                            prefixIcon: Icon(Icons.price_change),
                          ),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(width: 12),
                Padding(
                  padding: EdgeInsets.all(genislik * 0.05),
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.save),
                    label: Text("Kaydet"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                    ),
                    onPressed: () async {
                      await _service.updateKgFiyat(
                        int.parse(_kgController.text),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Güncellendi")),
                      );
                    },
                  ),
                ),
              ],
            ),

            Row(
              children: [
                StreamBuilder<String>(
                  stream: _service.getKurbanNo(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return CircularProgressIndicator();
                    }

                    _kurbanNoController.text = snapshot.data!;

                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.all(genislik * 0.05),

                        child: TextField(
                          controller: _kurbanNoController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            labelText: "Kurban No",
                            prefixIcon: Icon(Icons.price_change),
                          ),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(width: 12),
                Padding(
                  padding: EdgeInsets.all(genislik * 0.05),
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.save),
                    label: Text("Kaydet"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                    ),
                    onPressed: () async {
                      await _service.updateKurbanNo(_kurbanNoController.text);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Güncellendi")),
                      );
                    },
                  ),
                ),
              ],
            ),

            Padding(
              padding: EdgeInsets.all(genislik * 0.05),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  StreamBuilder<int>(
                    stream: _service.getToplamMusteri(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return CircularProgressIndicator();
                      }
                      return _statCard(
                        "Müşteri",
                        snapshot.data!,
                        Icons.people,
                        Colors.blue,
                      );
                    },
                  ),
                  StreamBuilder<int>(
                    stream: _service.getToplamKurban(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return CircularProgressIndicator();
                      }
                      return _statCard(
                        "Kurban",
                        snapshot.data!,
                        Icons.pets,
                        Colors.green,
                      );
                    },
                  ),
                ],
              ),
            ),

            Padding(
              padding: EdgeInsets.all(genislik * 0.05),
              child: Align(
                alignment: Alignment.centerLeft,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.person_add),
                  label: const Text("Kullanıcı Ekle"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) {
                        final TextEditingController _emailController =
                            TextEditingController();
                        final TextEditingController _passwordController =
                            TextEditingController();

                        return addKullanici_Dialog(
                          _emailController,
                          _passwordController,
                          context,
                        );
                      },
                    );
                  },
                ),
              ),
            ),

            SizedBox(
              height: yukseklik * 0.5,
              child: StreamBuilder<List<Kullanici>>(
                stream: _service.getKullanicilar(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final kullaniciListe = snapshot.data!;

                  return ListView.builder(
                    itemCount: kullaniciListe.length,
                    itemBuilder: (context, index) {
                      final kullanici = kullaniciListe[index];

                      return Padding(
                        padding: EdgeInsets.all(genislik * 0.005),
                        child: ListTile(
                          enabled: kullanici.isActive,
                          leading: const Icon(Icons.person),
                          title: Text(kullanici.email),
                          subtitle: kullanici.rol == 0
                              ? const Text("Admin")
                              : const Text("Kullanıcı"),
                          trailing: kullanici.rol == 1
                              ? Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                      width: 3.5,
                                      color: kullanici.isActive
                                          ? Colors.red
                                          : Colors.blue,
                                    ),
                                  ),
                                  child: kullanici.isActive
                                      ? IconButton(
                                          onPressed: () async {
                                            await _service.deactivateKullanici(
                                              kullanici.id,
                                            );
                                          },
                                          icon: const Icon(Icons.delete),
                                          color: Colors.red,
                                          style: const ButtonStyle(
                                            backgroundColor:
                                                MaterialStatePropertyAll(
                                                  Colors.white,
                                                ),
                                          ),
                                        )
                                      : IconButton(
                                          onPressed: () async {
                                            await _service.activateKullanici(
                                              kullanici.id,
                                            );
                                          },
                                          icon: const Icon(Icons.restore),
                                          color: Colors.blue,
                                          style: const ButtonStyle(
                                            backgroundColor:
                                                MaterialStatePropertyAll(
                                                  Colors.white,
                                                ),
                                          ),
                                        ),
                                )
                              : const SizedBox(),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Dialog addKullanici_Dialog(
    TextEditingController _emailController,
    TextEditingController _passwordController,
    BuildContext context,
  ) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          // widget’ın gerektiği kadar yer kaplamasını sağlar
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== BAŞLIK =====
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.blue.shade100,
                  child: const Icon(Icons.person, color: Colors.blue, size: 26),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    "Kullanıcı Ekle",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),

            const Divider(height: 30),

            // ===== Email - Şifre =====
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: "Email",
                prefixIcon: const Icon(Icons.mail),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: "Şifre",
                prefixIcon: const Icon(Icons.lock),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 20),
            // ===== BUTONLAR =====
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("İptal"),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.check),
                  label: const Text("Kaydet"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () async {
                    if (_emailController.text.isEmpty ||
                        _passwordController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Tüm alanları doldurun")),
                      );
                      return;
                    }

                    try {
                      final email = _emailController.text.trim();
                      final password = _passwordController.text.trim();

                      FirebaseApp secondaryApp = await Firebase.initializeApp(
                        name: "Secondary",
                        options: Firebase.app().options,
                      );

                      FirebaseAuth secondaryAuth = FirebaseAuth.instanceFor(
                        app: secondaryApp,
                      );

                      final cred = await secondaryAuth
                          .createUserWithEmailAndPassword(
                            email: email,
                            password: password,
                          );

                      final kullanici = Kullanici(
                        id: cred.user!.uid,
                        email: email,
                        rol: 1,
                      );

                      await _service.addKullanici(kullanici);

                      await secondaryApp.delete();

                      if (!mounted) return;
                      Navigator.pop(context);

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Kullanıcı eklendi")),
                      );
                    } on FirebaseAuthException catch (e) {
                      String mesaj = "Hata oluştu";

                      if (e.code == 'email-already-in-use') {
                        mesaj = "Bu email zaten kayıtlı";
                      }
                      if (e.code == 'weak-password') {
                        mesaj = "Zayıf parola";
                      }
                      if (e.code == 'invalid-email') {
                        mesaj = "Gecersiz email";
                      }

                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(mesaj)));
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String title, int value, IconData icon, Color color) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, size: 36, color: color),
          const SizedBox(height: 8),
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
