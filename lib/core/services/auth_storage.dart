import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stockage local sécurisé du numéro de téléphone et du code PIN.
class AuthStorage {
  static const _kPhone = 'badwallet_phone';
  static const _kPin = 'badwallet_pin';

  final FlutterSecureStorage _storage;

  AuthStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<String?> getPhone() => _storage.read(key: _kPhone);
  Future<String?> getPin() => _storage.read(key: _kPin);

  Future<void> savePhone(String phone) =>
      _storage.write(key: _kPhone, value: phone);

  Future<void> savePin(String pin) => _storage.write(key: _kPin, value: pin);

  Future<bool> hasAccount() async {
    final phone = await getPhone();
    final pin = await getPin();
    return (phone != null && phone.isNotEmpty) &&
        (pin != null && pin.isNotEmpty);
  }

  /// Déconnexion complète (efface tout).
  Future<void> clear() async {
    await _storage.delete(key: _kPhone);
    await _storage.delete(key: _kPin);
  }
}
