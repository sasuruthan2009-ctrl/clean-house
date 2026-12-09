import 'package:shared_preferences/shared_preferences.dart';

/// Persists explicit guest opt-in separately from authenticated sessions.
abstract interface class GuestSessionRepository {
  bool isGuestActive();
  Future<void> setGuestActive(bool active);
}

class SharedPreferencesGuestSessionRepository
    implements GuestSessionRepository {
  SharedPreferencesGuestSessionRepository(this._prefs);

  static const String storageKey = 'clean_house_explicit_guest';

  final SharedPreferences _prefs;

  @override
  bool isGuestActive() => _prefs.getBool(storageKey) ?? false;

  @override
  Future<void> setGuestActive(bool active) async {
    await _prefs.setBool(storageKey, active);
  }
}

class InMemoryGuestSessionRepository implements GuestSessionRepository {
  InMemoryGuestSessionRepository([this._active = false]);

  bool _active;

  @override
  bool isGuestActive() => _active;

  @override
  Future<void> setGuestActive(bool active) async {
    _active = active;
  }
}
