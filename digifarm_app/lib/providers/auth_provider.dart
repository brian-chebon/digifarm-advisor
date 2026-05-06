import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _user;
  bool _isLoading = false;
  String? _error;
  String? _verificationId;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  String? get error => _error;

  /// Send OTP to phone
  Future<void> sendOtp(String phoneNumber) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    await _authService.sendOtp(
      phoneNumber: phoneNumber,
      onCodeSent: (verificationId) {
        _verificationId = verificationId;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _error = error;
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Verify OTP and sign in
  Future<bool> verifyOtp(String otp) async {
    if (_verificationId == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final credential = await _authService.verifyOtp(
        verificationId: _verificationId!,
        otp: otp,
      );

      _user = await _authService.getOrCreateProfile(
        firebaseUid: credential.user!.uid,
        phone: credential.user!.phoneNumber ?? '',
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update user profile
  Future<void> updateProfile(UserModel updatedUser) async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = await _authService.updateProfile(updatedUser);
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Sign out
  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    _verificationId = null;
    notifyListeners();
  }

  /// Check if user is already logged in
  Future<void> checkAuthState() async {
    final firebaseUser = _authService.currentFirebaseUser;
    if (firebaseUser != null) {
      _user = await _authService.getOrCreateProfile(
        firebaseUid: firebaseUser.uid,
        phone: firebaseUser.phoneNumber ?? '',
      );
      notifyListeners();
    }
  }
}
