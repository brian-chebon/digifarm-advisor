import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;

import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final SupabaseClient _supabase = Supabase.instance.client;

  User? get currentFirebaseUser => _firebaseAuth.currentUser;

  /// Send OTP to phone number
  Future<void> sendOtp({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
    required void Function(String error) onError,
  }) async {
    await _firebaseAuth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        await _firebaseAuth.signInWithCredential(credential);
      },
      verificationFailed: (FirebaseAuthException e) {
        onError(e.message ?? 'Verification failed');
      },
      codeSent: (String verificationId, int? resendToken) {
        onCodeSent(verificationId);
      },
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  /// Verify OTP and sign in
  Future<UserCredential> verifyOtp({
    required String verificationId,
    required String otp,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: otp,
    );
    return await _firebaseAuth.signInWithCredential(credential);
  }

  /// Get or create user profile in Supabase
  Future<UserModel?> getOrCreateProfile({
    required String firebaseUid,
    required String phone,
  }) async {
    // Check if user exists
    final existing = await _supabase
        .from('users')
        .select()
        .eq('firebase_uid', firebaseUid)
        .maybeSingle();

    if (existing != null) {
      return UserModel.fromJson(existing);
    }

    // Create new user
    final newUser = await _supabase.from('users').insert({
      'firebase_uid': firebaseUid,
      'phone': phone,
      'name': '',
      'village': '',
      'county': '',
      'crops': <String>[],
      'kyc_status': 'none',
    }).select().single();

    return UserModel.fromJson(newUser);
  }

  /// Update user profile
  Future<UserModel> updateProfile(UserModel user) async {
    final updated = await _supabase
        .from('users')
        .update(user.toJson())
        .eq('id', user.id)
        .select()
        .single();
    return UserModel.fromJson(updated);
  }

  /// Sign out
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  /// Get Firebase ID token for backend auth
  Future<String?> getIdToken() async {
    return await _firebaseAuth.currentUser?.getIdToken();
  }
}
