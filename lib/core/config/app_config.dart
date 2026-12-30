/// Configuração central do aplicativo DinFlow.
///
/// Os valores padrão são as chaves públicas já publicadas no bundle web do
/// DinFlow (protegidas por RLS). Podem ser sobrescritos no build com
/// `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`.
library;

import 'package:supabase_flutter/supabase_flutter.dart' show OAuthProvider;

class AppConfig {
  const AppConfig._();

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://vqdhhoicxnvkpgwvipom.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZxZGhob2ljeG52a3Bnd3ZpcG9tIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTc3OTUxNDAsImV4cCI6MjA3MzM3MTE0MH0.w4YttVmNha_V57cwOP6vzKc47uJ8FLxhYqpkRcoejNI',
  );

  static const String appName = 'DinFlow';

  /// Igual ao `version` do pubspec.yaml (conferido em test/version_test.dart).
  static const String appVersion = '1.1.0';

  /// Versão publicada nas lojas: não mostra preços, planos nem links de
  /// pagamento, que as regras do Google Play e da App Store restringem.
  /// Ative com `--dart-define=STORE_BUILD=true`.
  static const bool storeBuild = bool.fromEnvironment('STORE_BUILD');

  static const String authStorageKey = 'dinflow-auth-token';
  static const String supportEmail = 'suporte@dinflow.com.br';

  /// URL pública do webapp (usada em links de indicação/afiliados).
  static const String webAppUrl = String.fromEnvironment(
    'WEB_APP_URL',
    defaultValue: 'https://dinflow.com.br',
  );

  /// Data da versão dos Termos e da Política publicada no site
  /// (`LEGAL_VERSION` em LegalLinks.tsx).
  static const String legalVersion = '2026-12-29';

  static const String avatarsBucket = 'avatars';
  static const String logosBucket = 'logos';

  /// Deep link usado no retorno do OAuth (Google/Apple).
  /// Deve estar cadastrado em Supabase Auth > URL Configuration.
  static const String oauthRedirectUrl = 'io.dinflow.app://login-callback';

  /// Provedores OAuth exibidos no login/registro — espelha o webapp
  /// (`VITE_GOOGLE_OAUTH_ENABLED` / `VITE_APPLE_OAUTH_ENABLED`), onde o login
  /// com Apple está desabilitado hoje.
  static const List<OAuthProvider> enabledOAuthProviders = [
    OAuthProvider.google,
  ];

  // ==========================================================================
  // Open Finance (módulo isolado e opcional)
  // Desativado por padrão. Ative com:
  //   --dart-define=OPEN_FINANCE_ENABLED=true
  // A autoridade real permanece sendo a flag do backend (OPEN_FINANCE_ENABLED
  // nos Secrets das Edge Functions).
  // ==========================================================================
  static const bool openFinanceEnabled = bool.fromEnvironment(
    'OPEN_FINANCE_ENABLED',
    defaultValue: false,
  );

  static const String openFinanceProvider = String.fromEnvironment(
    'OPEN_FINANCE_PROVIDER',
    defaultValue: 'pluggy',
  );

  /// Sandbox por padrão; produção apenas após validar todos os fluxos.
  static const bool openFinanceSandbox = bool.fromEnvironment(
    'OPEN_FINANCE_SANDBOX',
    defaultValue: true,
  );
}
