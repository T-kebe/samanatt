// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:samanatt_mobile/main.dart';
import 'package:samanatt_mobile/models/tontine.dart';
import 'package:samanatt_mobile/models/utilisateur.dart';
import 'package:samanatt_mobile/providers/tontine_provider.dart';
import 'package:samanatt_mobile/theme/app_sizes.dart';
import 'package:samanatt_mobile/widgets/auth/google_logo_icon.dart';
import 'package:samanatt_mobile/screens/splash_screen.dart';
import 'package:samanatt_mobile/widgets/common/samanatt_brand_logo.dart';

void main() {
  testWidgets('splash displays the brand and opens the login screen', (
    WidgetTester tester,
  ) async {
    final provider = _FakeTontineProvider(autoLogin: false);
    await tester.pumpWidget(
      ChangeNotifierProvider<TontineProvider>(
        create: (_) => provider,
        child: const SamaNattApp(),
      ),
    );

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(SamanattBrandLogo), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pumpAndSettle();

    expect(find.text('Bon retour 👋'), findsOneWidget);
  });

  testWidgets('Google login button uses the larger logo and opens HomeScreen', (
    WidgetTester tester,
  ) async {
    final provider = _FakeTontineProvider(
      autoLogin: false,
      googleLoginSucceeds: true,
    );
    await _pumpSamaNattApp(tester, provider);

    final logo = tester.widget<GoogleLogoIcon>(find.byType(GoogleLogoIcon));
    expect(logo.size, 26.0);
    expect(AppSizes.googleLogoSize, 26.0);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -180),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuer avec Google'));
    await tester.pumpAndSettle();

    expect(find.text('Bonjour, Google User'), findsOneWidget);
  });

  testWidgets('registration with auto-login opens HomeScreen', (
    WidgetTester tester,
  ) async {
    final provider = _FakeTontineProvider(autoLogin: true);
    await _pumpSamaNattApp(tester, provider);

    await _submitRegistration(tester);

    expect(find.text('Nouvelle Tontine'), findsOneWidget);
    expect(find.text('Bon retour 👋'), findsNothing);
  });

  testWidgets('registration without auto-login returns to login with success', (
    WidgetTester tester,
  ) async {
    final provider = _FakeTontineProvider(autoLogin: false);
    await _pumpSamaNattApp(tester, provider);

    await _submitRegistration(tester);

    expect(find.text('Bon retour 👋'), findsOneWidget);
    expect(find.text('Compte créé avec succès'), findsOneWidget);
  });

  testWidgets('logout clears user data and returns to login', (
    WidgetTester tester,
  ) async {
    final provider = _FakeTontineProvider(
      autoLogin: false,
      initialUser: Utilisateur(
        id: 7,
        nomComplet: 'Awa Ndiaye',
        telephone: '+221771234567',
      ),
    );
    provider.tontines.add(
      Tontine(
        nomTontine: 'Tontine test',
        montantCotisation: 1000,
        frequence: 'MENSUEL',
        participations: [],
      ),
    );
    await _pumpSamaNattApp(tester, provider);

    expect(find.text('Bonjour, Awa Ndiaye'), findsOneWidget);
    expect(provider.tontines, hasLength(1));
    await tester.tap(find.byTooltip('Déconnexion'));
    await tester.pumpAndSettle();

    expect(find.text('Bon retour 👋'), findsOneWidget);
    expect(provider.utilisateurConnecte, isNull);
    expect(provider.tontines, isEmpty);
  });

  testWidgets('profile shows user details and confirms logout', (
    WidgetTester tester,
  ) async {
    final provider = _FakeTontineProvider(
      autoLogin: false,
      initialUser: Utilisateur(
        id: 7,
        nomComplet: 'Awa Ndiaye',
        telephone: '+221771234567',
      ),
    );
    provider.tontines.add(
      Tontine(
        nomTontine: 'Tontine test',
        montantCotisation: 1000,
        frequence: 'MENSUEL',
        participations: [],
      ),
    );
    await _pumpSamaNattApp(tester, provider);

    await tester.tap(find.byTooltip('Ouvrir mon profil'));
    await tester.pumpAndSettle();

    expect(find.text('Mon profil'), findsOneWidget);
    expect(find.text('AN'), findsOneWidget);
    expect(find.text('Awa Ndiaye'), findsOneWidget);
    expect(find.text('+221 77 123 45 67'), findsOneWidget);
    expect(find.text('Organisateur'), findsOneWidget);
    expect(find.text('Tontines actives'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, -160));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Se déconnecter').first);
    await tester.pumpAndSettle();
    expect(find.text('Confirmer la déconnexion'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Se déconnecter'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bon retour 👋'), findsOneWidget);
    expect(provider.utilisateurConnecte, isNull);
    expect(provider.tontines, isEmpty);
  });

  testWidgets('profile lets a Google user complete a phone number', (
    WidgetTester tester,
  ) async {
    final provider = _FakeTontineProvider(
      autoLogin: false,
      googleSessionAvailable: true,
      initialUser: Utilisateur(
        id: 9,
        nomComplet: 'Google User',
        telephone: 'GOOGLE_ab12cd34ef56',
      ),
    );
    await _pumpSamaNattApp(tester, provider);

    await tester.tap(find.byTooltip('Ouvrir mon profil'));
    await tester.pumpAndSettle();
    expect(find.text('Numéro non renseigné'), findsOneWidget);

    final phoneField = find.byType(TextFormField).last;
    await tester.ensureVisible(phoneField);
    await tester.enterText(phoneField, '771234567');
    await tester.ensureVisible(find.text('Enregistrer mon numéro'));
    await tester.tap(find.text('Enregistrer mon numéro'));
    await tester.pumpAndSettle();

    expect(provider.utilisateurConnecte?.telephone, '+221771234567');
    expect(find.text('+221 77 123 45 67'), findsOneWidget);
    expect(find.text('Numéro non renseigné'), findsNothing);
  });
}

Future<void> _pumpSamaNattApp(
  WidgetTester tester,
  TontineProvider provider,
) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<TontineProvider>(
      create: (_) => provider,
      child: const SamaNattApp(),
    ),
  );
  await tester.pump(const Duration(milliseconds: 1800));
  await tester.pumpAndSettle();
}

Future<void> _submitRegistration(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Créer un compte'));
  await tester.tap(find.text('Créer un compte'));
  await tester.pumpAndSettle();

  final fields = find.byType(TextFormField);
  final values = [
    'Fallou Ndiaye',
    '771234567',
    'motdepasse123',
    'motdepasse123',
  ];
  for (var index = 0; index < values.length; index++) {
    final field = fields.at(index);
    await tester.ensureVisible(field);
    await tester.enterText(field, values[index]);
  }
  await tester.ensureVisible(find.byType(Checkbox));
  await tester.tap(find.byType(Checkbox));
  await tester.pump();
  await tester.ensureVisible(find.text('Créer mon compte'));
  await tester.tap(find.text('Créer mon compte'));
  await tester.pumpAndSettle();
}

class _FakeTontineProvider extends TontineProvider {
  _FakeTontineProvider({
    required this.autoLogin,
    this.googleLoginSucceeds = false,
    this.googleSessionAvailable = false,
    Utilisateur? initialUser,
  }) : _currentUser = initialUser;

  final bool autoLogin;
  final bool googleLoginSucceeds;
  final bool googleSessionAvailable;
  Utilisateur? _currentUser;

  @override
  Utilisateur? get utilisateurConnecte => _currentUser;

  @override
  bool get hasGoogleSession => googleSessionAvailable;

  @override
  void logout() {
    _currentUser = null;
    super.logout();
  }

  @override
  Future<bool> register({
    required String nomComplet,
    required String telephone,
    required String motDePasse,
  }) async {
    if (autoLogin) {
      _currentUser = Utilisateur(
        id: 1,
        nomComplet: nomComplet,
        telephone: telephone,
      );
    }
    notifyListeners();
    return true;
  }

  @override
  Future<void> chargerTontines(int utilisateurId) async {}

  @override
  Future<bool> loginWithGoogle() async {
    if (!googleLoginSucceeds) {
      return false;
    }
    _currentUser = Utilisateur(id: 8, nomComplet: 'Google User', telephone: '');
    notifyListeners();
    return true;
  }

  @override
  Future<bool> updateTelephone(String telephone) async {
    final user = _currentUser;
    if (user == null) {
      return false;
    }
    _currentUser = Utilisateur(
      id: user.id,
      nomComplet: user.nomComplet,
      telephone: telephone,
      email: user.email,
      role: user.role,
    );
    notifyListeners();
    return true;
  }
}
