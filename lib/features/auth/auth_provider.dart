import 'package:flutter/foundation.dart';

import '../../core/services/auth_storage.dart';

/// Gère l'onboarding simulé : enregistrement (numéro + PIN) et déverrouillage.
class AuthProvider extends ChangeNotifier {
  final AuthStorage _storage;

  AuthProvider({AuthStorage? storage}) : _storage = storage ?? AuthStorage();

  bool _initialized = false;
  bool get initialized => _initialized;

  bool _hasAccount = false;
  bool get hasAccount => _hasAccount;

  bool _isUnlocked = false;
  bool get isUnlocked => _isUnlocked;

  String? _phone;
  String? get phone => _phone;

  /// Au démarrage : vérifie s'il existe déjà un compte enregistré localement.
  Future<void> bootstrap() async {
    _hasAccount = await _storage.hasAccount();
    _phone = await _storage.getPhone();
    _initialized = true;
    notifyListeners();
  }

  /// Première utilisation : enregistre le numéro et le PIN choisi.
  Future<void> register({required String phone, required String pin}) async {
    await _storage.savePhone(phone);
    await _storage.savePin(pin);
    _phone = phone;
    _hasAccount = true;
    _isUnlocked = true;
    notifyListeners();
  }

  /// Déverrouillage par PIN. Renvoie true si le PIN est correct.
  Future<bool> unlock(String pin) async {
    final saved = await _storage.getPin();
    if (saved != null && saved == pin) {
      _isUnlocked = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  void lock() {
    _isUnlocked = false;
    notifyListeners();
  }

  /// Déconnexion : efface le compte local et revient à l'onboarding.
  Future<void> logout() async {
    await _storage.clear();
    _phone = null;
    _hasAccount = false;
    _isUnlocked = false;
    notifyListeners();
  }
}
