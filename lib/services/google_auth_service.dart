import 'package:google_sign_in/google_sign_in.dart';

typedef GoogleAuthCredentials = ({
  String idToken,
  String email,
  String? displayName,
});

class GoogleAuthService {
  static const String _serverClientId =
      '106196317869-qp3seke428e53ma7untvphffs12qrg41.apps.googleusercontent.com';
  static Future<void>? _initialization;

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  Future<GoogleAuthCredentials?> signIn() async {
    await (_initialization ??= _googleSignIn.initialize(
      serverClientId: _serverClientId,
    ));

    if (!_googleSignIn.supportsAuthenticate()) {
      throw UnsupportedError(
        'La connexion Google par bouton personnalisé n’est pas disponible sur cette plateforme.',
      );
    }

    try {
      final account = await _googleSignIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw StateError("Google n'a pas fourni de jeton d'identité.");
      }

      return (
        idToken: idToken,
        email: account.email,
        displayName: account.displayName,
      );
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      rethrow;
    }
  }
}
