import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:pockaw/core/utils/logger.dart';

/// Optional compile-time OAuth client IDs (if provided via `--dart-define`).
/// On Android, Play Services resolves OAuth automatically via `google-services.json`
/// + registered SHA-1 fingerprint in Google Cloud / Firebase Console.
class GoogleOAuthConfig {
  static const String driveFileScope =
      'https://www.googleapis.com/auth/drive.file';

  static const String _serverClientIdDefine = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );
  static const String _iosClientIdDefine = String.fromEnvironment(
    'IOS_GOOGLE_CLIENT_ID',
  );

  static String? get serverClientId =>
      _serverClientIdDefine.trim().isEmpty ? null : _serverClientIdDefine.trim();

  static String? get iosClientId =>
      _iosClientIdDefine.trim().isEmpty ? null : _iosClientIdDefine.trim();
}

enum GoogleAuthErrorKind {
  cancelled,
  network,
  oauthConfiguration,
  unsupportedPlatform,
  unknown,
}

class GoogleAuthException implements Exception {
  final GoogleAuthErrorKind kind;
  final String technicalDetails;

  const GoogleAuthException({
    required this.kind,
    required this.technicalDetails,
  });

  String localizedMessage({required bool isArabic}) {
    switch (kind) {
      case GoogleAuthErrorKind.cancelled:
        return isArabic
            ? 'تم إلغاء تسجيل الدخول بحساب Google.'
            : 'Google Sign-In was cancelled.';
      case GoogleAuthErrorKind.network:
        return isArabic
            ? 'تعذر الاتصال بخدمات Google. تحقق من اتصال الإنترنت وحاول مجدداً.'
            : 'Network error connecting to Google. Check your internet connection.';
      case GoogleAuthErrorKind.oauthConfiguration:
        return isArabic
            ? 'يلزم إكمال ربط بصمة SHA-1 وملف google-services.json في Google Cloud / Firebase لتفعيل تسجيل الدخول.'
            : 'Google OAuth (SHA-1 / google-services.json) must be configured in Google Cloud / Firebase Console.';
      case GoogleAuthErrorKind.unsupportedPlatform:
        return isArabic
            ? 'تسجيل الدخول بحساب Google مدعوم على أندرويد و iOS فقط.'
            : 'Google Sign-In is supported on Android and iOS only.';
      case GoogleAuthErrorKind.unknown:
        return isArabic
            ? 'تعذر تسجيل الدخول بحساب Google حالياً. حاول مرة أخرى.'
            : 'Could not sign in with Google right now. Please try again.';
    }
  }

  @override
  String toString() => 'GoogleAuthException($kind): $technicalDetails';
}

class GoogleAuthService {
  static const List<String> requiredScopes = <String>[
    'email',
    GoogleOAuthConfig.driveFileScope,
  ];

  GoogleSignIn? _instance;

  bool get isPlatformSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  GoogleSignIn get _googleSignIn {
    return _instance ??= GoogleSignIn(
      scopes: requiredScopes,
      clientId: (!kIsWeb && Platform.isIOS) ? GoogleOAuthConfig.iosClientId : null,
      serverClientId: GoogleOAuthConfig.serverClientId,
    );
  }

  GoogleSignInAccount? get currentUser =>
      isPlatformSupported ? _googleSignIn.currentUser : null;

  Stream<GoogleSignInAccount?> get onCurrentUserChanged => isPlatformSupported
      ? _googleSignIn.onCurrentUserChanged
      : const Stream<GoogleSignInAccount?>.empty();

  /// Attempts silent background sign-in for previously authorized users.
  Future<GoogleSignInAccount?> signInSilently() async {
    if (!isPlatformSupported) return null;
    try {
      final account = await _googleSignIn.signInSilently(suppressErrors: true);
      return account;
    } catch (e) {
      Log.d('Silent Google Sign-In skipped: $e', label: 'GoogleAuth');
      return null;
    }
  }

  /// Launches the native Google Play / iOS account picker and grants Drive file scope.
  Future<GoogleSignInAccount?> signIn() async {
    if (!isPlatformSupported) {
      throw const GoogleAuthException(
        kind: GoogleAuthErrorKind.unsupportedPlatform,
        technicalDetails: 'Platform does not support native Google Sign-In',
      );
    }

    try {
      final account = await _googleSignIn.signIn();
      if (account == null) {
        return null; // User dismissed account picker
      }

      // Ensure Drive backup scope is granted
      try {
        await _googleSignIn.requestScopes(
          const [GoogleOAuthConfig.driveFileScope],
        );
      } on UnimplementedError {
        // Already requested in initial GoogleSignIn(scopes: ...)
      } catch (e) {
        Log.d('requestScopes note: $e', label: 'GoogleAuth');
      }

      return _googleSignIn.currentUser ?? account;
    } on PlatformException catch (e, st) {
      Log.e('Google Sign-In PlatformException: ${e.code} | ${e.message}\n$st',
          label: 'GoogleAuth');
      throw _mapPlatformException(e);
    } catch (e, st) {
      Log.e('Google Sign-In error: $e\n$st', label: 'GoogleAuth');
      throw GoogleAuthException(
        kind: GoogleAuthErrorKind.unknown,
        technicalDetails: e.toString(),
      );
    }
  }

  /// Signs out from the current session.
  Future<void> signOut() async {
    if (!isPlatformSupported) return;
    try {
      await _googleSignIn.signOut();
    } catch (e) {
      Log.e('Google signOut error: $e', label: 'GoogleAuth');
    }
  }

  /// Disconnects account completely so the account chooser always pops up next time.
  Future<void> disconnect() async {
    if (!isPlatformSupported) return;
    try {
      await _googleSignIn.disconnect();
    } catch (_) {
      await signOut();
    }
  }

  /// Checks whether the user currently has a valid Google session with Drive headers.
  Future<bool> hasDriveAccess() async {
    if (!isPlatformSupported) return false;
    try {
      final account = _googleSignIn.currentUser ?? await signInSilently();
      if (account == null) return false;
      final headers = await account.authHeaders;
      return headers['Authorization']?.isNotEmpty == true;
    } catch (e) {
      Log.d('hasDriveAccess check: $e', label: 'GoogleAuth');
      return false;
    }
  }

  /// Prompts the user to sign in (if needed) and grant Google Drive file access.
  Future<bool> requestDriveAccess() async {
    if (!isPlatformSupported) return false;
    try {
      GoogleSignInAccount? account =
          _googleSignIn.currentUser ?? await signInSilently();
      account ??= await signIn();
      if (account == null) return false;

      try {
        final granted = await _googleSignIn.requestScopes(
          const [GoogleOAuthConfig.driveFileScope],
        );
        if (!granted) return false;
      } on UnimplementedError {
        // Scopes were requested during signIn()
      }

      final headers = await getAuthHeaders();
      return headers != null && headers['Authorization']?.isNotEmpty == true;
    } on GoogleAuthException {
      rethrow;
    } catch (e, st) {
      Log.e('requestDriveAccess failed: $e\n$st', label: 'GoogleAuth');
      return false;
    }
  }

  /// Returns valid OAuth `Authorization: Bearer ...` headers for Google Drive API.
  Future<Map<String, String>?> getAuthHeaders({bool forceRefresh = false}) async {
    if (!isPlatformSupported) return null;
    try {
      GoogleSignInAccount? account =
          _googleSignIn.currentUser ?? await signInSilently();
      if (account == null) return null;

      if (forceRefresh) {
        final prevHeaders = await account.authHeaders;
        final authHeader = prevHeaders['Authorization'];
        if (authHeader != null && authHeader.startsWith('Bearer ')) {
          final oldToken = authHeader.substring('Bearer '.length).trim();
          await account.clearAuthCache();
          Log.d('Cleared cached Google OAuth token (${oldToken.length} chars)',
              label: 'GoogleAuth');
        }
        account = await signInSilently() ?? _googleSignIn.currentUser;
      }

      return await account?.authHeaders;
    } catch (e, st) {
      Log.e('getAuthHeaders failed: $e\n$st', label: 'GoogleAuth');
      return null;
    }
  }

  GoogleAuthException _mapPlatformException(PlatformException e) {
    final msg = '${e.code} ${e.message ?? ''} ${e.details ?? ''}'.toLowerCase();

    if (e.code == GoogleSignIn.kSignInCanceledError ||
        msg.contains('canceled') ||
        msg.contains('cancelled') ||
        msg.contains('12501')) {
      return GoogleAuthException(
        kind: GoogleAuthErrorKind.cancelled,
        technicalDetails: '${e.code}: ${e.message}',
      );
    }

    if (e.code == GoogleSignIn.kNetworkError ||
        msg.contains('network_error') ||
        msg.contains('7:')) {
      return GoogleAuthException(
        kind: GoogleAuthErrorKind.network,
        technicalDetails: '${e.code}: ${e.message}',
      );
    }

    // ApiException: 10 (DEVELOPER_ERROR) or 12500 -> missing SHA-1 / OAuth client in GCP/Firebase
    if (msg.contains('10:') ||
        msg.contains('apiexception: 10') ||
        msg.contains('developer_error') ||
        msg.contains('12500') ||
        msg.contains('sign_in_failed')) {
      return GoogleAuthException(
        kind: GoogleAuthErrorKind.oauthConfiguration,
        technicalDetails: '${e.code}: ${e.message}',
      );
    }

    return GoogleAuthException(
      kind: GoogleAuthErrorKind.unknown,
      technicalDetails: '${e.code}: ${e.message}',
    );
  }
}

final googleAuthServiceProvider = Provider<GoogleAuthService>((ref) {
  return GoogleAuthService();
});

class GoogleAuthState {
  final GoogleSignInAccount? account;
  final bool isLoading;
  final GoogleAuthException? lastError;

  const GoogleAuthState({
    this.account,
    this.isLoading = false,
    this.lastError,
  });

  bool get isSignedIn => account != null;
  String? get email => account?.email;
  String? get displayName => account?.displayName;
  String? get photoUrl => account?.photoUrl;

  GoogleAuthState copyWith({
    GoogleSignInAccount? account,
    bool clearAccount = false,
    bool? isLoading,
    GoogleAuthException? lastError,
    bool clearError = false,
  }) {
    return GoogleAuthState(
      account: clearAccount ? null : (account ?? this.account),
      isLoading: isLoading ?? this.isLoading,
      lastError: clearError ? null : (lastError ?? this.lastError),
    );
  }
}

final googleAuthProvider =
    NotifierProvider<GoogleAuthNotifier, GoogleAuthState>(
  GoogleAuthNotifier.new,
);

class GoogleAuthNotifier extends Notifier<GoogleAuthState> {
  StreamSubscription<GoogleSignInAccount?>? _sub;

  @override
  GoogleAuthState build() {
    final service = ref.watch(googleAuthServiceProvider);

    _sub?.cancel();
    _sub = service.onCurrentUserChanged.listen((account) {
      state = state.copyWith(
        account: account,
        clearAccount: account == null,
        isLoading: false,
      );
    });

    ref.onDispose(() {
      _sub?.cancel();
    });

    // Warm up existing Google session silently in background
    unawaited(_restoreSilentSession(service));

    return GoogleAuthState(account: service.currentUser);
  }

  Future<void> _restoreSilentSession(GoogleAuthService service) async {
    final account = await service.signInSilently();
    if (account != null) {
      state = state.copyWith(account: account, clearError: true);
    }
  }

  Future<GoogleSignInAccount?> signIn({
    void Function(GoogleSignInAccount account)? onSuccess,
    void Function(GoogleAuthException error)? onError,
    VoidCallback? onCanceled,
  }) async {
    final service = ref.read(googleAuthServiceProvider);
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final account = await service.signIn();
      if (account == null) {
        state = state.copyWith(isLoading: false);
        onCanceled?.call();
        return null;
      }

      state = state.copyWith(
        account: account,
        isLoading: false,
        clearError: true,
      );
      onSuccess?.call(account);
      return account;
    } on GoogleAuthException catch (e) {
      if (e.kind == GoogleAuthErrorKind.cancelled) {
        state = state.copyWith(isLoading: false);
        onCanceled?.call();
        return null;
      }
      state = state.copyWith(isLoading: false, lastError: e);
      onError?.call(e);
      return null;
    }
  }

  Future<void> signOut() async {
    final service = ref.read(googleAuthServiceProvider);
    state = state.copyWith(isLoading: true, clearError: true);
    await service.signOut();
    state = const GoogleAuthState();
  }

  Future<GoogleSignInAccount?> switchAccount() async {
    final service = ref.read(googleAuthServiceProvider);
    state = state.copyWith(isLoading: true, clearError: true);
    await service.disconnect();
    state = const GoogleAuthState();
    return signIn();
  }
}
