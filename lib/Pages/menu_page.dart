import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kurbanlikotomasyonu/Firebase/Service.dart';
import 'package:kurbanlikotomasyonu/Firebase/UserProvider.dart';
import 'package:kurbanlikotomasyonu/Pages/add_page.dart';
import 'package:kurbanlikotomasyonu/Pages/admin_Page.dart';
import 'package:kurbanlikotomasyonu/Pages/garbage_page.dart';
import 'package:kurbanlikotomasyonu/Pages/liste_page.dart';
import 'package:kurbanlikotomasyonu/Pages/login_page.dart';
import 'package:provider/provider.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  StreamSubscription<bool>? _activeSub;
  final FirebaseService _service = FirebaseService();
  bool _listenerInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_listenerInitialized) return;

    final userProvider = context.read<UserProvider>();
    final currentUser = userProvider.currentUser;

    if (currentUser == null) return;

    _listenerInitialized = true;

    final uid = currentUser.id;
    _activeSub = _service.isKullaniciActive(uid).listen((isActive) async {
      if (!isActive) {
        FirebaseAuth.instance.signOut();
        userProvider.logout();
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
        );
      }
    });
  }

  @override
  void dispose() {
    _activeSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final currentUser = userProvider.currentUser;

    var ekran = MediaQuery.of(context);
    double genislik = ekran.size.width;
    double yukseklik = ekran.size.height;

    if (currentUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ana Menü", style: TextStyle(fontFamily: "Roboto")),
        centerTitle: true,
        backgroundColor: Colors.green,
        automaticallyImplyLeading: false,
        actions: [
          if (currentUser.rol == 0)
            IconButton(
              icon: Icon(Icons.delete),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => GarbagePage()),
                );
              },
            ),
        ],
      ),

      body: Padding(
        padding: EdgeInsets.all(genislik * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    "Hoş Geldin!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      fontFamily: "Roboto",
                    ),
                  ),

                  SizedBox(height: yukseklik * 0.05),

                  if (currentUser.rol == 0)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade300,
                        padding: EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 6,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => AdminPage()),
                        );
                      },
                      child: const Text(
                        "Admin Paneli",
                        style: TextStyle(fontSize: 20, color: Colors.black),
                      ),
                    ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade300,
                      padding: EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 6,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ListePage()),
                      );
                    },
                    child: const Text(
                      "Müşteri Listesi",
                      style: TextStyle(fontSize: 20, color: Colors.black),
                    ),
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade300,
                      padding: EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 6,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => AddPage()),
                      );
                    },
                    child: const Text(
                      "Müşteri Ekleme",
                      style: TextStyle(fontSize: 20, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.brown,
                padding: EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 6,
              ),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();

                context.read<UserProvider>().logout();

                if (mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                    (route) => false,
                  );
                }
              },
              child: const Text(
                "Çıkış",
                style: TextStyle(fontSize: 20, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
