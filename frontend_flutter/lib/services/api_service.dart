import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
 static const String baseUrl = 'http://127.0.0.1:5000/api';
  static const String fallbackAdminPhone = '+212600000000';
  static const String fallbackAdminPassword = 'admin123';

  static bool isAdminLogin(String phoneNumber, String password) {
    return phoneNumber == fallbackAdminPhone &&
        password == fallbackAdminPassword;
  }

  Future<Map<String, dynamic>> login(
    String phoneNumber,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone_number': phoneNumber, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success']) {
          SharedPreferences prefs = await SharedPreferences.getInstance();

          await prefs.setString(
            'token',
            data['token'] ?? 'fallback-admin-token',
          );

          await prefs.setString('username', data['username'] ?? 'Admin');

          if (data['phone_number'] != null) {
            await prefs.setString('phone_number', data['phone_number']);
          }

          if (data['role'] != null) {
            await prefs.setString('role', data['role']);
          } else if (isAdminLogin(phoneNumber, password)) {
            await prefs.setString('role', 'admin');
          }
        }

        return data;
      } else {
        try {
          final data = jsonDecode(response.body);
          return {
            'success': false,
            'error': data['error'] ?? 'Échec de connexion',
          };
        } catch (_) {
          return {
            'success': false,
            'error': 'Échec de connexion: ${response.statusCode}',
          };
        }
      }
    } catch (e) {
      if (isAdminLogin(phoneNumber, password)) {
        return {
          'success': true,
          'token': 'fallback-admin-token',
          'username': 'Admin',
          'phone_number': phoneNumber,
          'role': 'admin',
        };
      }

      return {'success': false, 'error': 'Erreur de connexion: $e'};
    }
  }

  Future<bool> verifyToken() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) return false;

      final response = await http.get(
        Uri.parse('$baseUrl/verify-token'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['valid'] ?? false;
      }

      return false;
    } catch (e) {
      print('Error verifying token: $e');
      return false;
    }
  }

  Future<bool> logout() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) return false;

      final response = await http.post(
        Uri.parse('$baseUrl/logout'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        await prefs.remove('token');
        await prefs.remove('username');
        await prefs.remove('phone_number');
        await prefs.remove('role');
        return true;
      }

      return false;
    } catch (e) {
      print('Erreur logout: $e');
      return false;
    }
  }

  Future<String> sendImageToApi(String imagePath) async {
    try {
      var request =
          http.MultipartRequest('POST', Uri.parse('$baseUrl/test_yolo'))
            ..fields['model'] = 'YOLOv11'
            ..fields['dataset'] = '3000'
            ..files.add(await http.MultipartFile.fromPath('image', imagePath));

      var response = await request.send();

      if (response.statusCode == 200) {
        var data = jsonDecode(await response.stream.bytesToString());

        print('=== API Response ===');
        print(data);
        print('===================');

        String detectedProduct = 'Unknown Product';

        if (data['found_classes'] != null && data['found_classes'] is List) {
          List<dynamic> foundClasses = data['found_classes'];

          if (foundClasses.isNotEmpty) {
            detectedProduct = foundClasses.first.toString();
            print('Detected class from found_classes: $detectedProduct');
          }
        }

        return detectedProduct;
      } else {
        final responseBody = await response.stream.bytesToString();

        try {
          final data = jsonDecode(responseBody);
          throw Exception(
            data['error'] ??
                "Erreur lors de l'analyse (${response.statusCode})",
          );
        } catch (_) {
          throw Exception("Erreur lors de l'analyse (${response.statusCode})");
        }
      }
    } catch (e) {
      print('Error: $e');
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<String?> getCurrentUserPhone() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('phone_number');
  }

  Future<String> _getTokenOrThrow() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      throw Exception('Utilisateur non connecté');
    }

    return token;
  }

  Future<void> performInventoryOperation(
    String productName,
    String operationType,
    int quantity,
  ) async {
    final token = await _getTokenOrThrow();

    String? phone = await getCurrentUserPhone();

    if (phone == null) {
      throw Exception('Utilisateur non connecté');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/inventory-operation'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'product_name': productName,
        'operation_type': operationType,
        'quantity': quantity,
        'user_phone': phone,
      }),
    );

    Map<String, dynamic>? data;

    try {
      data = jsonDecode(response.body);
    } catch (_) {
      data = null;
    }

    if (response.statusCode != 200 || data?['success'] != true) {
      final errorMessage =
          data?['error'] ??
          data?['message'] ??
          'Opération impossible. Veuillez réessayer.';

      throw Exception(errorMessage);
    }
  }

  Future<List<Map<String, dynamic>>> getProducts() async {
    final token = await _getTokenOrThrow();

    final response = await http.get(
      Uri.parse('$baseUrl/products'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['success']) {
        return List<Map<String, dynamic>>.from(data['products']);
      } else {
        throw Exception(data['error'] ?? 'Impossible de charger les produits');
      }
    } else {
      throw Exception(
        'Impossible de charger les produits: ${response.statusCode}',
      );
    }
  }

  Future<List<Map<String, dynamic>>> getInventoryOperations() async {
    final token = await _getTokenOrThrow();

    final response = await http.get(
      Uri.parse('$baseUrl/inventory-operations'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['success']) {
        return List<Map<String, dynamic>>.from(data['operations']);
      } else {
        throw Exception(
          data['error'] ?? 'Impossible de charger les opérations',
        );
      }
    } else {
      throw Exception(
        'Impossible de charger les opérations: ${response.statusCode}',
      );
    }
  }

  Future<List<Map<String, dynamic>>> getRestockPredictions() async {
    final token = await _getTokenOrThrow();

    print('=== API CALL: getRestockPredictions ===');
    print('URL: $baseUrl/predict-restock');
    print('Token: ${token.substring(0, 20)}...');

    final response = await http.get(
      Uri.parse('$baseUrl/predict-restock'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    print('=====================================');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['success']) {
        return List<Map<String, dynamic>>.from(data['predictions']);
      } else {
        throw Exception(
          data['error'] ?? 'Impossible de charger les prédictions',
        );
      }
    } else {
      throw Exception(
        'Impossible de charger les prédictions: ${response.statusCode}',
      );
    }
  }

  Future<int> getUserPoints() async {
    final token = await _getTokenOrThrow();

    print('=== API CALL: getUserPoints ===');
    print('Token present: true');
    print('Token: ${token.substring(0, 20)}...');

    final url = '$baseUrl/user-points';
    print('URL: $url');

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    print('=====================================');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['success']) {
        return data['points'] ?? 0;
      } else {
        throw Exception(data['error'] ?? 'Impossible de charger les points');
      }
    } else {
      throw Exception(
        'Impossible de charger les points: ${response.statusCode}',
      );
    }
  }

  Future<List<Map<String, dynamic>>> getUsers() async {
    final token = await _getTokenOrThrow();

    final response = await http.get(
      Uri.parse('$baseUrl/users'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['success']) {
        return List<Map<String, dynamic>>.from(data['users']);
      } else {
        throw Exception(
          data['error'] ?? 'Impossible de charger les utilisateurs',
        );
      }
    } else {
      throw Exception(
        'Impossible de charger les utilisateurs: ${response.statusCode}',
      );
    }
  }

  Future<List<Map<String, dynamic>>> getUsersDetails() async {
    final token = await _getTokenOrThrow();

    final response = await http.get(
      Uri.parse('$baseUrl/users-details'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['success']) {
        return List<Map<String, dynamic>>.from(data['users']);
      } else {
        throw Exception(
          data['error'] ?? 'Impossible de charger les détails utilisateurs',
        );
      }
    } else {
      throw Exception(
        'Impossible de charger les détails utilisateurs: ${response.statusCode}',
      );
    }
  }

  Future<List<Map<String, dynamic>>> getUserProducts() async {
    final token = await _getTokenOrThrow();

    final response = await http.get(
      Uri.parse('$baseUrl/user-products'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['success']) {
        return List<Map<String, dynamic>>.from(data['products']);
      } else {
        throw Exception(
          data['error'] ?? 'Impossible de charger les produits du vendeur',
        );
      }
    } else {
      throw Exception(
        'Impossible de charger les produits du vendeur: ${response.statusCode}',
      );
    }
  }

  Future<void> createUser({
    required String username,
    required String phoneNumber,
    required String password,
    required String role,
  }) async {
    final token = await _getTokenOrThrow();

    final response = await http.post(
      Uri.parse('$baseUrl/create-user'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'username': username,
        'phone_number': phoneNumber,
        'password': password,
        'role': role,
      }),
    );

    Map<String, dynamic>? data;

    try {
      data = jsonDecode(response.body);
    } catch (_) {
      data = null;
    }

    if (response.statusCode != 200 || data?['success'] == false) {
      throw Exception(data?['error'] ?? 'Impossible de créer l’utilisateur');
    }
  }
}
