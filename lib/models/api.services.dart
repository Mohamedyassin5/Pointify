import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'users.dart';
import 'cadeau.dart';
import 'user_cadeau.dart';
import 'purchase_request.dart';

class ApiService {
  // Base URL for the API
  // Web (Chrome) → use HTTP port to avoid HTTPS redirect + CORS issues
  // Android emulator → 10.0.2.2 is the alias for the host machine's localhost
  // Native (mobile / desktop) → HTTPS port, SSL bypass is handled in _makeRequest
  static String get _host {
    if (kIsWeb) return 'localhost';
    try {
      if (Platform.isAndroid) return '10.0.2.2';
      if (Platform.isIOS) return '127.0.0.1';
    } catch (_) {}
    return 'localhost';
  } 

  String get baseUrl {
    final host = _host;
    final url = 'http://$host:5234/api'; 
    debugPrint('🚀 [ApiService] CURRENT BASE URL: $url');
    return url;
  }


  // Headers for the HTTP requests
  final Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Get all users
  Future<List<User>> getUsers() async {
    try {
      final response = await _makeRequest('GET', '$baseUrl/user');

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => User.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load users: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load users: $e');
    }
  }

  // Get user by ID
  Future<User> getUserById(int id) async {
    try {
      final response = await _makeRequest('GET', '$baseUrl/user/$id');

      if (response.statusCode == 200) {
        return User.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('User not found');
      } else {
        throw Exception('Failed to load user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load user: $e');
    }
  }

  // Create a new user
  Future<User> createUser(User user) async {
    try {
      final jsonBody = json.encode(user.toJson());
      print('Creating user with JSON: $jsonBody');
      
      final response = await _makeRequest(
        'POST',
        '$baseUrl/user',
        body: json.encode(user.toJson()),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 201) {
        return User.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to create user: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Error creating user: $e');
      throw Exception('Failed to create user: $e');
    }
  }

  // Update an existing user
  Future<User> updateUser(User user) async {
    try {
      if (user.id == null) {
        throw Exception('User ID is required for update');
      }
      
      // Try PUT first (RESTful approach)
      try {
        return await _updateUserWithMethod(user, 'PUT', '$baseUrl/user/${user.id}');
      } catch (e) {
        if (kDebugMode) {
          print('PUT method failed, trying POST: $e');
        }
        // Fallback to POST if PUT fails
        return await _updateUserWithMethod(user, 'POST', '$baseUrl/user');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Update user error: $e');
      }
      throw Exception('Failed to update user: $e');
    }
  }
  
  // Helper method to update user with specific HTTP method
  Future<User> _updateUserWithMethod(User user, String method, String url) async {
    final body = json.encode(user.toJson());
    
    if (kDebugMode) {
      print('=== UPDATE USER REQUEST ===');
      print('URL: $url');
      print('Method: $method');
      print('User ID: ${user.id}');
      print('Body: $body');
      print('==========================');
    }
    
    final response = await _makeRequest(method, url, body: body);

    if (kDebugMode) {
      print('=== UPDATE USER RESPONSE ===');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('============================');
    }

    if (response.statusCode == 204 || response.statusCode == 201 || response.statusCode == 200) {
      // The API returns 204 No Content, 201 Created, or 200 OK on successful update
      return user;
    } else if (response.statusCode == 404) {
      throw Exception('User not found');
    } else {
      throw Exception('Failed to update user: ${response.statusCode} - ${response.body}');
    }
  }

  // Delete a user
  Future<bool> deleteUser(int id) async {
    try {
      final response = await _makeRequest('DELETE', '$baseUrl/user/$id');

      if (response.statusCode == 204) {
        // The API returns 204 No Content on successful delete
        return true;
      } else if (response.statusCode == 404) {
        throw Exception('User not found');
      } else {
        throw Exception('Failed to delete user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to delete user: $e');
    }
  }

  // Authenticate user - matches backend endpoint
  Future<Map<String, dynamic>?> authenticateUser(String email, String password) async {
    try {
      debugPrint('=== AUTH REQUEST ===');
      debugPrint('URL: $baseUrl/user/authenticate');
      debugPrint('Email: $email');

      final response = await _makeRequest(
        'POST',
        '$baseUrl/user/authenticate',
        body: json.encode({'email': email, 'password': password}),
      );

      debugPrint('Auth response status: ${response.statusCode}');
      debugPrint('Auth response body: ${response.body}');
      debugPrint('===================');

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        debugPrint('Auth failed with status: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('=== AUTH CONNECTION ERROR ===');
      debugPrint('Error: $e');
      debugPrint('This likely means the API server is unreachable.');
      debugPrint('Make sure the API is running and accessible at $baseUrl');
      debugPrint('============================');
      return null;
    }
  }

  // Get users by role
  Future<List<User>> getUsersByRole(int roleValue) async {
    try {
      final response = await _makeRequest('GET', '$baseUrl/user/role/$roleValue');

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => User.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load users by role: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load users by role: $e');
    }
  }

  // Update user role
  Future<bool> updateUserRole(int userId, int roleValue) async {
    try {
      final response = await _makeRequest(
        'PUT',
        '$baseUrl/user/$userId/role',
        body: json.encode(roleValue),
      );

      return response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }


  // Test API connectivity
  Future<bool> testApiConnection() async {
    try {
      final response = await _makeRequest('GET', '$baseUrl/user');
      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) {
        print('API connection test failed: $e');
      }
      return false;
    }
  }

  // Helper method to handle HTTP requests with certificate bypass for development
  Future<http.Response> _makeRequest(String method, String url, {String? body}) async {
    debugPrint('Making $method request to: $url');
    if (kIsWeb) {
      // For web, we use the standard http client with better error handling
      try {
        switch (method) {
          case 'GET':
            return await http.get(Uri.parse(url), headers: headers);
          case 'POST':
            return await http.post(Uri.parse(url), headers: headers, body: body);
          case 'PUT':
            return await http.put(Uri.parse(url), headers: headers, body: body);
          case 'DELETE':
            return await http.delete(Uri.parse(url), headers: headers);
          default:
            throw Exception('Unsupported HTTP method: $method');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Web request error: $e');
          print('URL: $url');
          print('Method: $method');
        }
        rethrow;
      }
    } else {
      // For mobile/desktop, we need to handle self-signed certificates
      HttpClient httpClient = HttpClient()
        ..badCertificateCallback = (cert, host, port) => true;
      
      HttpClientRequest request;
      switch (method) {
        case 'GET':
          request = await httpClient.getUrl(Uri.parse(url));
          break;
        case 'POST':
          request = await httpClient.postUrl(Uri.parse(url));
          break;
        case 'PUT':
          request = await httpClient.putUrl(Uri.parse(url));
          break;
        case 'DELETE':
          request = await httpClient.deleteUrl(Uri.parse(url));
          break;
        default:
          throw Exception('Unsupported HTTP method: $method');
      }
      
      // Add headers
      headers.forEach((key, value) {
        request.headers.set(key, value);
      });
      
      // Add body if provided
      if (body != null) {
        request.write(body);
      }
      
      HttpClientResponse httpResponse = await request.close();
      String responseBody = await httpResponse.transform(utf8.decoder).join();
      
      return http.Response(
        responseBody,
        httpResponse.statusCode,
        headers: {
          HttpHeaders.contentTypeHeader: 'application/json',
        },
      );
    }
  }

  // ==================== CADEAU API METHODS ====================

  // Get all cadeaux
  Future<List<Cadeau>> getCadeaux() async {
    try {
      final response = await _makeRequest('GET', '$baseUrl/Cadeau');
      
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => Cadeau.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load cadeaux: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error getting cadeaux: $e');
      }
      throw Exception('Failed to get cadeaux: $e');
    }
  }

  // Get cadeau by ID
  Future<Cadeau?> getCadeauById(int id) async {
    try {
      final response = await _makeRequest('GET', '$baseUrl/Cadeau/$id');
      
      if (response.statusCode == 200) {
        return Cadeau.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load cadeau: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error getting cadeau by ID: $e');
      }
      throw Exception('Failed to get cadeau: $e');
    }
  }

  // Get available cadeaux
  Future<List<Cadeau>> getCadeauxDisponibles() async {
    try {
      final response = await _makeRequest('GET', '$baseUrl/Cadeau/disponibles');
      
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => Cadeau.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load available cadeaux: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error getting available cadeaux: $e');
      }
      throw Exception('Failed to get available cadeaux: $e');
    }
  }

  // Acheter un cadeau
  Future<bool> acheterCadeau(int cadeauId, {int? userId}) async {
    try {
      final response = await _makeRequest(
        'POST',
        '$baseUrl/Cadeau/$cadeauId/acheter',
        body: userId != null ? json.encode({'userId': userId}) : null,
      );
      
      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else if (response.statusCode == 400) {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Insufficient points or cadeau not available');
      } else if (response.statusCode == 404) {
        throw Exception('Cadeau not found');
      } else {
        throw Exception('Failed to purchase cadeau: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error purchasing cadeau: $e');
      }
      throw Exception('Failed to purchase cadeau: $e');
    }
  }

  // Get cadeaux by price range
  Future<List<Cadeau>> getCadeauxByPriceRange(int minPoints, int maxPoints) async {
    try {
      final response = await _makeRequest('GET', '$baseUrl/Cadeau/prix/$minPoints/$maxPoints');
      
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => Cadeau.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load cadeaux by price range: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error getting cadeaux by price range: $e');
      }
      throw Exception('Failed to get cadeaux by price range: $e');
    }
  }

  // Add new cadeau
  Future<Cadeau> addCadeau(Cadeau cadeau) async {
    try {
      final response = await _makeRequest(
        'POST',
        '$baseUrl/Cadeau',
        body: json.encode(cadeau.toJson()),
      );
      
      if (response.statusCode == 201) {
        return Cadeau.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to add cadeau: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error adding cadeau: $e');
      }
      throw Exception('Failed to add cadeau: $e');
    }
  }

  // Update cadeau
  Future<bool> updateCadeau(Cadeau cadeau) async {
    try {
      final response = await _makeRequest(
        'PUT',
        '$baseUrl/Cadeau/${cadeau.id}',
        body: json.encode(cadeau.toJson()),
      );
      
      if (response.statusCode == 204) {
        return true;
      } else if (response.statusCode == 404) {
        return false;
      } else {
        throw Exception('Failed to update cadeau: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating cadeau: $e');
      }
      throw Exception('Failed to update cadeau: $e');
    }
  }

  // Delete cadeau
  Future<bool> deleteCadeau(int id) async {
    try {
      final response = await _makeRequest('DELETE', '$baseUrl/Cadeau/$id');
      
      if (response.statusCode == 204) {
        return true;
      } else if (response.statusCode == 404) {
        return false;
      } else {
        throw Exception('Failed to delete cadeau: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting cadeau: $e');
      }
      throw Exception('Failed to delete cadeau: $e');
    }
  }

  // Upload image for cadeau
  Future<String?> uploadCadeauImage(Uint8List imageBytes, String fileName) async {
    try {
      // Create multipart request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/Cadeau/upload-image'),
      );

      // Add the image file
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: fileName,
        ),
      );

      // Send the request
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return responseData['imageUrl'] as String?;
      } else {
        throw Exception('Failed to upload image: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error uploading image: $e');
      }
      throw Exception('Failed to upload image: $e');
    }
  }

  // Upload image for user profile
  Future<String?> uploadUserImage(Uint8List imageBytes, String fileName) async {
    try {
      // Create multipart request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/user/upload-image'),
      );

      // Add the image file
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: fileName,
        ),
      );

      // Send the request
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return responseData['imageUrl'] as String?;
      } else {
        throw Exception('Failed to upload user image: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error uploading user image: $e');
      }
      throw Exception('Failed to upload user image: $e');
    }
  }

  // ==================== USER CADEAU API METHODS ====================

  // Purchase a cadeau with the new model
  Future<UserCadeau> purchaseCadeau(PurchaseRequest request) async {
    try {
      if (kDebugMode) {
        print('=== PURCHASE REQUEST DEBUG ===');
        print('User ID: ${request.userId}');
        print('Cadeau ID: ${request.cadeauId}');
      }
      
      // Validate the request
      if (request.cadeauId <= 0) {
        throw Exception('Invalid cadeau ID: ${request.cadeauId}');
      }
      
      if (request.userId <= 0) {
        throw Exception('Invalid user ID: ${request.userId}');
      }
      
      // First, verify the user exists and has sufficient points
      User user;
      try {
        user = await getUserById(request.userId);
        if (kDebugMode) {
          print('Found user: ${user.email} (ID: ${user.id}) with ${user.points} points');
        }
      } catch (e) {
        if (kDebugMode) {
          print('User validation failed: $e');
        }
        throw Exception('User with ID ${request.userId} not found');
      }
      
      // Get the cadeau details to verify it exists and is available
      final cadeau = await getCadeauById(request.cadeauId);
      if (cadeau == null) {
        throw Exception('Cadeau with ID ${request.cadeauId} not found');
      }
      
      if (!cadeau.estDisponible) {
        throw Exception('Cadeau "${cadeau.titre}" is not available for purchase');
      }
      
      // Check if user has sufficient points
      if (user.points < cadeau.prixEnPoints) {
        throw Exception('Insufficient points. You have ${user.points} points but need ${cadeau.prixEnPoints} points');
      }
      
      if (kDebugMode) {
        print('Found cadeau: ${cadeau.titre} (ID: ${cadeau.id}) - Available: ${cadeau.estDisponible}');
        print('Cadeau price: ${cadeau.prixEnPoints} points');
        print('User points: ${user.points} - Sufficient: ${user.points >= cadeau.prixEnPoints}');
      }
      
      // Try the purchase endpoint with proper request body
      final requestBody = {
        'userId': request.userId,
        'cadeauId': request.cadeauId
      };
      
      if (kDebugMode) {
        print('Sending purchase request: ${json.encode(requestBody)}');
      }
      
      final response = await _makeRequest(
        'POST',
        '$baseUrl/Cadeau/${request.cadeauId}/acheter',
        body: json.encode(requestBody),
      );
      
      if (kDebugMode) {
        print('Purchase response status: ${response.statusCode}');
        print('Purchase response body: ${response.body}');
      }
      
      if (response.statusCode == 200 || response.statusCode == 204) {
        // Success - create UserCadeau object
        if (kDebugMode) {
          print('Purchase successful!');
        }
        return UserCadeau(
          userId: request.userId,
          cadeauId: request.cadeauId,
          cadeauTitle: cadeau.titre,
          cadeauDescription: cadeau.description,
          cadeauImageUrl: cadeau.imageUrl,
          pointsSpent: cadeau.prixEnPoints,
          purchaseDate: DateTime.now(),
        );
      } else if (response.statusCode == 400) {
        // Bad request - usually insufficient points or cadeau not available
        String errorMessage = 'Purchase failed';
        try {
          final errorData = json.decode(response.body);
          errorMessage = errorData['message'] ?? errorData['error'] ?? 'Insufficient points or cadeau not available';
        } catch (e) {
          errorMessage = 'Insufficient points or cadeau not available';
        }
        throw Exception(errorMessage);
      } else if (response.statusCode == 404) {
        throw Exception('Cadeau or user not found');
      } else if (response.statusCode == 405) {
        throw Exception('Purchase endpoint not supported by the server');
      } else {
        throw Exception('Purchase failed with status ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('=== PURCHASE ERROR ===');
        print('Error: $e');
        print('=====================');
      }
      
      // Re-throw the exception with more context
      if (e.toString().contains('Failed to purchase cadeau:')) {
        rethrow;
      } else {
        throw Exception('Failed to purchase cadeau: $e');
      }
    }
  }

  // Get purchase history for a user from backend (only wheel wins or boutique purchases)
  Future<List<UserCadeau>> getUserPurchaseHistory(int userId, {int? limit}) async {
    try {
      final response = await _makeRequest('GET', '$baseUrl/UserCadeau/user/$userId');

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        List<UserCadeau> items = jsonList.map((e) => UserCadeau.fromJson(e)).toList();

        // Keep only events that represent wheel wins or boutique purchases
        // Wheel spins cost exactly 50 points (per spinWheel); purchases spend cadeau price (>0)
        items = items.where((uc) => uc.pointsSpent > 0).toList();

        // Sort newest first
        items.sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));

        if (limit != null) {
          return items.take(limit).toList();
        }
        return items;
      } else if (response.statusCode == 404) {
        return [];
      } else {
        throw Exception('Failed to load user history: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading user history: $e');
      }
      // Fallback: return empty list instead of mock data to avoid mixing unrelated items
      return [];
    }
  }

  // Get recent purchases for a user (limited to a specific count)
  Future<List<UserCadeau>> getUserRecentPurchases(int userId, {int limit = 5}) async {
    try {
      final items = await getUserPurchaseHistory(userId, limit: limit);
      return items;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting recent purchases: $e');
      }
      throw Exception('Failed to get recent purchases: $e');
    }
  }

  // ==================== WHEEL SPIN API METHODS ====================

  // Spin the wheel - costs 50 points and returns a random cadeau
  Future<UserCadeau> spinWheel(int userId) async {
    const int wheelCost = 50;
    
    try {
      if (kDebugMode) {
        print('=== WHEEL SPIN REQUEST ===');
        print('User ID: $userId');
        print('Wheel cost: $wheelCost points');
      }
      
      // Verify user exists and has sufficient points
      User user;
      try {
        user = await getUserById(userId);
        if (kDebugMode) {
          print('Found user: ${user.email} with ${user.points} points');
        }
      } catch (e) {
        throw Exception('User with ID $userId not found');
      }
      
      // Check if user has sufficient points for wheel spin
      if (user.points < wheelCost) {
        throw Exception('Insufficient points. You need $wheelCost points to spin the wheel, but you only have ${user.points} points');
      }
      
      // Get available cadeaux for the wheel
      final availableCadeaux = await getCadeauxDisponibles();
      if (availableCadeaux.isEmpty) {
        throw Exception('No gifts available in the wheel. Please contact admin.');
      }
      
      if (kDebugMode) {
        print('Available cadeaux for wheel: ${availableCadeaux.length}');
      }
      
      // Deduct 50 points from user
      user.points -= wheelCost;
      
      // Try to update user points on backend
      try {
        await updateUser(user);
        if (kDebugMode) {
          print('Successfully updated user points on backend');
        }
      } catch (updateError) {
        if (kDebugMode) {
          print('Warning: Failed to update user on backend: $updateError');
          print('Continuing with local point deduction only');
        }
        // Continue with spin even if backend update fails
      }
      
      if (kDebugMode) {
        print('Deducted $wheelCost points. User now has ${user.points} points');
      }
      
      // Select random cadeau
      final random = DateTime.now().millisecondsSinceEpoch;
      final selectedCadeau = availableCadeaux[random % availableCadeaux.length];
      
      if (kDebugMode) {
        print('Selected cadeau: ${selectedCadeau.titre} (ID: ${selectedCadeau.id})');
      }
      
      // Create UserCadeau object representing the wheel win
      return UserCadeau(
        userId: userId,
        cadeauId: selectedCadeau.id!,
        cadeauTitle: selectedCadeau.titre,
        cadeauDescription: selectedCadeau.description,
        cadeauImageUrl: selectedCadeau.imageUrl,
        pointsSpent: wheelCost, // Points spent on wheel spin
        purchaseDate: DateTime.now(),
      );
    } catch (e) {
      if (kDebugMode) {
        print('=== WHEEL SPIN ERROR ===');
        print('Error: $e');
        print('=======================');
      }
      
      if (e.toString().contains('Failed to spin wheel:')) {
        rethrow;
      } else {
        throw Exception('Failed to spin wheel: $e');
      }
    }
  }
}