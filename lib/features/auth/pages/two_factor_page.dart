import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../widgets/brand_logo.dart';
import '../providers/auth_provider.dart';

/// Pede o código do aplicativo autenticador antes de abrir a conta.
class TwoFactorPage extends StatefulWidget {
  const TwoFactorPage({super.key});

  @override
  State<TwoFactorPage> createState() => _TwoFactorPageState();
}

class _TwoFactorPageState extends State<TwoFactorPage> {
  final _codeController = TextEditingController();
  bool _checking = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_checking) return;
    if (_codeController.text.length != 6) {
      setState(() => _error = 'Digite os 6 números do código.');
      return;
    }
    setState(() {
      _checking = true;
      _error = null;
    });
    String? error;
    try {
      final ok = await context.read<AuthProvider>().verifyTwoFactor(
        _codeController.text,
      );
      if (!ok) {
        error = 'Código inválido. Após 5 erros, aguarde 10 minutos.';
      }
    } catch (_) {
      error = 'Não foi possível conferir o código. Verifique sua conexão.';
    }
    if (!mounted) return;
    setState(() {
      _checking = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: BrandLogo(height: 56)),
                  const SizedBox(height: 24),
                  Text(
                    'Verificação em duas etapas',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Digite o código de 6 números do seu aplicativo autenticador.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _codeController,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    autofillHints: const [AutofillHints.oneTimeCode],
                    onSubmitted: (_) => _verify(),
                    decoration: InputDecoration(
                      labelText: 'Código',
                      errorText: _error,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _checking ? null : _verify,
                    child: Text(_checking ? 'Conferindo…' : 'Confirmar'),
                  ),
                  TextButton(
                    onPressed: () => context.read<AuthProvider>().logout(),
                    child: const Text('Sair da conta'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
