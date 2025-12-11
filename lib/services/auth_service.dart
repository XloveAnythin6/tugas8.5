import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  static FirebaseAuth? _auth;

  // API Key dari Firebase project
  static const String apiKey = "AIzaSyCZTLPJIqfT1IJnJ6mC18hEvyAedwIqYok";

  /// Inisialisasi Firebase
  static Future<void> initialize() async {
    if (defaultTargetPlatform == TargetPlatform.android || kIsWeb) {
      await Firebase.initializeApp();
      _auth = FirebaseAuth.instance;
    }
  }

  /// Ekstrak pesan error dari REST API
  static String _extractErrorMessage(String body) {
    try {
      final data = jsonDecode(body);
      if (data is Map && data.containsKey('error')) {
        final error = data['error'];
        if (error is Map && error['message'] != null) return error['message'].toString();
      }
      if (data is Map) {
        if (data['message'] != null) return data['message'].toString();
        if (data['errorMessage'] != null) return data['errorMessage'].toString();
      }
      return body;
    } catch (_) {
      return body;
    }
  }

  /// Register user
  static Future<void> register(String email, String password) async {
    if (_auth != null) {
      try {
        await _auth!.createUserWithEmailAndPassword(email: email, password: password);
      } on FirebaseAuthException catch (e) {
        throw Exception(e.message ?? e.code);
      }
    } else {
      final url = Uri.parse(
          "https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=$apiKey");
      final res = await http.post(url,
          body: jsonEncode({
            "email": email,
            "password": password,
            "returnSecureToken": true
          }),
          headers: {"Content-Type": "application/json"});
      if (res.statusCode != 200) {
        throw Exception(_extractErrorMessage(res.body));
      }
    }
  }

  /// Login user
  static Future<void> login(String email, String password) async {
    if (_auth != null) {
      try {
        await _auth!.signInWithEmailAndPassword(email: email, password: password);
      } on FirebaseAuthException catch (e) {
        throw Exception(e.message ?? e.code);
      }
    } else {
      final url = Uri.parse(
          "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$apiKey");
      final res = await http.post(url,
          body: jsonEncode({
            "email": email,
            "password": password,
            "returnSecureToken": true
          }),
          headers: {"Content-Type": "application/json"});
      if (res.statusCode != 200) {
        throw Exception(_extractErrorMessage(res.body));
      }
    }
  }

  /// Logout user
  static Future<void> logout() async {
    if (_auth != null) await _auth!.signOut();
  }

  /// Ambil user yang sedang login
  static User? get currentUser => _auth?.currentUser;
}
