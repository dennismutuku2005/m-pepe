import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

class PinService extends ChangeNotifier {
  static const String _pinKey = 'user_pin';
  static SharedPreferences? _prefs;

  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  bool _hasPin = false;
  bool get hasPin => _hasPin;

  PinService() {
    _init();
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
    _hasPin = _prefs!.containsKey(_pinKey);
    notifyListeners();
  }

  Future<void> setPin(String pin) async {
    await _prefs?.setString(_pinKey, pin); // In production, hash this!
    _hasPin = true;
    _isAuthenticated = true;
    notifyListeners();
  }

  bool verifyPin(String pin) {
    String? storedPin = _prefs?.getString(_pinKey);
    if (storedPin == pin) {
      _isAuthenticated = true;
      notifyListeners();
      return true;
    }
    return false;
  }
  
  void logout() {
    _isAuthenticated = false;
    notifyListeners();
  }
}
