import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_config.dart';
import '../../../core/services/biometric_service.dart';
import '../../../models/global_settings.dart';
import '../../../models/plan_access.dart';
import '../../../models/profile.dart';
import '../../../models/subscription.dart';
import '../../../repositories/auth_repository.dart';
import '../../../repositories/plan_access_repository.dart';
import '../../../repositories/profile_repository.dart';
import '../../../repositories/settings_repository.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

/// Chave local onde o usuário opta pelo desbloqueio biométrico.
const String _biometricPrefKey = 'dinflow_biometric_enabled';

/// Id de quem já informou o código das duas etapas neste aparelho.
const String _twoFactorPrefKey = 'dinflow_two_factor_ok';

/// Estado global de sessão, perfil, assinatura e configurações globais.
///
/// Espelha o `SimpleAuthContext` do webapp, porém simplificado para o app.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    AuthRepository? authRepository,
    ProfileRepository? profileRepository,
    SettingsRepository? settingsRepository,
    PlanAccessRepository? planAccessRepository,
    BiometricService? biometricService,
  })  : _auth = authRepository ?? AuthRepository(),
        _profiles = profileRepository ?? ProfileRepository(),
        _settings = settingsRepository ?? SettingsRepository(),
        _planAccessRepo = planAccessRepository ?? PlanAccessRepository(),
        _biometrics = biometricService ?? BiometricService();

  final AuthRepository _auth;
  final ProfileRepository _profiles;
  final SettingsRepository _settings;
  final PlanAccessRepository _planAccessRepo;
  final BiometricService _biometrics;

  StreamSubscription<AuthState>? _authSubscription;

  AuthStatus _status = AuthStatus.unknown;
  User? _user;
  Profile? _profile;
  Subscription? _subscription;
  PlanAccess? _planAccess;
  GlobalSettings _globalSettings = const GlobalSettings();
  bool _busy = false;
  String? _errorMessage;
  bool _biometricEnabled = false;
  bool _biometricPending = false;
  String? _twoFactorVerifiedId;

  AuthStatus get status => _status;
  User? get user => _user;
  Profile? get profile => _profile;
  Subscription? get subscription => _subscription;

  /// Acesso efetivo (plano pago ativo ou plano gratuito de fallback).
  PlanAccess? get planAccess => _planAccess;
  GlobalSettings get globalSettings => _globalSettings;
  bool get busy => _busy;
  String? get errorMessage => _errorMessage;

  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isInitializing => _status == AuthStatus.unknown;

  /// Se o usuário ativou o desbloqueio biométrico neste dispositivo.
  bool get biometricEnabled => _biometricEnabled;

  /// Se uma sessão restaurada ainda aguarda a confirmação biométrica.
  bool get biometricPending => _biometricPending;

  /// Se falta informar o código das duas etapas neste aparelho.
  bool get twoFactorPending =>
      (_profile?.twoFactorEnabled ?? false) && _twoFactorVerifiedId != _user?.id;

  /// Quem entra com o Google não informa o WhatsApp no cadastro.
  bool get needsWhatsapp {
    final profile = _profile;
    if (profile == null || profile.isSuperadmin) return false;
    return (profile.whatsapp ?? '').isEmpty &&
        _user?.appMetadata['provider'] == 'google';
  }

  /// Se a conta possui senha (email) e pode alterá-la pelo app.
  ///
  /// Contas criadas exclusivamente por OAuth (Google/Apple) não possuem senha,
  /// então o card de troca de senha fica oculto nessas contas.
  bool get hasPasswordAuth {
    final metadata = _user?.appMetadata;
    final providers = (metadata?['providers'] as List?)?.cast<String>();
    if (providers != null && providers.isNotEmpty) return providers.contains('email');
    final provider = metadata?['provider'] as String?;
    return provider == null || provider == 'email';
  }

  String get displayName => _profile?.displayName ?? _user?.email ?? 'Usuário';

  Future<void> init() async {
    await _loadGlobalSettings();
    await _loadBiometricPreference();
    await _loadTwoFactorVerified();

    final session = _auth.currentSession;
    _user = session?.user;
    if (_user != null) {
      await _loadProfileAndSubscription(_user!.id);
      _status = AuthStatus.authenticated;
      // Sessão restaurada no cold start: exige biometria quando habilitada.
      _biometricPending = _biometricEnabled;
    } else {
      _status = AuthStatus.unauthenticated;
      _biometricPending = false;
    }
    notifyListeners();

    _authSubscription = _auth.onAuthStateChange.listen((state) async {
      final session = state.session;
      if (session == null) {
        _user = null;
        _profile = null;
        _subscription = null;
        _planAccess = null;
        _status = AuthStatus.unauthenticated;
        await _setTwoFactorVerified(null);
        notifyListeners();
        return;
      }
      final isNewUser = _user?.id != session.user.id;
      _user = session.user;
      if (isNewUser || _profile == null) {
        await _ensureProfile(session.user);
        await _loadProfileAndSubscription(session.user.id);
      }
      _status = AuthStatus.authenticated;
      notifyListeners();
    });
  }

  /// Login social (Google/Apple) via navegador e deep link.
  Future<bool> signInWithOAuth(OAuthProvider provider) async {
    _busy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _auth.signInWithOAuth(
        provider,
        redirectTo: AppConfig.oauthRedirectUrl,
      );
      _busy = false;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Não foi possível iniciar o login social.';
      _busy = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      _user = response.user;
      if (_user != null) {
        await _ensureProfile(_user!);
        await _loadProfileAndSubscription(_user!.id);
      }
      _status = AuthStatus.authenticated;
      _busy = false;
      notifyListeners();
      return true;
    } on AuthException catch (error) {
      _errorMessage = _translateAuthError(error.message);
      _busy = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Ocorreu um erro inesperado. Tente novamente.';
      _busy = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String? whatsapp,
    String? country,
  }) async {
    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _auth.signUp(
        email: email.trim(),
        password: password,
        metadata: {
          'name': name,
          // O cadastro só envia depois do aceite; aqui fica o registro dele.
          'terms_accepted_at': DateTime.now().toUtc().toIso8601String(),
          'terms_version': AppConfig.legalVersion,
          if (whatsapp != null && whatsapp.isNotEmpty) 'whatsapp': whatsapp,
          if (country != null && country.isNotEmpty) 'country': country,
        },
      );
      _user = response.user;
      if (_user != null) {
        await _ensureProfile(_user!);
        if (response.session != null) {
          await _loadProfileAndSubscription(_user!.id);
          _status = AuthStatus.authenticated;
        }
      }
      _busy = false;
      notifyListeners();
      return true;
    } on AuthException catch (error) {
      _errorMessage = _translateAuthError(error.message);
      _busy = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Não foi possível criar a conta. Tente novamente.';
      _busy = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    _busy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _auth.sendPasswordResetEmail(email.trim());
      _busy = false;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Não foi possível enviar o email. Verifique o endereço.';
      _busy = false;
      notifyListeners();
      return false;
    }
  }

  /// Reautentica o usuário (usado para confirmar ações sensíveis).
  Future<bool> verifyPassword(String password) async {
    final email = _user?.email;
    if (email == null) return false;
    try {
      await _auth.signInWithPassword(email: email, password: password);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> changePassword(String newPassword) async {
    _busy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _auth.updatePassword(newPassword);
      _busy = false;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Não foi possível alterar a senha. Tente novamente.';
      _busy = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> updateProfile(Map<String, dynamic> values) async {
    final current = _user;
    if (current == null) return;
    await _profiles.updateProfile(current.id, values);
    await refresh();
  }

  /// Envia um novo avatar e atualiza o perfil do usuário.
  Future<void> uploadAvatar({
    required Uint8List bytes,
    required String extension,
  }) async {
    final current = _user;
    if (current == null) return;
    final url = await _profiles.uploadAvatar(
      userId: current.id,
      bytes: bytes,
      extension: extension,
    );
    await _profiles.updateProfile(current.id, {'avatar_url': url});
    await refresh();
  }

  /// Confere o código das duas etapas e libera a conta neste aparelho.
  Future<bool> verifyTwoFactor(String code) async {
    final ok = await _auth.verifyTwoFactor(code);
    if (ok) await confirmTwoFactor();
    return ok;
  }

  /// Registra que o código acabou de ser informado neste aparelho.
  Future<void> confirmTwoFactor() async {
    await _setTwoFactorVerified(_user?.id);
    notifyListeners();
  }

  Future<void> logout({bool everywhere = false}) async {
    await _auth.signOut(everywhere: everywhere);
    await _setTwoFactorVerified(null);
    _user = null;
    _profile = null;
    _subscription = null;
    _planAccess = null;
    _status = AuthStatus.unauthenticated;
    _biometricPending = false;
    notifyListeners();
  }

  Future<void> refresh() async {
    if (_user == null) return;
    await _loadProfileAndSubscription(_user!.id);
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  /// Habilita a exigência de biometria ao reabrir o app com sessão salva.
  ///
  /// Antes de ativar, pede uma confirmação biométrica real para garantir que o
  /// sensor do aparelho funciona. Retorna `false` se o dispositivo não oferecer
  /// biometria disponível ou se a confirmação falhar/cancelar.
  Future<bool> enableBiometric() async {
    final supported = await _biometrics.isSupported();
    if (!supported) return false;
    final confirmed = await _biometrics.authenticate(
      reason: 'Confirme sua identidade para ativar o desbloqueio biométrico',
    );
    if (!confirmed) return false;
    _biometricEnabled = true;
    await _saveBiometricPreference(true);
    notifyListeners();
    return true;
  }

  Future<void> disableBiometric() async {
    _biometricEnabled = false;
    _biometricPending = false;
    await _saveBiometricPreference(false);
    notifyListeners();
  }

  /// Solicita a autenticação biométrica e libera o app quando confirmada.
  Future<bool> unlockBiometric() async {
    final ok = await _biometrics.authenticate();
    if (ok) {
      _biometricPending = false;
      notifyListeners();
    }
    return ok;
  }

  Future<void> _loadTwoFactorVerified() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _twoFactorVerifiedId = prefs.getString(_twoFactorPrefKey);
    } catch (_) {
      _twoFactorVerifiedId = null;
    }
  }

  Future<void> _setTwoFactorVerified(String? userId) async {
    if (_twoFactorVerifiedId == userId) return;
    _twoFactorVerifiedId = userId;
    final prefs = await SharedPreferences.getInstance();
    if (userId == null) {
      await prefs.remove(_twoFactorPrefKey);
    } else {
      await prefs.setString(_twoFactorPrefKey, userId);
    }
  }

  Future<void> _loadBiometricPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _biometricEnabled = prefs.getBool(_biometricPrefKey) ?? false;
    } catch (_) {
      _biometricEnabled = false;
    }
  }

  Future<void> _saveBiometricPreference(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_biometricPrefKey, value);
  }

  Future<void> _loadGlobalSettings() async {
    try {
      final settings = await _settings.fetchGlobalSettings();
      if (settings != null) _globalSettings = settings;
    } catch (_) {
      // Mantém os valores padrão caso a leitura falhe.
    }
  }

  Future<void> _loadProfileAndSubscription(String userId) async {
    try {
      final results = await Future.wait([
        _profiles.fetchProfile(userId),
        _profiles.fetchLatestSubscription(userId),
      ]);
      _profile = results[0] as Profile?;
      _subscription = results[1] as Subscription?;
    } catch (_) {
      _profile = null;
      _subscription = null;
    }

    // Acesso efetivo (plano ativo ou gratuito). Falha silenciosa para não
    // derrubar o perfil caso a coluna ainda não exista em produção.
    try {
      _planAccess = await _planAccessRepo.fetchEffectiveAccess(
        userId,
        subscriptionActive: _profile?.isSubscriptionActive ?? false,
      );
    } catch (_) {
      _planAccess = null;
    }
  }

  Future<void> _ensureProfile(User user) async {
    final existing = await _profiles.fetchProfile(user.id);
    if (existing != null) return;

    final name = (user.userMetadata?['name'] as String?) ??
        (user.userMetadata?['full_name'] as String?) ??
        user.email ??
        'Usuário';
    final trialDays = _globalSettings.trialEnabled ? _globalSettings.trialDays : 0;

    try {
      await _auth.createProfileForUser(
        userId: user.id,
        email: user.email ?? '',
        name: name,
        trialDays: trialDays,
      );
    } catch (_) {
      try {
        await _profiles.insertProfile(
          userId: user.id,
          email: user.email ?? '',
          name: name,
          trialEnabled: _globalSettings.trialEnabled,
          trialDays: _globalSettings.trialDays,
        );
      } catch (_) {
        // Sem perfil criado; a próxima leitura tenta novamente.
      }
    }
  }

  String _translateAuthError(String message) {
    final normalized = message.toLowerCase();
    if (normalized.contains('invalid login credentials')) {
      return 'Email ou senha inválidos.';
    }
    if (normalized.contains('email not confirmed')) {
      return 'Confirme seu email antes de entrar.';
    }
    if (normalized.contains('too many requests')) {
      return 'Muitas tentativas. Aguarde alguns instantes.';
    }
    return message;
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
