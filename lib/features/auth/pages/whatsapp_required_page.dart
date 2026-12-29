import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/phone.dart';
import '../../../widgets/brand_logo.dart';
import '../providers/auth_provider.dart';

/// Pede o WhatsApp de quem entrou com o Google, igual ao site.
class WhatsappRequiredPage extends StatefulWidget {
  const WhatsappRequiredPage({super.key});

  @override
  State<WhatsappRequiredPage> createState() => _WhatsappRequiredPageState();
}

class _WhatsappRequiredPageState extends State<WhatsappRequiredPage> {
  final _phoneController = TextEditingController();
  String _country = 'BR';
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!isValidPhone(_country, _phoneController.text)) {
      setState(() => _error = 'Informe o número completo, com DDD.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await context.read<AuthProvider>().updateProfile({
        'whatsapp': fullPhone(_country, _phoneController.text),
        'country': _country,
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Não foi possível salvar. Tente novamente.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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
                    'Qual é o seu WhatsApp?',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'É por ele que você envia seus gastos e recebe os avisos.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  DropdownButtonFormField<String>(
                    initialValue: _country,
                    decoration: const InputDecoration(labelText: 'País'),
                    items: [
                      for (final entry in countryDialCodes.entries)
                        DropdownMenuItem(
                          value: entry.key,
                          child: Text('${entry.key} ${entry.value}'),
                        ),
                    ],
                    onChanged: (value) =>
                        setState(() => _country = value ?? 'BR'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _phoneController,
                    autofocus: true,
                    keyboardType: TextInputType.phone,
                    onSubmitted: (_) => _save(),
                    decoration: InputDecoration(
                      labelText: 'WhatsApp',
                      hintText: _country == 'BR' ? '(11) 99999-9999' : null,
                      errorText: _error,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_saving ? 'Salvando…' : 'Continuar'),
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
