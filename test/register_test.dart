import 'package:dinflow_app/core/config/app_config.dart';
import 'package:dinflow_app/features/auth/pages/register_page.dart';
import 'package:dinflow_app/features/auth/providers/auth_provider.dart';
import 'package:dinflow_app/repositories/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuth extends AuthRepository {
  Map<String, dynamic>? sent;

  @override
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required Map<String, dynamic> metadata,
  }) async {
    sent = metadata;
    throw const AuthException('parou aqui');
  }
}

void main() {
  testWidgets('cadastro exige WhatsApp completo e aceite dos termos', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1000, 2600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final repo = _FakeAuth();
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(authRepository: repo),
        child: const MaterialApp(home: RegisterPage()),
      ),
    );

    Finder field(String label) => find.widgetWithText(TextFormField, label);
    final submit = find.widgetWithText(FilledButton, 'Criar conta');
    await tester.enterText(field('Nome completo'), 'Ana');
    await tester.enterText(field('Email'), 'a@b.c');
    await tester.enterText(field('WhatsApp'), '99999-9999');
    await tester.enterText(field('Senha'), 'segredo');
    await tester.enterText(field('Confirmar senha'), 'segredo');
    await tester.tap(submit);
    await tester.pump();
    expect(find.text('Informe o número completo, com DDD.'), findsOneWidget);
    expect(find.text('Marque o aceite para criar a conta.'), findsOneWidget);
    expect(repo.sent, isNull);

    await tester.enterText(field('WhatsApp'), '(11) 99999-9999');
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    expect(find.text('Marque o aceite para criar a conta.'), findsNothing);
    await tester.tap(submit);
    await tester.pump();
    expect(repo.sent?['whatsapp'], '5511999999999');
    expect(repo.sent?['terms_version'], AppConfig.legalVersion);
    expect(DateTime.parse(repo.sent?['terms_accepted_at'] as String), isNotNull);
    await tester.pumpAndSettle();
  });
}
