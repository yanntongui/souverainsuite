import 'dart:convert';
import 'package:http/http.dart' as http;

class KeycloakService {
  late String keycloakUrl;
  late String realm;
  late String clientId;
  late String clientSecret;
  
  bool _initialized = false;

  Future<void> initialize() async {
    keycloakUrl = const String.fromEnvironment(
      'KEYCLOAK_URL',
      defaultValue: 'http://keycloak:8080',
    );
    realm = const String.fromEnvironment(
      'KEYCLOAK_REALM',
      defaultValue: 'souverain-suite',
    );
    clientId = const String.fromEnvironment(
      'KEYCLOAK_CLIENT_ID',
      defaultValue: 'portal',
    );
    clientSecret = const String.fromEnvironment(
      'KEYCLOAK_CLIENT_SECRET',
      defaultValue: 'secret',
    );
    _initialized = true;
    print('✅ Keycloak Service initialized: $keycloakUrl/realms/$realm');
  }

  Future<Map<String, dynamic>?> exchangeCodeForToken(String code) async {
    if (!_initialized) await initialize();
    
    final redirectUri = 'http://localhost:3000/auth/callback';
    
    try {
      final response = await http.post(
        Uri.parse(
          '$keycloakUrl/realms/$realm/protocol/openid-connect/token',
        ),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'grant_type': 'authorization_code',
          'client_id': clientId,
          'client_secret': clientSecret,
          'code': code,
          'redirect_uri': redirectUri,
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        print('❌ Token exchange failed: ${response.body}');
        return null;
      }
    } catch (e) {
      print('❌ Token exchange error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> refreshToken(String refreshToken) async {
    if (!_initialized) await initialize();
    
    try {
      final response = await http.post(
        Uri.parse(
          '$keycloakUrl/realms/$realm/protocol/openid-connect/token',
        ),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'grant_type': 'refresh_token',
          'client_id': clientId,
          'client_secret': clientSecret,
          'refresh_token': refreshToken,
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getUserInfo(String accessToken) async {
    if (!_initialized) await initialize();
    
    try {
      final response = await http.get(
        Uri.parse(
          '$keycloakUrl/realms/$realm/protocol/openid-connect/userinfo',
        ),
        headers: {
          'Authorization': 'Bearer $accessToken',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  Future<bool> logout(String refreshToken) async {
    if (!_initialized) await initialize();
    
    try {
      final response = await http.post(
        Uri.parse(
          '$keycloakUrl/realms/$realm/protocol/openid-connect/logout',
        ),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'client_id': clientId,
          'client_secret': clientSecret,
          'refresh_token': refreshToken,
        },
      );

      return response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  Future<bool> validateToken(String accessToken) async {
    if (!_initialized) await initialize();
    
    try {
      final response = await http.get(
        Uri.parse(
          '$keycloakUrl/realms/$realm/protocol/openid-connect/userinfo',
        ),
        headers: {
          'Authorization': 'Bearer $accessToken',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
