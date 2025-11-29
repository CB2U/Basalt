import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis_auth/auth.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;

class SyncAccount {
  final String email;

  const SyncAccount(this.email);
}

class AuthSession {
  final AuthClient client;
  final SyncAccount account;
  final AccessCredentials? credentials;

  const AuthSession({
    required this.client,
    required this.account,
    this.credentials,
  });
}

class SyncAuthRepository {
  SyncAuthRepository({
    required SharedPreferences preferences,
    required ClientId linuxClientId,
    required List<String> scopes,
    GoogleSignIn? googleSignIn,
  })  : _preferences = preferences,
        _linuxClientId = linuxClientId,
        _scopes = scopes,
        _googleSignIn = googleSignIn ??
            GoogleSignIn(
              scopes: scopes,
            );

  final SharedPreferences _preferences;
  final ClientId _linuxClientId;
  final List<String> _scopes;
  final GoogleSignIn _googleSignIn;

  static const _credentialsKey = 'sync_credentials';
  static const _accountEmailKey = 'sync_account_email';

  Future<AuthSession?> tryRestoreSession() async {
    try {
      final raw = _preferences.getString(_credentialsKey);
      final email = _preferences.getString(_accountEmailKey);
      if (raw == null || email == null) {
        return null;
      }
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final credentials = AccessCredentials(
        AccessToken(
          decoded['type'] as String,
          decoded['data'] as String,
          DateTime.parse(decoded['expiry'] as String),
        ),
        decoded['refreshToken'] as String?,
        List<String>.from(decoded['scopes'] as List<dynamic>),
      );
      final baseClient = http.Client();
      final client = autoRefreshingClient(_linuxClientId, credentials, baseClient);
      return AuthSession(
        client: client,
        account: SyncAccount(email),
        credentials: credentials,
      );
    } catch (e) {
      debugPrint('Unable to restore sync session: $e');
      return null;
    }
  }

  Future<AuthSession?> signIn() async {
    if (!kIsWeb && Platform.isAndroid) {
      final account = await _googleSignIn.signIn();
      if (account == null) {
        return null;
      }
      final client = _GoogleSignInAuthClient(account);
      await _preferences.setString(_accountEmailKey, account.email);
      await _preferences.remove(_credentialsKey);
      return AuthSession(
        client: client,
        account: SyncAccount(account.email),
      );
    }

    final client = await clientViaUserConsent(
      _linuxClientId,
      _scopes,
      (authUrl) async {
        await launchUrl(
          Uri.parse(authUrl),
          mode: LaunchMode.externalApplication,
        );
      },
    );

    final access = client.credentials;
    await _preferences.setString(_credentialsKey, jsonEncode({
      'type': access.accessToken.type,
      'data': access.accessToken.data,
      'expiry': access.accessToken.expiry.toIso8601String(),
      'refreshToken': access.refreshToken,
      'scopes': access.scopes,
    }));
    await _preferences.setString(_accountEmailKey, access.idToken ?? 'Google Account');

    return AuthSession(
      client: client,
      account: SyncAccount(access.idToken ?? 'Google Account'),
      credentials: access,
    );
  }

  Future<void> signOut() async {
    if (!kIsWeb && Platform.isAndroid) {
      await _googleSignIn.signOut();
    }
    await _preferences.remove(_credentialsKey);
    await _preferences.remove(_accountEmailKey);
  }
}

class _GoogleSignInAuthClient extends http.BaseClient implements AuthClient {
  _GoogleSignInAuthClient(this._account);

  final GoogleSignInAccount _account;
  final http.Client _delegate = http.Client();

  @override
  void close() {
    _delegate.close();
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final headers = await _account.authHeaders;
    request.headers.addAll(headers);
    return _delegate.send(request);
  }
}
