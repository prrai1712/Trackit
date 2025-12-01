// lib/services/api_client.dart
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class ApiClient {
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: "http://127.0.0.1:8081/api/v1/",
      connectTimeout: const Duration(milliseconds: 15000),
      receiveTimeout: const Duration(milliseconds: 15000),
      headers: {"Content-Type": "application/json"},
    ),
  );

  static const storage = FlutterSecureStorage();
  static String? accessToken;
  static String? currentUserId;

  // ----------------------------
  // Save Token & Decode user_id
  // ----------------------------
  static Future<void> setToken(String token) async {
    accessToken = token;
    await storage.write(key: "access_token", value: token);

    Map<String, dynamic> decoded = JwtDecoder.decode(token);
    currentUserId = decoded["user_id"].toString();

    print("🔐 Logged in as user = $currentUserId");

    dio.options.headers["Authorization"] = "Bearer $accessToken";
  }

  // Load token on app start
  static Future<void> init() async {
    accessToken = await storage.read(key: "access_token");

    if (accessToken != null) {
      Map<String, dynamic> decoded = JwtDecoder.decode(accessToken!);
      currentUserId = decoded["user_id"].toString();
      dio.options.headers["Authorization"] = "Bearer $accessToken";
    }
  }

  // Logout
  static Future<void> clearToken() async {
    accessToken = null;
    currentUserId = null;
    await storage.delete(key: "access_token");
    dio.options.headers.remove("Authorization");
  }

  // ----------------------------
  // Standard wrappers
  // ----------------------------
  static Future<Response> get(String path) async {
    return await dio.get(path);
  }

  static Future<Response> post(String path, Map<String, dynamic> data) async {
    return await dio.post(path, data: data);
  }

  static Future<Response> delete(String path) async {
    return await dio.delete(path);
  }
}
