import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class KeycloakService {
  static const String _keycloakUrl = 'http://auth.souverainsuite.local:8080';
  static const String _realm = 'souverain-suite';
  static const String _clientId = 'portal';
  
  final FlutterAppAuth _appAuth = FlutterAppAuth();
  
  String? _accessToken;
  String? _refreshToken;

  Future<void> initialize() async {
    await _loadTokens();
  }

  Future<void> _loadTokens() async {
    final prefs = await SharedPreferences.getInstance();
    _accessToken = prefs.getString('access_token');
    _refreshToken = prefs.getString('refresh_token');
  }

  Future<void> _saveTokens() async {
    final prefs = await SharedPreferences.getInstance();
    if (_accessToken != null) {
      await prefs.setString('access_token', _accessToken!);
    }
    if (_refreshToken != null) {
      await prefs.setString('refresh_token', _refreshToken!);
    }
  }

  Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    _accessToken = null;
    _refreshToken = null;
  }

  bool get isAuthenticated => _accessToken != null;

  String? get accessToken => _accessToken;

  Map<String, dynamic> get config => {
    'url': '$_keycloakUrl/realms/$_realm',
    'clientId': _clientId,
  };

  Future<bool> login() async {
    try {
      final redirectUrl = 'souverainsuite://auth/callback';
      
      final result = await _appAuth.authorize(
        AuthorizationRequest(
          _clientId,
          redirectUrl,
          discoveryUrl: '$_keycloakUrl/realms/$_realm/.well-known/openid-configuration',
          scopes: ['openid', 'profile', 'email'],
        ),
      );

      if (result != null) {
        final tokenResponse = await _appAuth.token(
          TokenRequest(
            _clientId,
            redirectUrl,
            discoveryUrl: '$_keycloakUrl/realms/$_realm/.well-known/openid-configuration',
            code: result.authorizationCode,
            codeVerifier: result.codeVerifier,
          ),
        );

        if (tokenResponse != null) {
          _accessToken = tokenResponse.accessToken;
          _refreshToken = tokenResponse.refreshToken;
          await _saveTokens();
          return true;
        }
      }
      return false;
    } catch (e) {
      print('Login error: $e');
      return false;
    }
  }

  Future<bool> refreshToken() async {
    if (_refreshToken == null) return false;

    try {
      final result = await _appAuth.token(
        TokenRequest(
          _clientId,
          'souverainsuite://auth/callback',
          discoveryUrl: '$_keycloakUrl/realms/$_realm/.well-known/openid-configuration',
          refreshToken: _refreshToken,
        ),
      );

      if (result != null) {
        _accessToken = result.accessToken;
        _refreshToken = result.refreshToken ?? _refreshToken;
        await _saveTokens();
        return true;
      }
      return false;
    } catch (e) {
      await clearTokens();
      return false;
    }
  }

  Future<void> logout() async {
    await clearTokens();
  }
}
