import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/config/app_config.dart';

/// Frase com os links dos Termos de Uso e da Política de Privacidade.
class LegalText extends StatefulWidget {
  const LegalText(this.prefix, {super.key, this.textAlign = TextAlign.start});

  /// Início da frase, por exemplo "Li e aceito".
  final String prefix;
  final TextAlign textAlign;

  @override
  State<LegalText> createState() => _LegalTextState();
}

class _LegalTextState extends State<LegalText> {
  late final _terms = TapGestureRecognizer()..onTap = () => _open('termos');
  late final _privacy = TapGestureRecognizer()..onTap = () => _open('politica');

  Future<void> _open(String path) async {
    await launchUrl(
      Uri.parse('${AppConfig.webAppUrl}/$path'),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final link = TextStyle(
      color: theme.colorScheme.primary,
      fontWeight: FontWeight.w600,
    );
    return Text.rich(
      TextSpan(
        text: '${widget.prefix} os ',
        children: [
          TextSpan(text: 'Termos de Uso', style: link, recognizer: _terms),
          const TextSpan(text: ' e a '),
          TextSpan(
            text: 'Política de Privacidade',
            style: link,
            recognizer: _privacy,
          ),
          const TextSpan(text: '.'),
        ],
      ),
      textAlign: widget.textAlign,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
