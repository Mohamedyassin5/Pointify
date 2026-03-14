import 'package:flutter/material.dart';
import '../../models/users.dart';
import '../../models/api.services.dart';

enum AuthStatus {
  unauthenticated,
  authenticating,
  authenticated,
}

class AuthService extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  AuthStatus _status = AuthStatus.unauthenticated;
  User? _currentUser;
  String? _error;
  bool _isAdmin = false;

  // Getters
  AuthStatus get status => _status;
  User? get currentUser => _currentUser;
  String? get error => _error;
  bool get isAdmin => _isAdmin;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  // Login method
  Future<bool> login(String email, String password) async {
    _status = AuthStatus.authenticating;
    _error = null;
    notifyListeners();

    try {
      // Use the proper authentication endpoint
      final authResponse = await _apiService.authenticateUser(email, password);
      
      if (authResponse == null) {
        throw Exception('Invalid email or password');
      }
      
      // Create user from authentication response
      DateTime dob;
      try {
        final dobRaw = authResponse['dateOfBirth'] ?? authResponse['DateOfBirth'];
        dob = dobRaw != null ? DateTime.parse(dobRaw) : DateTime.now();
      } catch (_) {
        dob = DateTime.now();
      }
      
      _currentUser = User(
        id: authResponse['userId'] ?? authResponse['Id'],
        name: authResponse['name'] ?? authResponse['Name'] ?? '',
        lastName: authResponse['lastName'] ?? authResponse['LastName'] ?? '',
        email: authResponse['email'] ?? authResponse['Email'] ?? email,
        password: '', // Password not returned from backend for security
        dateOfBirth: dob,
        role: UserRole.fromValue(authResponse['roleValue'] ?? authResponse['Role'] ?? 0),
        points: authResponse['points'] ?? authResponse['Points'] ?? 0, // map points from backend
        imageUrl: authResponse['imageUrl'] ?? authResponse['ImageUrl'], // map imageUrl from backend
      );
      
      _status = AuthStatus.authenticated;
      
      // Check if user is admin based on roleValue from backend
      _isAdmin = (authResponse['roleValue'] ?? authResponse['Role'] ?? 0) == 1; // 1 = Admin, 0 = User
      
      debugPrint('=== AUTHENTICATION SUCCESS ===');
      debugPrint('User: ${_currentUser!.email}');
      debugPrint('Role value: ${authResponse['roleValue'] ?? authResponse['Role']}');
      debugPrint('Is admin: $_isAdmin');
      debugPrint('Points from auth: ${_currentUser!.points}');
      debugPrint('===============================');
      
      // Ensure we are in sync with DB (fetch latest points, e.g., after previous purchases)
      try {
        await refreshUserData();
      } catch (_) {}
      
      notifyListeners();
      return true;
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      _error = e.toString();
      debugPrint('Authentication failed: $e');
      notifyListeners();
      return false;
    }
  }

  // Signup method
  Future<bool> signup(User user) async {
    _status = AuthStatus.authenticating;
    _error = null;
    notifyListeners();

    try {
      // Call the API to create a new user
      final createdUser = await _apiService.createUser(user);
      
      _currentUser = createdUser;
      _status = AuthStatus.authenticated;
      
      // Check if user is admin (in a real app, this would be determined by the backend)
      _isAdmin = createdUser.role == UserRole.admin;
      
      notifyListeners();
      return true;
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Logout method
  void logout() {
    _status = AuthStatus.unauthenticated;
    _currentUser = null;
    _isAdmin = false;
    notifyListeners();
  }
  
  // Update current user
  void updateCurrentUser(User user) {
    _currentUser = user;
    notifyListeners();
  }
  
  // Refresh user data from backend
  Future<void> refreshUserData() async {
    if (_currentUser?.id == null) return;
    
    try {
      final updatedUser = await _apiService.getUserById(_currentUser!.id!);
      _currentUser = updatedUser;
      debugPrint('User data refreshed: ${updatedUser.email} - Points: ${updatedUser.points}');
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to refresh user data: $e');
    }
  }
  
  // Update user points locally (for immediate UI update)
  void updateUserPoints(int newPoints) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(points: newPoints);
      debugPrint('User points updated locally: ${_currentUser!.points}');
      notifyListeners();
    }
  }
}