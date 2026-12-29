import 'package:dinflow_app/features/auth/pages/two_factor_page.dart';
import 'package:dinflow_app/features/auth/providers/auth_provider.dart';
import 'package:dinflow_app/models/profile.dart';
import 'package:dinflow_app/models/subscription.dart' as app;
import 'package:dinflow_app/repositories/auth_repository.dart';
import 'package:dinflow_app/repositories/profile_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuth extends AuthRepository {
  String provider = 'email';

  @override
  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) async => AuthResponse(
    user: User(
      id: 'u1',
      appMetadata: {'provider': provider},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-01-01',
    ),
  );

  @override
  Future<bool> verifyTwoFactor(String code) async => code == '123456';

  @override
  Future<void> signOut({bool everywhere = false}) async {}
}

class _FakeProfiles extends ProfileRepository {
  _FakeProfiles({this.twoFactor = true, this.whatsapp});

  final bool twoFactor;
  final String? whatsapp;

  @override
  Future<Profile?> fetchProfile(String userId) async => Profile(
    id: userId,
    email: 'a@b.c',
    twoFactorEnabled: twoFactor,
    whatsapp: whatsapp,
  );

  @override
  Future<app.Subscription?> fetchLatestSubscription(String userId) async =>
      null;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('duas etapas: só libera com o código certo e volta ao sair', (
    tester,
  ) async {
    final auth = AuthProvider(
      authRepository: _FakeAuth(),
      profileRepository: _FakeProfiles(),
    );
    await auth.login('a@b.c', 'x');
    expect(auth.isAuthenticated, isTrue);
    expect(auth.twoFactorPending, isTrue);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: auth,
        child: const MaterialApp(home: TwoFactorPage()),
      ),
    );
    await tester.enterText(find.byType(TextField), '000000');
    await tester.tap(find.text('Confirmar'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Código inválido'), findsOneWidget);
    expect(auth.twoFactorPending, isTrue);

    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('Confirmar'));
    await tester.pump();
    await tester.pump();
    expect(auth.twoFactorPending, isFalse);

    await auth.logout();
    await auth.login('a@b.c', 'x');
    expect(auth.twoFactorPending, isTrue);
  });

  test('WhatsApp é pedido só a quem entrou com o Google sem número', () async {
    Future<bool> needs(String provider, String? whatsapp) async {
      final auth = AuthProvider(
        authRepository: _FakeAuth()..provider = provider,
        profileRepository: _FakeProfiles(twoFactor: false, whatsapp: whatsapp),
      );
      await auth.login('a@b.c', 'x');
      return auth.needsWhatsapp;
    }

    expect(await needs('google', null), isTrue);
    expect(await needs('google', '5511999999999'), isFalse);
    expect(await needs('email', null), isFalse);
  });
}
