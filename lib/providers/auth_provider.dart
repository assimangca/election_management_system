import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_user.dart';

class AuthProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  AppUser? _currentUser;
  bool _isLoading = false;
  String? _error;

  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  bool get isVoter => _currentUser?.role == UserRole.voter;

  Future<bool> login({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        _error = 'Invalid email or password.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final profile = await _supabase
          .from('profiles')
          .select()
          .eq('id', response.user!.id)
          .single();

      final dbRole = profile['role'] == 'admin'
          ? UserRole.admin
          : UserRole.voter;

      if (dbRole != role) {
        _error = 'Incorrect role selected.';
        await _supabase.auth.signOut();
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _currentUser = AppUser(
        id: response.user!.id,
        name: profile['name'] ?? email,
        email: email,
        role: dbRole,
      );

      _isLoading = false;
      notifyListeners();
      return true;

    } catch (e) {
      _error = 'Login failed: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Step 1: Sign up
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': name,
          'role': role == UserRole.admin ? 'admin' : 'voter',
        },
      );

      if (response.user == null) {
        _error = 'Registration failed. Please try again.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final userId = response.user!.id;

      // Step 2: Wait for Supabase trigger
      await Future.delayed(const Duration(milliseconds: 1500));

      // Step 3: Upsert profile manually as backup
      try {
        await _supabase.from('profiles').upsert({
          'id': userId,
          'name': name,
          'email': email,
          'role': role == UserRole.admin ? 'admin' : 'voter',
        });
      } catch (_) {}

      // Step 4: Always sign in fresh after signup
      try {
        await _supabase.auth.signOut();
      } catch (_) {}

      await Future.delayed(const Duration(milliseconds: 300));

      final loginResponse = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (loginResponse.user == null) {
        _error = 'Account created! Please sign in.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Step 5: Set current user
      _currentUser = AppUser(
        id: userId,
        name: name,
        email: email,
        role: role,
      );

      _isLoading = false;
      notifyListeners();
      return true;

    } catch (e) {
      _error = 'Registration failed: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
    _currentUser = null;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}