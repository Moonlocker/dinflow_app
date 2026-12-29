import 'package:supabase_flutter/supabase_flutter.dart';

/// Ações sensíveis sobre os dados da conta do usuário.
class AccountRepository {
  SupabaseClient get _client => Supabase.instance.client;

  /// Remove transações, pagamentos de contas e metas do usuário.
  Future<void> resetFinancialData(String userId) async {
    await Future.wait([
      _client.from('transactions').delete().eq('user_id', userId),
      _client.from('bill_payments').delete().eq('user_id', userId),
      _client.from('goals').delete().eq('user_id', userId),
    ]);
  }

  /// Exclui a conta de quem está logado: cobrança, login e dados.
  ///
  /// Quem tem senha confirma com ela; quem entra só com o Google, com a
  /// palavra EXCLUIR. Devolve a mensagem de erro, ou nulo se deu certo.
  Future<String?> deleteAccount({String? password, String? confirm}) async {
    const fallback = 'Verifique sua conexão e tente de novo.';
    try {
      await _client.functions.invoke(
        'delete-account',
        body: {'password': ?password, 'confirm': ?confirm},
      );
      return null;
    } on FunctionException catch (error) {
      final details = error.details;
      return details is Map ? '${details['error'] ?? fallback}' : fallback;
    } catch (_) {
      return fallback;
    }
  }
}
