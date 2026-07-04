// core/network/api_client.dart

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

/// Centralized HTTP network engine managing remote REST API handshakes.
/// Governs globally injected headers, timeout limits, and bearer tokens.
class ApiClient {
  // 1. Defining the required '.instance' getter called across your state providers
  static final ApiClient instance = ApiClient._init();

  late final Dio _dio;

  // Private constructor managing centralized configurations
  ApiClient._init() {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'https://api.farmlinknaija.com/v1', // Replace with your target staging/production URL
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Optional: Attach global interceptors for clean debug logging
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          debugPrint("API Request: [${options.method}] ${options.path}");
          return handler.next(options);
        },
        onResponse: (response, handler) {
          debugPrint("API Response: [${response.statusCode}] Success");
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          debugPrint("API Error: [${e.response?.statusCode}] -> ${e.message}");
          return handler.next(e);
        },
      ),
    );
  }

  // Factory layout ensuring clean instantiation lookup
  factory ApiClient() => instance;

  // ============================================================================
  // TOKEN LIFECYCLE MANAGEMENT (Required by AuthProvider)
  // ============================================================================

  /// Injects active JWT session tokens cleanly into outgoing network request headers.
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
    debugPrint("Network Client: Active Bearer Session Token successfully updated.");
  }

  /// Evicts credentials from structural headers upon explicit user logouts.
  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
    debugPrint("Network Client: Bearer Session Authorization completely cleared.");
  }

  // ============================================================================
  // NETWORK VERB REST METHODS
  // ============================================================================

  /// Executes remote data fetches.
  Future<Response> get(String endpoint) async {
    try {
      return await _dio.get(endpoint);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Dispatches remote insertions/challenges (Registration, Login, OTP tokens).
  Future<Response> post(String endpoint, Map<String, dynamic> data) async {
    try {
      return await _dio.post(endpoint, data: data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Dispatches mutations and item revisions (Profile update updates, Listings update updates).
  Future<Response> put(String endpoint, Map<String, dynamic> data) async {
    try {
      return await _dio.put(endpoint, data: data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // ============================================================================
  // EXCEPTION ISOLATION HANDLER
  // ============================================================================

  String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return "Network connection timed out.";
      case DioExceptionType.badResponse:
        final code = error.response?.statusCode;
        if (code == 401) return "Invalid credentials.";
        if (code == 404) return "Resource not found.";
        return "Server error: $code";
      case DioExceptionType.connectionError:
        return "No internet connection.";
      default:
        return "Unexpected server error.";
    }
  }
}