import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kurbanlikotomasyonu/Classes/Kullanicilar.dart';
import 'package:kurbanlikotomasyonu/Firebase/Service.dart';
import 'package:kurbanlikotomasyonu/Firebase/UserProvider.dart';
import 'package:kurbanlikotomasyonu/Pages/menu_page.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _hatirlabeni = false;

  String mesaj = "";

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseService _service = FirebaseService();

  bool loading = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loaduserdata();
  }

  Future<void> _loaduserdata() async {
    final prefs = await SharedPreferences.getInstance();
    final savedusername = prefs.getString('username') ?? '';
    final savedpassword = prefs.getString('password') ?? '';
    final savedhatirla = prefs.getBool('rememberme') ?? false;

    if (savedhatirla) {
      setState(() {
        _usernameController.text = savedusername;
        _passwordController.text = savedpassword;
        _hatirlabeni = true;
      });
    }
  }

  Future<void> _saveuserdata() async {
    final prefs = await SharedPreferences.getInstance();
    if (_hatirlabeni) {
      await prefs.setString('username', _usernameController.text);
      await prefs.setString('password', _passwordController.text);
      await prefs.setBool('rememberme', true);
    } else {
      await prefs.remove('username');
      await prefs.remove('password');
      await prefs.setBool('rememberme', false);
    }
  }

  Future<void> _login() async {
    if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() {
        mesaj = "Lütfen kullanıcı adı ve şifre giriniz!";
      });
      return;
    }
    setState(() => loading = true);

    String user = _usernameController.text.trim();
    String pass = _passwordController.text.trim();

    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: user,
        password: pass,
      );
      String uid = userCredential.user!.uid;
      Kullanici? kullanici = await _service.getKullaniciById(uid);

      if (kullanici == null || !kullanici.isActive) {
        setState(() {
          mesaj = "Kullanıcı bulunamadı!";
        });
        await _auth.signOut();
        return;
      } else {
        setState(() {
          mesaj = "Giriş Başarılı!";
        });
        await _saveuserdata();
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        userProvider.setUser(kullanici);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MenuPage()),
        );
      }
    } catch (e) {
      setState(() {
        mesaj = "Giriş Başarısız!";
      });
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    var ekran = MediaQuery.of(context);
    double genislik = ekran.size.width;
    double yukseklik = ekran.size.height;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Yonca Et Market",
          style: TextStyle(fontFamily: "Roboto"),
        ),
        centerTitle: true,
        backgroundColor: Colors.green,
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(yukseklik / 40),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: yukseklik * 0.1),
                //Görsel
                SizedBox(
                  width: genislik * 0.4, // resmin genişliği
                  height: yukseklik * 0.2, // resmin yüksekliği
                  child: Image.asset(
                    'Assets/Images/yonca.png',
                    fit: BoxFit.contain,
                  ),
                ),

                SizedBox(height: yukseklik * 0.1),

                // Kullanıcı Adı
                TextField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    labelText: "E-mail",
                    filled: true,
                    fillColor: Colors.white70,
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.green, width: 2),
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Şifre
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Şifre",
                    filled: true,
                    fillColor: Colors.white70,
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.green, width: 2),
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Giriş Yap Butonu
                SizedBox(
                  width: genislik * 0.5,
                  height: 30,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromRGBO(152, 255, 173, 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      side: BorderSide(color: Colors.green, width: 2),
                      elevation: 10,
                    ),
                    onPressed: _login,
                    child: loading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Giriş Yap"),
                  ),
                ),

                //Hatırla Beni butonu
                Padding(
                  padding: EdgeInsets.all(genislik / 40),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Checkbox(
                        value: _hatirlabeni,
                        onChanged: (value) {
                          setState(() {
                            _hatirlabeni = value!;
                          });
                        },
                      ),
                      Text(
                        "Beni Hatırla",
                        style: TextStyle(
                          fontSize: genislik / 20,
                          fontFamily: "Roboto",
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Mesaj gösterimi
                Text(
                  mesaj,
                  style: const TextStyle(
                    fontFamily: "Roboto",
                    color: Colors.red,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
