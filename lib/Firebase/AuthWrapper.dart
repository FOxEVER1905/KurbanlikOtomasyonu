import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kurbanlikotomasyonu/Firebase/Service.dart';
import 'package:kurbanlikotomasyonu/Firebase/UserProvider.dart';
import 'package:kurbanlikotomasyonu/Pages/login_page.dart';
import 'package:kurbanlikotomasyonu/Pages/menu_page.dart';
import 'package:provider/provider.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          final uid = snapshot.data!.uid;

          return FutureBuilder(
            future: FirebaseService().getKullaniciById(uid),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              final kullanici = snapshot.data;
              if (kullanici == null || !kullanici.isActive) {
                FirebaseAuth.instance.signOut();
                return const LoginPage();
              }
              WidgetsBinding.instance.addPostFrameCallback((_) {
                Provider.of<UserProvider>(
                  context,
                  listen: false,
                ).setUser(kullanici);
              });

              return const MenuPage();
            },
          );
        }
        return const LoginPage();
      },
    );
  }
}
