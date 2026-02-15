import 'package:flutter/material.dart';

import '../Classes/Kullanicilar.dart';

// ChangeNotifier = değiştirildiği zaman bildirir
class UserProvider with ChangeNotifier {
  Kullanici? _currentUser;

  Kullanici? get currentUser => _currentUser;

  bool get isLoggedIn => _currentUser != null;

  int get rol => _currentUser?.rol ?? 1;

  void setUser(Kullanici user) {
    _currentUser = user;
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
